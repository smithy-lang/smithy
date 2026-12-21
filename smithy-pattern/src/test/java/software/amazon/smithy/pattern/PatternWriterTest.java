/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;

public class PatternWriterTest {

    private static String roundTrip(String pattern) {
        return PatternWriter.write(PatternParser.parse(pattern).getRoot());
    }

    @ParameterizedTest
    @MethodSource("canonicalPatterns")
    public void writesCanonicalPatterns(String pattern, String expected) {
        assertThat(roundTrip(pattern), equalTo(expected));
    }

    static Stream<Arguments> canonicalPatterns() {
        return Stream.of(
                Arguments.of("abc", "abc"),
                Arguments.of("a.b", "a.b"),
                Arguments.of("a|b|c", "a|b|c"),
                Arguments.of("(a)(?:b)(?<n>c)\\k<n>\\1", "(a)(?:b)(?<n>c)\\k<n>\\1"),
                Arguments.of("(?=a)(?!b)(?<=c)(?<!d)(?>e)", "(?=a)(?!b)(?<=c)(?<!d)(?>e)"),
                Arguments.of("a?b*c+d{2}e{2,}f{2,3}", "a?b*c+d{2}e{2,}f{2,3}"),
                Arguments.of("a??b*?c+?d{2}?", "a??b*?c+?d{2}?"),
                Arguments.of("a?+b*+c++d{2}+", "a?+b*+c++d{2}+"),
                Arguments.of("a{0,1}b{0,}c{1,}d{1,1}", "a?b*c+d{1}"),
                Arguments.of("(?:ab)*", "(?:ab)*"),
                Arguments.of("(?:a|b)+", "(?:a|b)+"),
                Arguments.of("(?:a*)*", "(?:a*)*"),
                Arguments.of("\\d\\D\\s\\S\\w\\W\\h\\H\\v\\V", "\\d\\D\\s\\S\\w\\W\\h\\H\\v\\V"),
                Arguments.of("\\b\\B\\A\\G\\Z\\z\\R", "\\b\\B\\A\\G\\Z\\z\\R"),
                Arguments.of("\\p{L}\\P{Lu}\\pN", "\\p{L}\\P{Lu}\\p{N}"),
                Arguments.of("\\t\\n\\r\\f\\a\\e", "\\x09\\x0a\\x0d\\x0c\\x07\\x1b"),
                Arguments.of("\\x41\\x{41}\\u0041\\0101\\cA", "AAAA\\x01"),
                Arguments.of("\\.\\*\\(\\)\\[\\]\\{\\}\\|\\^\\$\\\\", "\\.\\*\\(\\)\\[\\]\\{\\}\\|\\^\\$\\\\"),
                Arguments.of("\\Qa.b\\E+", "a\\.b+"),
                Arguments.of("\\Q1\\E", "1"),
                Arguments.of("\\Qa1\\E", "a1"),
                Arguments.of("[a-z]", "[a-z]"),
                Arguments.of("[^a-c\\d]", "[^a-c\\d]"),
                Arguments.of("[a-z&&[^aeiou]]", "[a-z&&[^aeiou]]"),
                // Java 8 and 11 drop a nested class that comes before the other items of a right operand.
                Arguments.of("[a-z&&[b]c]", "[a-z&&c[b]]"),
                Arguments.of("[\\w&&c\\d&&&]", "[\\w&&c\\&[c\\d&&]]"),
                Arguments.of("[\\]\\[\\^\\-\\&\\\\]", "[\\]\\[\\^\\-\\&\\\\]"),
                Arguments.of("[]a]", "[\\]a]"),
                Arguments.of("[a-]", "[a\\-]"),
                Arguments.of("[a&b]", "[a\\&b]"),
                Arguments.of("{2}", "(?:){2}"),
                Arguments.of("a{2}{3}", "a{2}(?:){3}"),
                Arguments.of("(a)\\11", "(a)\\1(?:)1"),
                Arguments.of("^$", "^$"));
    }

    @Test
    public void writesWhitespaceAndCommentCharactersAsHexEscapes() {
        assertThat(roundTrip("a\\ b\\#c\\\t"), equalTo("a\\x20b\\#c\\x09"));
        assertThat(roundTrip("[ #]"), equalTo("[\\x20\\#]"));
    }

    @Test
    public void writesOnlyPrintableAsciiAsIs() {
        // The output must not depend on the Unicode data of the JDK that writes it.
        assertThat(roundTrip("é\uD83D\uDE00\u4e2d"), equalTo("\\xe9\\x{1f600}\\x{4e2d}"));
        assertThat(roundTrip("\\x{1F600}"), equalTo("\\x{1f600}"));
        assertThat(roundTrip("[é-ü]"), equalTo("[\\xe9-\\xfc]"));
        assertThat(roundTrip("\\u0000\\x7f"), equalTo("\\x00\\x7f"));
    }

