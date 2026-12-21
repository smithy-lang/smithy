/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.is;

import java.util.ArrayList;
import java.util.List;
import java.util.logging.Handler;
import java.util.logging.Level;
import java.util.logging.LogRecord;
import java.util.logging.Logger;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.Shape;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.traits.LengthTrait;
import software.amazon.smithy.model.traits.PatternTrait;
import software.amazon.smithy.model.transform.ModelTransformer;

public class RemovePatternLookaroundsTest {

    private static Model model() {
        return Model.assembler()
                .addImport(RemovePatternLookaroundsTest.class.getResource("remove-pattern-lookarounds.smithy"))
                .assemble()
                .unwrap();
    }

    private static String pattern(Model model, String id) {
        return model.expectShape(ShapeId.from(id)).expectTrait(PatternTrait.class).getValue();
    }

    @Test
    public void rewritesPatternsWithLookarounds() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        assertThat(pattern(result, "smithy.example#Name"), equalTo("^[0-9A-Za-z][\\-0-9A-Za-z]{1,31}$"));
        assertThat(pattern(result, "smithy.example#OtherName"), equalTo("^[0-9A-Za-z][\\-0-9A-Za-z]{1,31}$"));
        assertThat(pattern(result, "smithy.example#Digits"), equalTo("^[0-9]+$"));
        assertThat(pattern(result, "smithy.example#Container$member"), equalTo("ab"));
    }

    @Test
    public void keepsPatternsWithoutLookaroundsOrThatCannotBeRewritten() {
        Model before = model();
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), before);

        for (String id : new String[] {"smithy.example#NoLookarounds",
                "smithy.example#Backreference",
                "smithy.example#OtherBackreference"}) {
            Shape shape = result.expectShape(ShapeId.from(id));
            assertThat(shape, equalTo(before.expectShape(ShapeId.from(id))));
        }
        // A member without a pattern of its own is not changed, its target is.
        assertThat(result.expectShape(ShapeId.from("smithy.example#Container$plain")).hasTrait(PatternTrait.ID),
                is(false));
    }

    @Test
    public void keepsTheSourceLocationOfTheTrait() {
        Model before = model();
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), before);

        ShapeId id = ShapeId.from("smithy.example#Name");
        assertThat(result.expectShape(id).expectTrait(PatternTrait.class).getSourceLocation(),
                equalTo(before.expectShape(id).expectTrait(PatternTrait.class).getSourceLocation()));
    }

    @Test
    public void rewritesMixinMembersAndAppliedTraits() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        assertThat(pattern(result, "smithy.example#WithName$name"), equalTo("^[a-z][\\-a-z]{1,7}$"));
        assertThat(pattern(result, "smithy.example#UsesMixin$name"), equalTo("^[a-z][\\-a-z]{1,7}$"));
        assertThat(pattern(result, "smithy.example#Applied"), equalTo("ab"));
    }

    @Test
    public void runningItAgainChangesNothing() {
        Model once = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());
        Model twice = PatternTransforms.removeLookarounds(ModelTransformer.create(), once);

        assertThat(twice, equalTo(once));
    }

    @Test
    public void logsOneWarningForEachPatternThatIsNotRewritten() {
        Logger logger = Logger.getLogger(PatternTransforms.class.getName());
        List<LogRecord> records = new ArrayList<>();
        Handler handler = new Handler() {
            @Override
            public void publish(LogRecord record) {
                records.add(record);
            }

            @Override
            public void flush() {}

            @Override
            public void close() {}
        };
        logger.addHandler(handler);
        try {
            PatternTransforms.removeLookarounds(ModelTransformer.create(), model());
        } finally {
            logger.removeHandler(handler);
        }

        // Backreference and OtherBackreference have the same pattern, and LengthConflict is a warning of its own.
        assertThat(records.size(), equalTo(3));
        for (LogRecord record : records) {
            assertThat(record.getLevel(), equalTo(Level.WARNING));
        }
        assertThat(records.get(0).getMessage(), containsString("`smithy.example#MembersWithLength$conflict`"));
        assertThat(records.get(1).getMessage(), containsString("`smithy.example#LengthConflict`"));
        assertThat(records.get(1).getMessage(), containsString("do not allow any string"));
        assertThat(records.get(2).getMessage(), containsString("2 shape(s), like `smithy.example#Backreference`"));
        assertThat(records.get(2).getMessage(), containsString("UNSUPPORTED"));
    }

    @Test
    public void theResultIsAValidModel() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        Model.assembler().addModel(result).assemble().unwrap();
    }

    @Test
    public void movesLengthLookaheadsToTheLengthTrait() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        Shape only = result.expectShape(ShapeId.from("smithy.example#LengthOnly"));
        assertThat(only.expectTrait(PatternTrait.class).getValue(), equalTo("^[a-z]+$"));
        assertThat(only.expectTrait(LengthTrait.class).getMin().get(), equalTo(1L));
        assertThat(only.expectTrait(LengthTrait.class).getMax().get(), equalTo(64L));

        // The smaller of the limits.
        LengthTrait both = result.expectShape(ShapeId.from("smithy.example#LengthAndTrait"))
                .expectTrait(LengthTrait.class);
        assertThat(both.getMin().get(), equalTo(1L));
        assertThat(both.getMax().get(), equalTo(10L));

        // The limit of the target of a member.
        LengthTrait member = result.expectShape(ShapeId.from("smithy.example#WithLength$member"))
                .expectTrait(LengthTrait.class);
        assertThat(member.getMin().isPresent(), is(false));
        assertThat(member.getMax().get(), equalTo(20L));

        // Limits that do not allow any string leave the shape as it is.
        ShapeId conflict = ShapeId.from("smithy.example#LengthConflict");
        assertThat(result.expectShape(conflict), equalTo(model().expectShape(conflict)));

        Model.assembler().addModel(result).assemble().unwrap();
    }

    @Test
    public void addsMovedLimitsToMembersWithTheirOwnLength() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        // A member's @length replaces the one of its target, so it gets the limit too.
        LengthTrait longer = result.expectShape(ShapeId.from("smithy.example#MembersWithLength$longer"))
                .expectTrait(LengthTrait.class);
        assertThat(longer.getMin().get(), equalTo(1L));
        assertThat(longer.getMax().get(), equalTo(64L));
        LengthTrait shorter = result.expectShape(ShapeId.from("smithy.example#MembersWithLength$shorter"))
                .expectTrait(LengthTrait.class);
        assertThat(shorter.getMin().get(), equalTo(5L));
        assertThat(shorter.getMax().get(), equalTo(64L));
        assertThat(result.expectShape(ShapeId.from("smithy.example#LengthOnTarget"))
                .expectTrait(PatternTrait.class)
                .getValue(), equalTo("^[a-z]+$"));

        // A member that cannot have the limit keeps its target as it is.
        for (String id : new String[] {"smithy.example#LengthOnBlockedTarget",
                "smithy.example#MembersWithLength$conflict"}) {
            assertThat(result.expectShape(ShapeId.from(id)), equalTo(model().expectShape(ShapeId.from(id))));
        }
    }

    @Test
    public void keepsTheLengthOfMembersWithTheirOwnPattern() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        // The members keep the length that applied before, instead of inheriting the one moved to the target.
        LengthTrait noLength = result.expectShape(ShapeId.from("smithy.example#MembersWithPattern$noLength"))
                .expectTrait(LengthTrait.class);
        assertThat(noLength.getMin().get(), equalTo(0L));
        assertThat(noLength.getMax().isPresent(), is(false));
        LengthTrait targetLength = result.expectShape(ShapeId.from("smithy.example#MembersWithPattern$targetLength"))
                .expectTrait(LengthTrait.class);
        assertThat(targetLength.getMin().isPresent(), is(false));
        assertThat(targetLength.getMax().get(), equalTo(10L));
        LengthTrait ownLimit = result.expectShape(ShapeId.from("smithy.example#MembersWithPattern$ownLimit"))
                .expectTrait(LengthTrait.class);
        assertThat(ownLimit.getMin().isPresent(), is(false));
        assertThat(ownLimit.getMax().get(), equalTo(4L));
        ShapeId ownLength = ShapeId.from("smithy.example#MembersWithPattern$ownLength");
        assertThat(result.expectShape(ownLength), equalTo(model().expectShape(ownLength)));
    }

    @Test
    public void doesNotAddALengthWithoutLimits() {
        Model result = PatternTransforms.removeLookarounds(ModelTransformer.create(), model());

        Shape shape = result.expectShape(ShapeId.from("smithy.example#NoLengthLimit"));
        assertThat(shape.expectTrait(PatternTrait.class).getValue(), equalTo("^[a-z]+$"));
        assertThat(shape.hasTrait(LengthTrait.ID), is(false));
    }
}
