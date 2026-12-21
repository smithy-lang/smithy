/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.instanceOf;
import static org.hamcrest.Matchers.not;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.EnumSet;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.pattern.PatternNode.Group;
import software.amazon.smithy.pattern.PatternNode.Repeat;

public class PatternNodeTest {

    private static final Set<PatternFlag> NONE = EnumSet.noneOf(PatternFlag.class);

    @Test
    public void equalityIgnoresOffsets() {
        PatternNode parsed = PatternParser.parse("ab").getRoot();
        PatternNode built = PatternNode.Sequence.of(
                Arrays.asList(PatternNode.Literal.of('a', NONE), PatternNode.Literal.of('b', NONE)),
                NONE);

        assertThat(built, equalTo(parsed));
        assertThat(built.hashCode(), equalTo(parsed.hashCode()));
        assertThat(built.getStart(), equalTo(PatternNode.NO_OFFSET));
        assertThat(built.getEnd(), equalTo(PatternNode.NO_OFFSET));
    }

    @Test
    public void equalityIncludesFlags() {
        assertThat(PatternParser.parse("(?i)a").getRoot(), not(equalTo(PatternParser.parse("a").getRoot())));
        assertThat(PatternParser.parse("(?i)a").getRoot().equals(PatternNode.Literal.of('a', NONE)), equalTo(false));
    }

    @Test
    public void hashesUnnamedGroupsAndNumberedBackreferences() {
        PatternNode first = PatternParser.parse("(a)(?:b)(?=c)\\1").getRoot();
        PatternNode second = PatternParser.parse("(a)(?:b)(?=c)\\1").getRoot();

        assertThat(first.hashCode(), equalTo(second.hashCode()));
        assertThat(first.hashCode(), not(equalTo(PatternParser.parse("(?<n>a)(?:b)(?=c)\\1").getRoot().hashCode())));
    }

    @Test
    public void hashCodesAreStableAcrossJvms() {
        // Hashes must not depend on identity hash codes so hash ordered output is reproducible.
        assertThat(PatternParser.parse(".").getRoot().hashCode(), equalTo(Objects.hash("dot", NONE)));
    }

    @Test
    public void flagsAreResolvedAndNeverIncludeComments() {
        Set<PatternFlag> flags = EnumSet.of(PatternFlag.COMMENTS, PatternFlag.UNICODE_CHARACTER_CLASS);

        assertThat(PatternNode.Literal.of('a', flags).getFlags(),
                equalTo(EnumSet.of(PatternFlag.UNICODE_CHARACTER_CLASS)));
    }

    @Test
    public void collectionsAreCopiedAndUnmodifiable() {
        List<PatternNode> elements = new ArrayList<>();
        elements.add(PatternNode.Literal.of('a', NONE));
        PatternNode.Sequence sequence = PatternNode.Sequence.of(elements, NONE);
        elements.clear();

        assertThat(sequence.getElements().size(), equalTo(1));
        assertThrows(UnsupportedOperationException.class, () -> sequence.getElements().clear());
        assertThrows(UnsupportedOperationException.class, () -> sequence.getFlags().clear());
    }

    @Test
    public void factoriesValidateTheirArguments() {
        PatternNode a = PatternNode.Literal.of('a', NONE);

        assertThrows(IllegalArgumentException.class, () -> PatternNode.Literal.of(-1, NONE));
        assertThrows(IllegalArgumentException.class, () -> PatternNode.Literal.of(0x110000, NONE));
        assertThrows(IllegalArgumentException.class, () -> PatternNode.ClassRange.of('b', 'a', NONE));
        assertThrows(IllegalArgumentException.class,
                () -> Repeat.of(a, 5, 2, Repeat.Mode.GREEDY, NONE));
        assertThrows(IllegalArgumentException.class,
                () -> Repeat.of(a, -1, Repeat.UNBOUNDED, Repeat.Mode.GREEDY, NONE));
        assertThrows(IllegalArgumentException.class,
                () -> PatternNode.CharClass.of(false, Collections.emptyList(), NONE));
        assertThrows(IllegalArgumentException.class,
                () -> PatternNode.ClassOperand.of(Collections.<PatternNode>singletonList(
                        PatternNode.Anchor.of(PatternNode.Anchor.Kind.LINE_START, NONE)),
                        NONE));
        assertThrows(IllegalArgumentException.class,
                () -> PatternNode.CharClass.of(false,
                        Collections.singletonList(PatternNode.ClassOperand.of(Collections.emptyList(),
                                NONE)),
                        NONE));
        assertThrows(IllegalArgumentException.class,
                () -> PatternNode.Alternation.of(Collections.singletonList(a), NONE));
        assertThrows(IllegalArgumentException.class, () -> PatternNode.Property.of("", false, NONE));
        assertThrows(IllegalArgumentException.class, () -> PatternNode.Property.of("L}", false, NONE));
    }

    @Test
    public void childrenAreInOrderOfAppearance() {
        PatternNode root = PatternParser.parse("a(?:b|c)*[d-e&&f]").getRoot();

        PatternNode repeat = root.getChildren().get(1);
        PatternNode alternation = ((Group) repeat.getChildren().get(0)).getChildren().get(0);
        assertThat(root.getChildren().size(), equalTo(3));
        assertThat(alternation.getChildren().size(), equalTo(2));
        PatternNode charClass = root.getChildren().get(2);
        assertThat(charClass.getChildren().size(), equalTo(2));
        assertThat(charClass.getChildren().get(0).getChildren().get(0), instanceOf(PatternNode.ClassRange.class));
        assertThat(root.getChildren().get(0).getChildren().isEmpty(), equalTo(true));
    }

    @Test
    public void defaultVisitorSendsEverythingToTheDefault() {
        PatternNode.Visitor<String> visitor = new PatternNode.Visitor.Default<>() {
            @Override
            protected String getDefault(PatternNode node) {
                return "default";
            }

            @Override
            public String visitDot(PatternNode.Dot node) {
                return "dot";
            }
        };

        assertThat(PatternParser.parse(".").getRoot().accept(visitor), equalTo("dot"));
        assertThat(PatternParser.parse("a").getRoot().accept(visitor), equalTo("default"));
        assertThat(PatternParser.parse("[a]").getRoot().accept(visitor), equalTo("default"));
    }

    @Test
    public void builtNodesWriteAndReparse() {
        PatternNode.CharClass digits = PatternNode.CharClass.of(false,
                Collections.singletonList(PatternNode.ClassOperand.of(
                        Arrays.asList(PatternNode.ClassRange.of('0', '9', NONE),
                                PatternNode.Literal.of('-', NONE)),
                        NONE)),
                NONE);
        PatternNode digitRun = Repeat.of(digits, 1, 3, Repeat.Mode.POSSESSIVE, NONE);
        PatternNode pattern = PatternNode.Sequence.of(
                Arrays.asList(PatternNode.Anchor.of(PatternNode.Anchor.Kind.LINE_START, NONE),
                        digitRun,
                        PatternNode.Anchor.of(PatternNode.Anchor.Kind.LINE_END, NONE)),
                NONE);

        assertThat(pattern.toString(), equalTo("^[0-9\\-]{1,3}+$"));
        assertThat(PatternParser.parse(pattern.toString()).getRoot(), equalTo(pattern));
    }
}