    @Test
    public void derivesInlineFlagsFromTheFlagsOfNodes() {
        assertThat(roundTrip("(?i)ab"), equalTo("(?i)ab"));
        assertThat(roundTrip("a(?i)b(?-i)c"), equalTo("a(?i)b(?-i)c"));
        assertThat(roundTrip("(?i)a(?s)b(?-i)c"), equalTo("(?i)a(?s)b(?-i)c"));
        assertThat(roundTrip("(?x) a b"), equalTo("ab"));
    }

    @Test
    public void usesGroupFlagsWhenTheBodyHasOtherFlags() {
        assertThat(roundTrip("(?i:a)b"), equalTo("(?i:a)b"));
        assertThat(roundTrip("(?:(?i)a)b"), equalTo("(?i:a)b"));
        assertThat(roundTrip("(?i)(?-i:a)b"), equalTo("(?i)(?-i:a)b"));
        assertThat(roundTrip("(?:a(?i)b)c"), equalTo("(?:a(?i)b)c"));
    }

    @Test
    public void flagsAreRestoredAtTheEndOfGroupsAndKeepGoingAcrossAlternatives() {
        assertThat(roundTrip("(a(?i)b)c"), equalTo("(a(?i)b)c"));
        assertThat(roundTrip("a(?i)b|c"), equalTo("a(?i)b|c"));
        assertThat(roundTrip("(?:a(?i)b|c)d"), equalTo("(?:a(?i)b|c)d"));
    }

    @Test
    public void unicodeCharacterClassImpliesUnicodeCase() {
        assertThat(roundTrip("(?U)a"), equalTo("(?U)a"));
        assertThat(roundTrip("(?u)a(?U)b"), equalTo("(?u)a(?U)b"));
        // (?-u) turns UNICODE_CASE off again, so (?iU)(?-u)k does not match the Kelvin sign.
        assertThat(roundTrip("(?iU)(?-u)k"), equalTo("(?iU-u)k"));
    }

    @Test
    public void aNodeIsWrittenWithTheFlagsOfItsContext() {
        PatternNode body = ((PatternNode.Group) PatternParser.parse("(?i:ab)").getRoot()).getBody();

        assertThat(body.toString(), equalTo("(?i)ab"));
        assertThat(PatternParser.parse("(?i)a").getRoot().toString(), equalTo("(?i)a"));
    }

    @Test
    public void wrapsNodesThatCannotBeQuantifiedOrSequenced() {
        Set<PatternFlag> none = EnumSet.noneOf(PatternFlag.class);
        PatternNode a = PatternNode.Literal.of('a', none);
        PatternNode b = PatternNode.Literal.of('b', none);
        PatternNode ab = PatternNode.Sequence.of(Arrays.asList(a, b), none);
        PatternNode either = PatternNode.Alternation.of(Arrays.asList(a, b), none);

        assertThat(PatternNode.Repeat.of(ab, 0, PatternNode.Repeat.UNBOUNDED, PatternNode.Repeat.Mode.GREEDY, none)
                .toString(), equalTo("(?:ab)*"));
        assertThat(PatternNode.Repeat.of(PatternNode.Repeat.of(a, 1, 2, PatternNode.Repeat.Mode.GREEDY, none),
                2,
                3,
                PatternNode.Repeat.Mode.GREEDY,
                none).toString(), equalTo("(?:a{1,2}){2,3}"));
        assertThat(PatternNode.Sequence.of(Arrays.asList(a, either, b), none).toString(), equalTo("a(?:a|b)b"));
    }

    @Test
    public void cannotTurnUnicodeCharacterClassOff() {
        Set<PatternFlag> unicode = EnumSet.of(PatternFlag.UNICODE_CHARACTER_CLASS, PatternFlag.UNICODE_CASE);
        Set<PatternFlag> none = EnumSet.noneOf(PatternFlag.class);
        PatternNode node = PatternNode.Sequence.of(
                Arrays.asList(PatternNode.Literal.of('a', unicode), PatternNode.Literal.of('b', none)),
                none);

        assertThrows(IllegalStateException.class, node::toString);
    }

    @Test
    public void separatesANumericBackreferenceFromADigitInAnotherSequence() {
        Set<PatternFlag> none = EnumSet.noneOf(PatternFlag.class);
        // Group and backreference nodes only come from the parser.
        List<PatternNode> parsed = ((PatternNode.Sequence) PatternParser.parse("(a)\\1").getRoot()).getElements();
        PatternNode group = parsed.get(0);
        PatternNode backreference = parsed.get(1);
        List<PatternNode> groups = new ArrayList<>(Collections.nCopies(11, group));
        PatternNode tree = PatternNode.Sequence.of(Arrays.asList(
                PatternNode.Sequence.of(groups, none),
                PatternNode.Sequence.of(Arrays.asList(group, backreference), none),
                PatternNode.Literal.of('1', none)), none);

        String written = PatternWriter.write(tree);
        assertThat(written, written.endsWith("(a)\\1(?:)1"), equalTo(true));
    }
}
