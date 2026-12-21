/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Deque;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.Set;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.knowledge.NeighborProviderIndex;
import software.amazon.smithy.model.neighbor.Relationship;
import software.amazon.smithy.model.neighbor.RelationshipType;
import software.amazon.smithy.model.shapes.MemberShape;
import software.amazon.smithy.model.shapes.Shape;
import software.amazon.smithy.model.traits.LengthTrait;
import software.amazon.smithy.model.traits.PatternTrait;
import software.amazon.smithy.model.validation.Severity;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Reports {@code @pattern} traits whose regular expression can take more than linear time to reject a string in an
 * engine that backtracks, like the ones in Java and JavaScript. This is known as ReDoS, and a service that validates
 * input with such a pattern can be made unresponsive by a short string. See {@link PatternAmbiguity} for how patterns
 * are analyzed.
 *
 * <p>The events are:
 * <ul>
 * <li>{@code PatternRedos.Exponential}, a {@code WARNING}. The time can grow exponentially with the length of the
 * input, so a few dozen characters can be enough.</li>
 * <li>{@code PatternRedos.Polynomial}, a {@code WARNING}. The time can grow as the square or more of the length of the
 * input. Models are public, so the pattern tells an attacker which strings are slow. A {@code length} trait with a
 * maximum that keeps the cost small makes it a {@code NOTE}.</li>
 * <li>{@code PatternRedos.ManyPaths}, a {@code WARNING}. The number of ways to match does not grow with the length of
 * the input, but it is so big (for example nested counted quantifiers like {@code (?:[a-z]{1,10}){1,10}}) that a
 * string can take seconds to reject.</li>
 * <li>{@code PatternRedos.NotAnalyzed}, a {@code NOTE}. The pattern uses a construct that cannot be analyzed, or is too
 * big, or is nested too deeply, or uses syntax newer than Java 8, or has a backreference, which is ignored when the
 * rest of the pattern is analyzed.</li>
 * </ul>
 *
 * <p>Use a suppression to ignore an event, or the {@code severityOverrides} metadata to raise its severity. The
 * engine runs the body of a lookahead again at each position where it reaches it, so the body is analyzed after what
 * can come before it in the pattern. The body of a lookbehind is analyzed on its own.
 *
 * <h2>Heuristics</h2>
 *
 * <p>The analysis is exact for the patterns it can represent. For the others it uses heuristics that can report a pattern
 * that is not a risk or miss one that is. A message that depends on a heuristic says so and names it. They are
 * described in {@link PatternAmbiguity.Heuristic}:
 * <ul>
 * <li>Backreferences are ignored.</li>
 * <li>Atomic groups and possessive quantifiers are analyzed as regions, and an ambiguity inside of one is dropped if
 * the group is safe on its own.</li>
 * <li>A pattern that is too big is analyzed again with the counts of its quantifiers shrunk.</li>
 * <li>Counted quantifiers with a count above 32 are loops, so a pattern like {@code ^[a-z]{1,64}[a-z0-9]{1,64}$} is
 * reported as polynomial although its counts bound the cost.</li>
 * <li>A lookahead in a loop whose body can scan far, like {@code (?!.*--)} in {@code ^(?:(?!.*--)[a-z-])*$}, is
 * analyzed after the earlier iterations of the loop, which ignore their lookarounds, so they can match the same text in
 * more ways than the engine does. A body of a bounded length is analyzed without them.</li>
 * <li>The maximum of the {@code length} trait is used to find out if the number of paths that the engine follows is
 * small. In that case the severity is a {@code NOTE}, because the pattern is a risk if the limit grows. A member's
 * {@code length} trait replaces the one of its target, and a pattern on a shape that members target is checked with
 * the longest limit of the shape and of those members.</li>
 * </ul>
 */
@SmithyUnstableApi
public final class PatternRedosValidator extends AbstractPatternValidator {

    private static final String LOOP_COPIES = "the earlier iterations of the loop around the lookahead were analyzed "
            + "without their lookarounds";

    @Override
    Object cacheKey(Model model, Shape shape) {
        // The differences only depend on the pattern and on the length limit.
        return maxLength(model, shape);
    }

