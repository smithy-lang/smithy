/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.hasSize;

import java.util.List;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.Shape;
import software.amazon.smithy.model.shapes.StringShape;
import software.amazon.smithy.model.traits.PatternTrait;
import software.amazon.smithy.model.validation.Severity;

public class AbstractPatternValidatorTest {

    @Test
    public void skipsPatternsWhoseAnalysisOverflowsTheStack() {
        Model model = Model.builder()
                .addShape(StringShape.builder().id("smithy.example#Deep").addTrait(new PatternTrait("^a$")).build())
                .build();
        AbstractPatternValidator validator = new AbstractPatternValidator() {
            @Override
            List<PatternDifference> findDifferences(Model model, Shape shape, ParsedPattern pattern) {
                throw new StackOverflowError();
            }
        };

        assertThat(validator.validate(model), empty());
    }

    @Test
    public void notesOtherPatternsThatDoNotParse() {
        // For example a pattern nested deeper than the parser accepts. Java 9 syntax is in the errorfiles.
        List<PatternDifference> differences = new PatternPortabilityValidator().findUnparsedDifferences("^a$");

        assertThat(differences, hasSize(1));
        assertThat(differences.get(0).getId(), equalTo("NotAnalyzed"));
        assertThat(differences.get(0).getSeverity(), equalTo(Severity.NOTE));
    }

    @Test
    public void sharesTheWorkBudgetOfAPatternWithItsLookaheads() {
        // Each lookahead is analyzed after the part before it, which is as costly as the pattern, so each one used up
        // a budget of its own. They share one now, and the analysis stops when it runs out.
        StringBuilder loop = new StringBuilder("^(?:");
        for (int i = 0; i < 400; i++) {
            loop.append(i == 0 ? "" : "|").appendCodePoint(0x4E00 + i);
        }
        String pattern = loop.append(")*(?=a)(?=b)$").toString();
        Shape shape = StringShape.builder().id("smithy.example#Costly").addTrait(new PatternTrait(pattern)).build();
        Model model = Model.builder().addShape(shape).build();

        List<PatternDifference> differences = new PatternRedosValidator()
                .findDifferences(model, shape, PatternParser.parse(pattern));

        assertThat(differences, hasSize(1));
        assertThat(differences.get(0).getId(), equalTo("NotAnalyzed"));
    }
}
