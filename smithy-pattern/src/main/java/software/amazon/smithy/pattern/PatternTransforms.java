/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.function.Function;
import java.util.logging.Level;
import java.util.logging.Logger;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.AbstractShapeBuilder;
import software.amazon.smithy.model.shapes.MemberShape;
import software.amazon.smithy.model.shapes.Shape;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.traits.LengthTrait;
import software.amazon.smithy.model.traits.PatternTrait;
import software.amazon.smithy.model.traits.Trait;
import software.amazon.smithy.model.transform.ModelTransformer;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Model transformations that rewrite the {@code @pattern} traits of a model. A pattern that cannot be rewritten is
 * not changed, and a warning is logged for each one.
 */
@SmithyUnstableApi
public final class PatternTransforms {

    private static final Logger LOGGER = Logger.getLogger(PatternTransforms.class.getName());

    private PatternTransforms() {}

    /**
     * Rewrites the {@code @pattern} traits that use lookarounds into equivalent patterns without them, so
     * servers that use regular expression engines that do not backtrack, like the {@code regex} crate of Rust, can
     * use them.
     *
     * <p>A new pattern is satisfied by the same strings, with {@code $} as the end of the input, like in ECMA 262 and
     * in those engines. In Java, {@code $} also matches before a final line terminator, so this is for engines where
     * it does not: a rewritten pattern like {@code ^[0-9]+$} for {@code ^[0-9]+(?![\s\S])} accepts {@code "12\n"} in
     * Java. It can be much longer than the original, so this is meant for code generation and not for models that
     * people read. Patterns without lookarounds are not changed. A pattern that cannot be rewritten, because it has a
     * backreference or would be too big, is not changed and a warning is logged for each such pattern.
     *
     * <p>A lookahead at the start that only limits the length of the string, like {@code ^(?=.{1,64}$)}, is moved to
     * the {@code @length} trait of the shape, since a pattern can only keep such a limit with a state for each length.
     * The new trait keeps the larger minimum and the smaller maximum of the limit and of the {@code @length} that
     * already applies (the shape's own, or for a member without one, its target's). Members that target the shape and
     * have a {@code @length} of their own, which replaces the target's, get the limit too, and if one of them cannot,
     * the shape is not changed. Members that have a {@code @pattern} of their own and no {@code @length} get the
     * {@code @length} that applied to them before (the target's, or a minimum of 0), so they keep accepting the same
     * strings.
     *
     * @param transformer Transformer to use.
     * @param model Model to transform.
     * @return Returns the transformed model.
     * @see PatternRewriter#removeLookarounds(String, int, int, boolean)
     */
    public static Model removeLookarounds(ModelTransformer transformer, Model model) {
        return transform(transformer,
                model,
                PatternRewriter::removeLookaroundsMovingLength,
                "remove its lookarounds");
    }

    /**
     * Rewrites the {@code @pattern} traits that can take a polynomial or exponential time to match, like
     * {@code ^a+.*a+$} or {@code ^(a+)+$}, into equivalent patterns that cannot, so that engines that backtrack, like
     * Java's, do not take a long time with inputs that are made to be slow.
     *
     * <p>A new pattern is satisfied by the same strings, and is written from an automaton like the one of
     * {@link #removeLookarounds(ModelTransformer, Model)}, so {@code $} is the end of the input, and in Java the
     * results can differ for inputs that end with a line terminator. It is often much longer and harder to read than
     * the original, so a pattern is only replaced if the new one is at most 1,024 characters and eight times the
     * length of the original (or 128 characters, if that is more). A pattern that is not ambiguous is not changed. A
     * pattern that cannot be rewritten, because it has a backreference or the new pattern is too big, is not changed
     * and a warning is logged for each such pattern.
     *
     * @param transformer Transformer to use.
     * @param model Model to transform.
     * @return Returns the transformed model.
     * @see PatternRewriter#removeAmbiguity(String)
     */
    public static Model removeAmbiguity(ModelTransformer transformer, Model model) {
        return transform(transformer, model, PatternRewriter::removeAmbiguity, "remove its ambiguity");
    }