    @Override
    List<PatternDifference> findUnparsedDifferences(String pattern) {
        // Like PatternPortability, which also reports the constructs of Java 9 that it finds.
        return Collections.singletonList(new PatternDifference("NotAnalyzed",
                Severity.NOTE,
                0,
                "a construct that is not checked",
                "The pattern is only checked if it uses the syntax of Java 8, and is not nested too deeply, so it was "
                        + "not checked for the risk of taking a long time to reject a string."));
    }

    @Override
    List<PatternDifference> findDifferences(Model model, Shape shape, ParsedPattern pattern) {
        long maxLength = maxLength(model, shape);
        List<PatternDifference> result = new ArrayList<>();
        PatternNode root = pattern.getRoot();
        // The analyses of the lookaheads share the work budget of the pattern. Each had a budget of its own, so a
        // pattern with many lookaheads took that many times the budget: 21 s on Java 8 for 30Lookaheads.
        PatternAmbiguity.Context context = new PatternAmbiguity.Context();
        if (!analyze(root, PatternAmbiguity.isAnchoredAtStart(root), maxLength, "", null, context, result)) {
            return result;
        }

        // A lookaround body starts at the position of the lookaround and stops when it matches, and it runs again at
        // each position the engine reaches the lookaround at: each start of an unanchored pattern, each iteration of a
        // loop around it, and each position a loop before it backtracks to. So a lookahead body is analyzed after
        // what can come before it in the pattern, which repeats where the engine repeats it.
        boolean anchoredAtStart = PatternAmbiguity.isAnchoredAtStart(root);
        Deque<Pending> pending = new ArrayDeque<>();
        pending.push(new Pending(root, null, false));
        while (!pending.isEmpty()) {
            Pending item = pending.pop();
            PatternNode node = item.node;
            if (node instanceof PatternNode.Sequence) {
                Prefix prefix = item.prefix;
                for (PatternNode element : node.getChildren()) {
                    pending.push(new Pending(element, prefix, item.inLookbehind));
                    prefix = new Prefix(element, prefix);
                }
                continue;
            } else if (node instanceof PatternNode.Repeat) {
                PatternNode.Repeat repeat = (PatternNode.Repeat) node;
                Prefix prefix = item.prefix;
                if (repeat.getMax() == PatternNode.Repeat.UNBOUNDED || repeat.getMax() > 1) {
                    // The iterations before the one the body is in.
                    int before = repeat.getMax() == PatternNode.Repeat.UNBOUNDED
                            ? PatternNode.Repeat.UNBOUNDED
                            : repeat.getMax() - 1;
                    prefix = new Prefix(PatternNode.Repeat.of(repeat.getBody(),
                            0,
                            before,
                            repeat.getMode(),
                            repeat.getFlags()), prefix, true);
                }
                pending.push(new Pending(repeat.getBody(), prefix, item.inLookbehind));
                continue;
            } else if (node instanceof PatternNode.Group) {
                PatternNode.Group group = (PatternNode.Group) node;
                PatternNode body = group.getBody();
                switch (group.getKind()) {
                    case LOOKAHEAD:
                    case NEGATIVE_LOOKAHEAD:
                        boolean analyzed;
                        if (item.inLookbehind) {
                            analyzed = analyze(body, true, maxLength, " inside of a lookaround", null, context, result);
                        } else {
                            // A lookahead after a start anchor, like in ^(?!x).+|y, is only reached at the start.
                            // Heuristic: the copies of the earlier iterations of a loop around the lookahead
                            // ignore their lookarounds, so they can match the same text in more ways than the engine
                            // does, as in ^(?:\w+(?=,))*. They only matter when the body can scan far, as in
                            // ^(?:(?!.*--)[a-z-])*$, so they are left out for a body of a bounded length.
                            boolean withCopies = hasUnboundedLength(body);
                            PatternNode withPrefix = afterPrefix(item.prefix, body, withCopies);
                            analyzed = analyze(withPrefix,
                                    anchoredAtStart || PatternAmbiguity.isAnchoredAtStart(withPrefix),
                                    maxLength,
                                    " inside of a lookaround",
                                    withCopies && hasLoopCopies(item.prefix) ? LOOP_COPIES : null,
                                    context,
                                    result);
                        }
                        if (!analyzed) {
                            return result;
                        }
                        break;
                    case LOOKBEHIND:
                    case NEGATIVE_LOOKBEHIND:
                        // Heuristic: Java needs a bound on the length of a lookbehind, so the body is analyzed once.
                        if (!analyze(body, true, maxLength, " inside of a lookaround", null, context, result)) {
                            return result;
                        }
                        pending.push(new Pending(body, null, true));
                        continue;
                    default:
                        break;
                }
                pending.push(new Pending(body, item.prefix, item.inLookbehind));
                continue;
            }
            for (PatternNode child : node.getChildren()) {
                pending.push(new Pending(child, item.prefix, item.inLookbehind));
            }
        }
        return result;
    }

