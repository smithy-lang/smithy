/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.not;

import java.util.ArrayList;
import java.util.List;
import java.util.logging.Handler;
import java.util.logging.Level;
import java.util.logging.LogRecord;
import java.util.logging.Logger;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.traits.PatternTrait;
import software.amazon.smithy.model.transform.ModelTransformer;

public class RemovePatternAmbiguityTest {

    private static Model model() {
        return Model.assembler()
                .addImport(RemovePatternAmbiguityTest.class.getResource("remove-pattern-ambiguity.smithy"))
                .assemble()
                .unwrap();
    }

    private static String pattern(Model model, String id) {
        return model.expectShape(ShapeId.from(id)).expectTrait(PatternTrait.class).getValue();
    }

    @Test
    public void rewritesPolynomialAndExponentialPatterns() {
        Model before = model();
        Model result = PatternTransforms.removeAmbiguity(ModelTransformer.create(), before);

        String arn = pattern(result, "smithy.example#Arn");
        assertThat(arn, not(equalTo(pattern(before, "smithy.example#Arn"))));
        assertThat(arn, equalTo(pattern(result, "smithy.example#OtherArn")));
        assertThat(PatternAmbiguity.analyze(PatternParser.parse(arn).getRoot()).getKind(),
                equalTo(PatternAmbiguity.Kind.NONE));
        assertThat(pattern(result, "smithy.example#Exponential"), equalTo("^a+$"));
    }

    @Test
    public void keepsPatternsThatAreNotAmbiguousOrCannotBeRewritten() {
        Model before = model();
        Model result = PatternTransforms.removeAmbiguity(ModelTransformer.create(), before);

        for (String id : new String[] {"smithy.example#NotAmbiguous", "smithy.example#Backreference"}) {
            assertThat(result.expectShape(ShapeId.from(id)), equalTo(before.expectShape(ShapeId.from(id))));
        }
    }

    @Test
    public void runningItAgainChangesNothing() {
        Model once = PatternTransforms.removeAmbiguity(ModelTransformer.create(), model());

        assertThat(PatternTransforms.removeAmbiguity(ModelTransformer.create(), once), equalTo(once));
    }

    @Test
    public void logsAWarningForThePatternThatIsNotRewritten() {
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
            PatternTransforms.removeAmbiguity(ModelTransformer.create(), model());
        } finally {
            logger.removeHandler(handler);
        }

        assertThat(records.size(), equalTo(1));
        assertThat(records.get(0).getLevel(), equalTo(Level.WARNING));
        assertThat(records.get(0).getMessage(), containsString("`smithy.example#Backreference`"));
        assertThat(records.get(0).getMessage(), containsString("UNSUPPORTED"));
    }

    @Test
    public void keepsPatternsWhoseRewriteThrows() {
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
        Model before = model();
        String arn = pattern(before, "smithy.example#Arn");
        Model result;
        logger.addHandler(handler);
        try {
            result = PatternTransforms.transform(ModelTransformer.create(), before, value -> {
                if (value.equals(arn)) {
                    throw new IllegalStateException("broken");
                }
                return PatternRewriter.removeAmbiguity(value);
            }, "remove its ambiguity");
        } finally {
            logger.removeHandler(handler);
        }

        for (String id : new String[] {"smithy.example#Arn", "smithy.example#OtherArn"}) {
            assertThat(result.expectShape(ShapeId.from(id)), equalTo(before.expectShape(ShapeId.from(id))));
        }
        // One warning for the pattern that throws, for both shapes, and one for Backreference.
        assertThat(records.size(), equalTo(2));
        LogRecord record = records.get(0).getMessage().contains("Arn") ? records.get(0) : records.get(1);
        assertThat(record.getLevel(), equalTo(Level.WARNING));
        assertThat(record.getMessage(), containsString("2 shape(s), like `smithy.example#Arn`"));
        assertThat(record.getThrown().getMessage(), equalTo("broken"));
    }

    @Test
    public void leavesPatternsWhoseRewriteOverflowsTheStack() {
        Model before = model();
        Model result = PatternTransforms.transform(ModelTransformer.create(), before, value -> {
            throw new StackOverflowError();
        }, "remove its ambiguity");

        assertThat(result, equalTo(before));
    }
}