    /**
     * @return the @length trait with the limits of the rewrite and of the @length that applies to the shape (its own,
     *   or for a member without one, the one of its target), or null if they do not allow any length.
     */
    private static LengthTrait mergeLength(Model model, Shape shape, PatternRewrite rewrite, Trait location) {
        long min = rewrite.getMinLength().orElse(0L);
        Long max = rewrite.getMaxLength().orElse(null);
        // The @length of a member replaces the one of its target.
        List<LengthTrait> existing = new ArrayList<>();
        if (shape.hasTrait(LengthTrait.ID)) {
            existing.add(shape.expectTrait(LengthTrait.class));
        } else {
            shape.asMemberShape()
                    .flatMap(member -> model.getShape(member.getTarget()))
                    .flatMap(target -> target.getTrait(LengthTrait.class))
                    .ifPresent(existing::add);
        }
        for (LengthTrait length : existing) {
            min = Math.max(min, length.getMin().orElse(0L));
            if (length.getMax().isPresent()) {
                max = max == null ? length.getMax().get() : Math.min(max, length.getMax().get());
            }
        }
        if (max != null && min > max) {
            return null;
        }
        return LengthTrait.builder()
                .min(min == 0 && max != null ? null : min)
                .max(max)
                .sourceLocation(location.getSourceLocation())
                .build();
    }