    /**
     * The parts of the pattern before a node, from the last one.
     */
    private static final class Prefix {
        private final PatternNode node;
        private final Prefix previous;
        // True for the copies of the earlier iterations of a loop around the lookahead.
        private final boolean loopCopy;

        Prefix(PatternNode node, Prefix previous) {
            this(node, previous, false);
        }

        Prefix(PatternNode node, Prefix previous, boolean loopCopy) {
            this.node = node;
            this.previous = previous;
            this.loopCopy = loopCopy;
        }
    }

    private static final class Pending {
        private final PatternNode node;
        private final Prefix prefix;
        private final boolean inLookbehind;

        Pending(PatternNode node, Prefix prefix, boolean inLookbehind) {
            this.node = node;
            this.prefix = prefix;
            this.inLookbehind = inLookbehind;
        }
    }

    /**
     * @return a sequence of the parts before a lookahead and its body, at the offsets of the body.
     */
    private static PatternNode afterPrefix(Prefix prefix, PatternNode body, boolean withCopies) {
        List<PatternNode> elements = new ArrayList<>();
        for (Prefix p = prefix; p != null; p = p.previous) {
            if (withCopies || !p.loopCopy) {
                elements.add(p.node);
            }
        }
        if (elements.isEmpty()) {
            return body;
        }
        Collections.reverse(elements);
        elements.add(body);
        return new PatternNode.Sequence(elements, body.getFlags(), body.getStart(), body.getEnd());
    }

    private static boolean hasLoopCopies(Prefix prefix) {
        for (Prefix p = prefix; p != null; p = p.previous) {
            if (p.loopCopy) {
                return true;
            }
        }
        return false;
    }

    /**
     * @return true if a node has a loop, or a count that the analysis treats as a loop, outside of a lookbehind.
     */
    private static boolean hasUnboundedLength(PatternNode root) {
        Deque<PatternNode> pending = new ArrayDeque<>();
        pending.push(root);
        while (!pending.isEmpty()) {
            PatternNode node = pending.pop();
            if (node instanceof PatternNode.Repeat) {
                int max = ((PatternNode.Repeat) node).getMax();
                if (max == PatternNode.Repeat.UNBOUNDED || max > PatternAmbiguityGraph.DEFAULT_EXPAND_LIMIT) {
                    return true;
                }
            } else if (node instanceof PatternNode.Group) {
                PatternNode.Group.Kind kind = ((PatternNode.Group) node).getKind();
                if (kind == PatternNode.Group.Kind.LOOKBEHIND || kind == PatternNode.Group.Kind.NEGATIVE_LOOKBEHIND) {
                    continue;
                }
            }
            for (PatternNode child : node.getChildren()) {
                pending.push(child);
            }
        }
        return false;
    }

    /**
     * Gets the most code points that a string with the pattern of the shape can have.
     *
     * <p>A member's own length trait replaces the one of its target. A shape that members target without a pattern
     * of their own gives them its pattern, so the longest limit of the shape and of those members is used.
     *
     * @return the maximum, or -1 if there is not one.
     */
    private static long maxLength(Model model, Shape shape) {
        long result = effectiveMaxLength(model, shape);
        if (result < 0 || shape.isMemberShape()) {
            return result;
        }
        for (Relationship relationship : NeighborProviderIndex.of(model).getReverseProvider().getNeighbors(shape)) {
            if (relationship.getRelationshipType() == RelationshipType.MEMBER_TARGET
                    && !relationship.getShape().hasTrait(PatternTrait.class)) {
                long member = effectiveMaxLength(model, relationship.getShape());
                if (member < 0) {
                    return -1;
                }
                result = Math.max(result, member);
            }
        }
        return result;
    }

    /**
     * @return the maximum of the length trait of a shape, or for a member without one the maximum of its target, or
     *   -1 if there is not one.
     */
    private static long effectiveMaxLength(Model model, Shape shape) {
        Optional<LengthTrait> trait = shape.getTrait(LengthTrait.class);
        Optional<MemberShape> member = shape.asMemberShape();
        if (!trait.isPresent() && member.isPresent()) {
            trait = model.getShape(member.get().getTarget()).flatMap(t -> t.getTrait(LengthTrait.class));
        }
        return trait.isPresent() && trait.get().getMax().isPresent() ? trait.get().getMax().get() : -1;
    }

    /**
     * Analyzes a part of the pattern and adds what it finds to the result.
     *
     * @param heuristic A heuristic of the validator that the result relies on, or null.
     * @return false if the work budget of the pattern ran out, so the other parts are not analyzed.
     */
    private static boolean analyze(
            PatternNode node,
            boolean anchoredAtStart,
            long maxLength,
            String where,
            String heuristic,
            PatternAmbiguity.Context context,
            List<PatternDifference> result
    ) {
        PatternAmbiguity ambiguity;
        try {
            ambiguity = PatternAmbiguity.analyze(node, !anchoredAtStart, true, maxLength, context);
        } catch (PatternAnalysisException e) {
            String skipped = "so the pattern was not checked for the risk of taking a long time to reject a string.";
            if (e.getNode() != null) {
                result.add(new PatternDifference("NotAnalyzed",
                        Severity.NOTE,
                        Math.max(e.getNode().getStart(), 0),
                        "the construct " + e.getNode() + where + " that cannot be checked",
                        "It is not supported by the check, " + skipped));
            } else {
                result.add(new PatternDifference("NotAnalyzed",
                        Severity.NOTE,
                        Math.max(node.getStart(), 0),
                        "too many parts" + where + " to be checked",
                        e.getMessage() + ", " + skipped));
            }
            return !context.isExhausted();
        }

        String heuristics = describeHeuristics(ambiguity.getHeuristics(), heuristic);
        int offset = ambiguity.getOffset();
        String bounded = ambiguity.isBoundedByLength()
                ? "The length trait limits the string to " + maxLength + " characters, which keeps the number of paths "
                        + "small, so it is only a risk if the limit grows. "
                : "";
        Severity bound = ambiguity.isBoundedByLength() ? Severity.NOTE : null;
        switch (ambiguity.getKind()) {
            case NONE:
                if (ambiguity.getHeuristics().contains(PatternAmbiguity.Heuristic.BACKREFERENCES_IGNORED)) {
                    result.add(new PatternDifference("NotAnalyzed",
                            Severity.NOTE,
                            Math.max(firstBackreference(node), 0),
                            "a backreference" + where + " that is not checked",
                            "The backreference was ignored and the rest of the pattern has no risk of taking a long "
                                    + "time to reject a string." + heuristics));
                }
                break;
            case EXPONENTIAL:
                result.add(new PatternDifference("Exponential",
                        bound != null ? bound : Severity.WARNING,
                        Math.max(offset, node.getStart()),
                        "a repeated part that can match the same text in many different ways" + where,
                        "Java and JavaScript engines backtrack, so for a string that almost matches the time to "
                                + "reject it can grow exponentially with its length, and a string of a few dozen "
                                + "characters can keep a thread busy for a long time. " + bounded
                                + "Rewrite the pattern so each part has one way to match, for example by making the "
                                + "alternatives different." + growth(ambiguity) + heuristics));
                break;
            case POLYNOMIAL:
                String explanation = "Java and JavaScript engines backtrack, so for a string that almost matches "
                        + "the time to reject it can grow as the square or more of its length. ";
                if (ambiguity.involvesSearch()) {
                    explanation += "The pattern is not anchored at the start, so the engine tries it from every "
                            + "position of the string. Anchoring it with ^ avoids that. ";
                } else {
                    explanation += "The repeated parts at index " + ambiguity.getOffset() + " and "
                            + ambiguity.getOtherOffset() + " can match the same text. ";
                }
                explanation += ambiguity.isBoundedByLength()
                        ? bounded.trim()
                        : "Limiting the length of the string with the length trait bounds the cost.";
                result.add(new PatternDifference("Polynomial",
                        bound != null ? bound : Severity.WARNING,
                        Math.max(ambiguity.involvesSearch() ? ambiguity.getOtherOffset() : offset, node.getStart()),
                        "a repeated part that can match the same text in many ways" + where,
                        explanation + growth(ambiguity) + heuristics));
                break;
            case MANY_PATHS:
                result.add(new PatternDifference("ManyPaths",
                        Severity.WARNING,
                        Math.max(offset, node.getStart()),
                        "repeated parts that can match the same text in about "
                                + formatCount(ambiguity.getPathCount()) + " different ways" + where,
                        "An engine that backtracks follows that many paths at once for a string that almost "
                                + "matches. That does not grow with the length of the string, but it is enough to "
                                + "take seconds. Some engines skip part of the work for some forms, like Java for "
                                + "(a?){30}, so the actual cost depends on the engine. Reduce the counts of the nested "
                                + "quantifiers, or make the parts match different text." + heuristics));
                break;
            default:
                break;
        }
        return true;
    }