    static Model transform(
            ModelTransformer transformer,
            Model model,
            Function<String, PatternRewrite> rewriter,
            String description
    ) {
        // The same pattern is often used by many shapes.
        // A pattern whose rewrite throws maps to null and is not changed. Like in the validators, an analysis that
        // fails must not stop the others.
        Map<String, PatternRewrite> rewrites = new HashMap<>();
        Map<String, Throwable> errors = new HashMap<>();
        for (Shape shape : model.getShapesWithTrait(PatternTrait.class)) {
            String value = shape.expectTrait(PatternTrait.class).getValue();
            if (!rewrites.containsKey(value)) {
                PatternRewrite rewrite;
                try {
                    rewrite = rewriter.apply(value);
                } catch (RuntimeException | StackOverflowError e) {
                    // Also a tree too deep for a part of the rewrite that recurses, like in the validators.
                    rewrite = null;
                    errors.put(value, e);
                }
                rewrites.put(value, rewrite);
            }
        }

        // A member with a @length trait of its own uses it instead of the one of its target, so a length limit that
        // is moved to the target has to be added to such members too. If one of them cannot have it, the target is
        // not changed.
        Map<ShapeId, LengthTrait> memberLengths = new HashMap<>();
        Set<ShapeId> unchanged = new HashSet<>();
        for (MemberShape member : model.getMemberShapes()) {
            if (member.hasTrait(PatternTrait.ID) || !member.hasTrait(LengthTrait.ID)) {
                continue;
            }
            Shape target = model.getShape(member.getTarget()).orElse(null);
            if (target == null || !target.hasTrait(PatternTrait.ID)) {
                continue;
            }
            PatternTrait trait = target.expectTrait(PatternTrait.class);
            PatternRewrite rewrite = rewrites.get(trait.getValue());
            if (rewrite == null || !rewrite.isSuccess() || !rewrite.hasLengthLimit()) {
                continue;
            }
            LengthTrait length = mergeLength(model, member, rewrite, member.expectTrait(LengthTrait.class));
            if (length == null) {
                unchanged.add(target.getId());
                LOGGER.warning(String.format("The pattern `%s` of `%s` is not changed, because its length limit and "
                        + "the @length trait of the member `%s` do not allow any string",
                        trait.getValue(),
                        target.getId(),
                        member.getId()));
            } else {
                memberLengths.put(member.getId(), length);
            }
        }

        // A member with a @pattern of its own does not use the pattern of its target, so the limit moved to the
        // target must not apply to it. Without a @length of its own it would inherit the new one, so it gets the
        // @length that applied before (none is the same as a minimum of 0).
        Map<ShapeId, LengthTrait> keptLengths = new HashMap<>();
        for (MemberShape member : model.getMemberShapes()) {
            if (!member.hasTrait(PatternTrait.ID) || member.hasTrait(LengthTrait.ID)) {
                continue;
            }
            Shape target = model.getShape(member.getTarget()).orElse(null);
            if (target == null || !target.hasTrait(PatternTrait.ID) || unchanged.contains(target.getId())) {
                continue;
            }
            PatternTrait trait = target.expectTrait(PatternTrait.class);
            PatternRewrite rewrite = rewrites.get(trait.getValue());
            if (rewrite == null || !rewrite.isSuccess()
                    || !rewrite.hasLengthLimit()
                    || mergeLength(model, target, rewrite, trait) == null) {
                continue;
            }
            LengthTrait length = target.getTrait(LengthTrait.class).orElse(null);
            if (length == null) {
                length = LengthTrait.builder()
                        .min(0L)
                        .sourceLocation(member.expectTrait(PatternTrait.class).getSourceLocation())
                        .build();
            }
            keptLengths.put(member.getId(), length);
        }

        Map<String, List<ShapeId>> failures = new TreeMap<>();
        Model result = transformer.mapShapes(model, shape -> {
            if (!shape.hasTrait(PatternTrait.ID)) {
                LengthTrait length = memberLengths.get(shape.getId());
                if (length == null || unchanged.contains(shape.asMemberShape().get().getTarget())) {
                    return shape;
                }
                return Shape.shapeToBuilder(shape).addTrait(length).build();
            }
            PatternTrait trait = shape.expectTrait(PatternTrait.class);
            PatternRewrite rewrite = rewrites.get(trait.getValue());
            if (rewrite == null || !rewrite.isSuccess()) {
                List<ShapeId> shapes = failures.get(trait.getValue());
                if (shapes == null) {
                    shapes = new ArrayList<>();
                    failures.put(trait.getValue(), shapes);
                }
                shapes.add(shape.getId());
                return shape;
            }
            if (rewrite.getPattern().equals(trait.getValue()) || unchanged.contains(shape.getId())) {
                return shape;
            }
            AbstractShapeBuilder<?, ?> builder = Shape.shapeToBuilder(shape)
                    .addTrait(new PatternTrait(rewrite.getPattern(), trait.getSourceLocation()));
            if (rewrite.hasLengthLimit()) {
                LengthTrait length = mergeLength(model, shape, rewrite, trait);
                if (length == null) {
                    LOGGER.warning(String.format("The pattern `%s` of `%s` is not changed, because its length limit "
                            + "and the @length trait of the shape do not allow any string",
                            trait.getValue(),
                            shape.getId()));
                    return shape;
                }
                builder.addTrait(length);
            }
            return builder.build();
        });
        if (!keptLengths.isEmpty()) {
            // A member whose own pattern was rewritten with a length limit already has a @length.
            result = transformer.mapShapes(result, shape -> {
                LengthTrait length = keptLengths.get(shape.getId());
                if (length == null || shape.hasTrait(LengthTrait.ID)) {
                    return shape;
                }
                return Shape.shapeToBuilder(shape).addTrait(length).build();
            });
        }
        for (Map.Entry<String, List<ShapeId>> entry : failures.entrySet()) {
            PatternRewrite rewrite = rewrites.get(entry.getKey());
            List<ShapeId> shapes = entry.getValue();
            Collections.sort(shapes);
            if (rewrite == null) {
                LOGGER.log(Level.WARNING,
                        String.format("The pattern `%s` was not rewritten to %s, because the rewrite failed, so it is "
                                + "not changed for %d shape(s), like `%s`",
                                entry.getKey(),
                                description,
                                shapes.size(),
                                shapes.get(0)),
                        errors.get(entry.getKey()));
                continue;
            }
            LOGGER.warning(String.format("The pattern `%s` was not rewritten to %s (%s), so it is not changed for "
                    + "%d shape(s), like `%s`: %s",
                    entry.getKey(),
                    description,
                    rewrite.getFailure(),
                    shapes.size(),
                    shapes.get(0),
                    rewrite.getMessage()));
        }
        return result;
    }
}