    private static String describeHeuristics(Set<PatternAmbiguity.Heuristic> heuristics, String other) {
        if (heuristics.isEmpty() && other == null) {
            return "";
        }
        StringBuilder result = new StringBuilder(" This result relies on heuristics, which can report a pattern "
                + "that is not a risk or miss one that is: ");
        boolean first = true;
        for (PatternAmbiguity.Heuristic heuristic : heuristics) {
            result.append(first ? "" : ", ").append(heuristic.getDescription());
            first = false;
        }
        if (other != null) {
            result.append(first ? "" : ", ").append(other);
        }
        return result.append('.').toString();
    }

    private static int firstBackreference(PatternNode root) {
        Deque<PatternNode> pending = new ArrayDeque<>();
        pending.push(root);
        while (!pending.isEmpty()) {
            PatternNode node = pending.pop();
            if (node instanceof PatternNode.Backreference) {
                return node.getStart();
            }
            List<PatternNode> children = node.getChildren();
            for (int i = children.size() - 1; i >= 0; i--) {
                pending.push(children.get(i));
            }
        }
        return root.getStart();
    }

    /**
     * Describes how many paths an engine follows at once for the strings that were tried, if that says something about
     * the pattern. A count of one means that the strings that were tried do not exercise the ambiguity.
     */
    private static String growth(PatternAmbiguity ambiguity) {
        Double shortPaths = ambiguity.getPathsByLength().get(PatternAmbiguity.SHORT_LENGTH);
        Double longPaths = ambiguity.getPathsByLength().get(PatternAmbiguity.LONG_LENGTH);
        if (shortPaths == null || longPaths == null || longPaths <= 2) {
            return "";
        }
        return " A string that an attacker can make with little effort, like a match of the pattern repeated, makes an "
                + "engine follow up to " + formatPaths(shortPaths) + " paths at once at "
                + PatternAmbiguity.SHORT_LENGTH
                + " characters and " + formatPaths(longPaths) + " at " + PatternAmbiguity.LONG_LENGTH
                + ", and strings with parts that are chosen for the pattern can be worse.";
    }

    private static String formatPaths(double count) {
        return count < 1e6 ? String.format(Locale.ENGLISH, "%,d", (long) count) : formatCount(count);
    }

    private static String formatCount(double count) {
        int exponent = (int) Math.floor(Math.log10(count));
        double mantissa = count / Math.pow(10, exponent);
        return String.format(Locale.ENGLISH, "%.1fe%d", mantissa, exponent);
    }
}
