/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.is;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.Collections;
import java.util.Map;
import java.util.Random;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.pattern.PatternAmbiguity.Heuristic;
import software.amazon.smithy.pattern.PatternAmbiguity.Kind;

/**
 * The expected results were checked by timing the patterns with {@code java.util.regex} on Java 8, which backtracks
 * without the optimizations of later versions. The exponential patterns take about 10 times as long every 4 more
 * characters of input that almost matches, the polynomial ones take 4 times as long when the input doubles, and the
 * others are flat.
 */
public class PatternAmbiguityTest {

    private static PatternAmbiguity analyze(String pattern) {
        return PatternAmbiguity.analyze(PatternParser.parse(pattern).getRoot());
    }

    private static PatternAmbiguity analyze(PatternNode root, long maxLength) {
        return PatternAmbiguity.analyze(root, !PatternAmbiguity.isAnchoredAtStart(root), true, maxLength);
    }

    private static void assertKind(Kind expected, String... patterns) {
        for (String pattern : patterns) {
            assertThat(pattern, analyze(pattern).getKind(), equalTo(expected));
        }
    }

    @Test
    public void findsExponentialAmbiguity() {
        assertKind(Kind.EXPONENTIAL,
                "^(a+)+$",
                "^(a|a)*$",
                "^(a|aa)+$",
                "^(\\w|\\d)*$",
                "^(a*)*$",
                "^([a-z]+)*$",
                "^(\\w+\\s?)*$",
                "^(x+x+)+y$",
                "^(\\d+)+$",
                "(?i)^(a|A)+$",
                "^(?:a|a?)+$",
                "^(a{1,3})+$",
                "^(?:a{2,}){2,}$".replace("{2,}){2,}", "+)+"),
                "^((a|b)|(a|c))*$");
    }

    @Test
    public void findsPolynomialAmbiguity() {
        assertKind(Kind.POLYNOMIAL, "^a*a*$", "^\\d+\\d+$", "^(.*a){3}$", "^\\s*\\S*\\s*$".replace("\\S*", "\\s*"));
    }

    @Test
    public void endAnchorsKeepTheAmbiguityBeforeThem() {
        // Measured on Java 8: quadratic, 0.9 seconds for ^\\s+|\\s+$ on x, 40000 spaces, and x.
        for (String pattern : new String[] {"a*$", "\\s*$", "[ ]*$", "^\\s+|\\s+$"}) {
            PatternAmbiguity result = analyze(pattern);
            assertThat(pattern, result.getKind(), equalTo(Kind.POLYNOMIAL));
            assertThat(pattern, result.involvesSearch(), is(true));
        }
        // Each attempt starts with x, a or b, so no text is repeated in both loops, and it is linear.
        assertKind(Kind.NONE, "x\\s*$", "(?:a|b)\\s+$", "^a*$", "(?s)^.*foo.*$");
        // Anchored at the end like matches(), the pattern is not tried again after the end.
        PatternNode node = PatternParser.parse("^a+").getRoot();
        assertThat(PatternAmbiguity.analyze(node, false, false).getKind(), equalTo(Kind.NONE));
        assertThat(PatternAmbiguity.analyze(PatternParser.parse("^a*a*").getRoot(), false, false).getKind(),
                equalTo(Kind.POLYNOMIAL));
        assertThat(PatternAmbiguity.analyze(PatternParser.parse("^a*a*").getRoot(), false, true).getKind(),
                equalTo(Kind.NONE));
    }

    @Test
    public void endAssertionsWrittenAsLookaroundsAreEnds() {
        // Measured on Java 8: more than 5 seconds for 1000 characters, and about 1 second at 32000 for the others.
        assertKind(Kind.EXPONENTIAL, "^(?:(?:[ab])+)+(?=$)");
        assertKind(Kind.POLYNOMIAL, "a*(?=$)", "(?m)a*$", "a*(?![\\s\\S])", "a*(?=\\z)");
        assertKind(Kind.NONE, "^[0-9]+(?![\\s\\S])", "^[a-z]+(?=$)");
    }

    @Test
    public void assertionsThatCanFailAtTheEndKeepTheAmbiguityBeforeThem() {
        // Measured on Java 8 for a repeated: 90 ms and 106 ms at 22, doubling with each character. The engine
        // backtracks past the end of the loop when the assertion after it fails.
        assertKind(Kind.EXPONENTIAL, "^(?:a|a)*(?<=b)", "^(?:a|a)*\\b", "^(?:a|a)*(?<!a)");
        // Quadratic, 0.5 seconds at 20,000: the pattern can match empty only if the lookbehind holds, so it is tried
        // at every position.
        assertKind(Kind.POLYNOMIAL, "a*(?<=b)", "[a-z]+\\b");
        // The ways to reach the loop again go through the lookbehind, so the engine has a match to stop with.
        assertKind(Kind.NONE, "^(?:\\w+(?<=a))*");
        // Heuristic: the assertion at the start limits where the engine starts, so it is linear.
        assertKind(Kind.NONE, "\\b[a-z]+\\b");
    }

    @Test
    public void unanchoredPatternsAreTriedAtEveryPosition() {
        for (String pattern : new String[] {"\\s+$", "a+b", "[a-z]+@[a-z]+", "(?:ab)+c"}) {
            PatternAmbiguity result = analyze(pattern);
            assertThat(pattern, result.getKind(), equalTo(Kind.POLYNOMIAL));
            assertThat(pattern, result.involvesSearch(), is(true));
        }
        PatternAmbiguity anchored = analyze("^[a-z]+@[a-z]+$");
        assertThat(anchored.getKind(), equalTo(Kind.NONE));
    }

    @Test
    public void doesNotReportPatternsWithoutAmbiguity() {
        assertKind(Kind.NONE,
                "^[a-z]+$",
                "^a+b+$",
                "^(ab)*$",
                "^[a-z0-9]{1,64}$",
                "^\\d{3}-\\d{4}$",
                "^(a|b)*c$",
                "^(?:[a-z]+\\.)*[a-z]+$",
                "^[a-z]+(?:-[a-z]+)*$",
                "^((a)|(b))*$",
                "^(?:\\d{1,3}\\.){3}\\d{1,3}$",
                "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$".replace("[A-Za-z0-9.-]+\\.", "[A-Za-z0-9-]+\\."),
                "^(?=.*[a-z])(?=.*\\d).{8,}$",
                "^(AWS\\/)?(?=.{1,64}$)[A-Za-z0-9]+(?:[._-][A-Za-z0-9]+)*$",
                "^[^\\p{Cc}]+$",
                "^(a)(b)(c)$",
                "^(?:)$",
                "^$",
                "abc",
                "a",
                "a+",
                "[a-z]*");
    }

    @Test
    public void stopsAtTheFirstMatchWhenThePatternIsNotAnchoredAtTheEnd() {
        // The engine returns at the first match, so what follows the end of the pattern does not cost anything.
        assertKind(Kind.NONE, "a.*", "^a.*b", "^.*a$".replace(".*a", "a.*"));
        // For a string with no a, each start position scans to the end of the line.
        assertKind(Kind.POLYNOMIAL, ".*a");
    }

    @Test
    public void greedyOptionalTailsAreTriedBeforeTheMatch() {
        // The engine can stop after x, but a greedy ? first tries what follows, and backtracks all of it when it
        // fails. Measured on Java 8: 18.6 s for the first on abc. followed by 30 a and !, 2.1 s for the third on x,
        // 26 a and c, and 0.6 s for the fourth on x, 20,000 spaces and c.
        assertKind(Kind.EXPONENTIAL,
                "^[a-z]+(?:\\.(?:[a-z0-9]+-?)+\\.com)?",
                "^[^@]+(?:@(?:[a-z0-9]+\\.?)+\\.[a-z]{2,})?",
                "^x(?:(?:a|a)*b)?",
                "^x(?:(?:a|a)*b)*",
                "^(?>x(?:(?:a|a)*b)?)c");
        assertKind(Kind.POLYNOMIAL, "^x(?:\\s*\\s*b)?");
        // A lazy ? stops first, and a path that reaches the end of the pattern is not backtracked.
        assertKind(Kind.NONE, "^x(?:(?:a|a)*b)??", "^x(?:(?:a|a)*b)*?", "^(a|a)*", "(a|a)*", "^a+(?:a*b)?");
    }

    @Test
    public void emptyClassesMatchNothing() {
        assertKind(Kind.NONE, "^[a&&b]$", "[^\\s\\S]", "^(?:[a&&b](a|a)*|x)$");
        assertKind(Kind.EXPONENTIAL, "^(?:[a&&b]|(a|a)*)$");
    }

    @Test
    public void inputThatCannotFailIsNotARisk() {
        // Everything is accepted after the second .* but a line terminator, which does not match the dot.
        assertKind(Kind.POLYNOMIAL, "^.*foo.*$");
        // With the dot matching everything, anything that follows is accepted, so no input is rejected slowly.
        assertKind(Kind.NONE, "(?s)^.*foo.*$");
    }

    @Test
    public void reportsTheOffsetsOfTheParts() {
        PatternAmbiguity exponential = analyze("^(a+)+$");
        assertThat(exponential.getOffset(), equalTo(2));

        PatternAmbiguity polynomial = analyze("^a*a*$");
        assertThat(polynomial.getOffset(), equalTo(1));
        assertThat(polynomial.getOtherOffset(), equalTo(3));
        assertThat(polynomial.involvesSearch(), is(false));

        PatternAmbiguity search = analyze("\\s+$");
        assertThat(search.getKind(), equalTo(Kind.POLYNOMIAL));
        assertThat(search.getOffset(), equalTo(-1));
        assertThat(search.getOtherOffset(), equalTo(0));
        assertThat(search.involvesSearch(), is(true));

        // The x is not in a loop, so there is no ambiguity.
        assertThat(analyze("x\\s+$").getKind(), equalTo(Kind.NONE));
    }

    @Test
    public void usesTheAnchorsToChooseHowToAnalyze() {
        PatternNode anchored = PatternParser.parse("^a+$").getRoot();
        assertThat(PatternAmbiguity.isAnchoredAtStart(anchored), is(true));
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("a+$").getRoot()), is(false));
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("\\Aa").getRoot()), is(true));
        // Measured on Java 8: \Ga+b is linear, 1 ms for 40,000 a.
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("\\Ga").getRoot()), is(true));
        assertThat(analyze("\\Ga+b").getKind(), equalTo(Kind.NONE));
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("(?:^a|^b)").getRoot()), is(true));
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("^a|b").getRoot()), is(false));
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("(?=a)^b").getRoot()), is(true));
        // With the multiline flag the anchors match at every line.
        assertThat(PatternAmbiguity.isAnchoredAtStart(PatternParser.parse("(?m)^a").getRoot()), is(false));
    }

    @Test
    public void analyzesWithTheGivenAnchoring() {
        PatternNode root = PatternParser.parse("a+b").getRoot();

        assertThat(PatternAmbiguity.analyze(root, true, true).getKind(), equalTo(Kind.POLYNOMIAL));
        assertThat(PatternAmbiguity.analyze(root, false, true).getKind(), equalTo(Kind.NONE));
    }

    @Test
    public void reportsWhatItCannotAnalyze() {
        // Canonical equivalence cannot be represented.
        assertThrows(PatternAnalysisException.class, () -> analyze("^(?c)a$"));
    }

    @Test
    public void backreferencesAreIgnored() {
        // Heuristic. Measured on Java 8: ^(a+)+\1$ is exponential, from (a+)+.
        PatternAmbiguity exponential = analyze("^(a+)+\\1$");
        assertThat(exponential.getKind(), equalTo(Kind.EXPONENTIAL));
        assertThat(exponential.getHeuristics().contains(Heuristic.BACKREFERENCES_IGNORED), is(true));

        PatternAmbiguity none = analyze("^(a)\\1$");
        assertThat(none.getKind(), equalTo(Kind.NONE));
        assertThat(none.getHeuristics().contains(Heuristic.BACKREFERENCES_IGNORED), is(true));
        assertThat(analyze("^(?<x>a|b)\\k<x>$").getKind(), equalTo(Kind.NONE));
        assertThat(analyze("^[a-z]+$").getHeuristics().isEmpty(), is(true));
    }

    @Test
    public void atomicGroupsAndPossessiveQuantifiersAreRegions() {
        // Heuristic. Measured on Java 8: the first, third and fourth are fast, and the second is exponential.
        for (String pattern : new String[] {"^(?>(a+)+)b$",
                "^(a++)+$",
                "^(?:a++|b)+$",
                "^(?>a|a)*$".replace("*", "")}) {
            PatternAmbiguity result = analyze(pattern);
            assertThat(pattern, result.getKind(), equalTo(Kind.NONE));
            assertThat(pattern, result.getHeuristics().contains(Heuristic.ATOMIC_GROUPS), is(true));
        }
        // The group can fail inside of it.
        assertThat(analyze("^(?>(a+)+$)").getKind(), equalTo(Kind.EXPONENTIAL));
        // The ambiguity is outside of the atomic group.
        assertThat(analyze("^(?>a+)(?:b|b)*$").getKind(), equalTo(Kind.EXPONENTIAL));
        assertThat(analyze("^(?>a+)(?:b|b)*+$").getKind(), equalTo(Kind.NONE));
        assertThat(analyze("^(?>(a|a)*+)c$").getKind(), equalTo(Kind.NONE));

        // Each group is analyzed once, and not again for each group around it, which doubled the work per level.
        StringBuilder nested = new StringBuilder("^");
        for (int i = 0; i < 40; i++) {
            nested.append("(?>x");
        }
        nested.append("(?:a|a)*b");
        for (int i = 0; i < 40; i++) {
            nested.append(')');
        }
        assertThat(analyze(nested.append('c').toString()).getKind(), equalTo(Kind.EXPONENTIAL));
    }

    @Test
    public void shrinksTheCountsOfPatternsThatAreTooBig() {
        // Heuristic. 12 * 12 * 12 positions are too many, and they are loops with smaller counts.
        PatternAmbiguity result = analyze("^(?:(?:[a-z]{1,12}){1,12}){1,12}$");

        assertThat(result.getKind(), equalTo(Kind.EXPONENTIAL));
        assertThat(result.getHeuristics().contains(Heuristic.COUNTS_SHRUNK), is(true));
        // A pattern that is too big when shrunk is reported.
        StringBuilder huge = new StringBuilder("^");
        for (int i = 0; i < 1200; i++) {
            huge.append("[a-z]-");
        }
        assertThrows(PatternAnalysisException.class, () -> analyze(huge.append('$').toString()));
    }

    @Test
    public void limitsTheWorkOfTheAnalysis() {
        // A loop over 500 alternatives of one character has 250,000 pairs of edges for each pair of states, which
        // took over two minutes, so the analysis gives up.
        StringBuilder alternatives = new StringBuilder("^(?:");
        for (int i = 0; i < 500; i++) {
            alternatives.append(i == 0 ? "" : "|").appendCodePoint(0x4E00 + i);
        }
        String loop = alternatives.append(")*$").toString();
        PatternAnalysisException e = assertThrows(PatternAnalysisException.class, () -> analyze(loop));
        assertThat(e.getMessage(), equalTo("The pattern needs too much work to be analyzed for backtracking"));

        // Without cycles there is no infinite ambiguity, and the pairs of states are not looked at. This took over two
        // minutes too.
        StringBuilder optional = new StringBuilder("^");
        for (int i = 0; i < 900; i++) {
            optional.append("[ab]?");
        }
        assertKind(Kind.MANY_PATHS, optional.append('$').toString());
    }

    @Test
    public void findsPolynomialAmbiguityWithManyLoops() {
        // The word is short, and a depth first search used up its budget, and over 100 MB, far from it.
        StringBuilder loops = new StringBuilder("^");
        for (int i = 0; i < 80; i++) {
            loops.append("\\w+").append(i % 10);
        }
        assertKind(Kind.POLYNOMIAL, loops.toString());
    }

    @Test
    public void addsUpTheWorkOverTheWholeStringForTheLengthLimit() {
        // The paths at once of ^.*\S.*$ grow by one for each character, so the peak is the length, but the work is its
        // square: about 0.4 s for 20,000 characters on Java 8, and over a minute for 300,000.
        PatternNode node = PatternParser.parse("^.*\\S.*$").getRoot();
        assertThat(analyze(node, 1000).isBoundedByLength(), is(true));
        assertThat(analyze(node, 4000).isBoundedByLength(), is(true));
        assertThat(analyze(node, 10_000).isBoundedByLength(), is(false));
        // The count stops at 5,000 characters, and the work is projected from there.
        assertThat(analyze(node, 300_000).isBoundedByLength(), is(false));
        assertThat(analyze(node, 7_000_000).isBoundedByLength(), is(false));

        // Three loops that overlap are cubic.
        PatternNode cubic = PatternParser.parse("^[ -~]*[!-~]+[ -~]*$").getRoot();
        assertThat(analyze(cubic, 200).isBoundedByLength(), is(true));
        assertThat(analyze(cubic, 1024).isBoundedByLength(), is(false));
    }

    @Test
    public void usesTheLengthLimit() {
        // Heuristic. 2^10 paths are nothing, and 2^40 are too many.
        PatternNode exponential = PatternParser.parse("^(a|a)*$").getRoot();
        PatternAmbiguity bounded = analyze(exponential, 10);
        assertThat(bounded.getKind(), equalTo(Kind.EXPONENTIAL));
        assertThat(bounded.isBoundedByLength(), is(true));
        assertThat(bounded.getHeuristics().contains(Heuristic.LENGTH_LIMIT), is(true));
        assertThat(analyze(exponential, 40).isBoundedByLength(), is(false));
        assertThat(analyze(exponential, -1).isBoundedByLength(), is(false));

        // The strings of one kind of character, the greedy one and the shortest match all miss (cd|cd)*, so the word
        // that makes the ambiguity is counted too. Measured on Java 8: 18.3 s for b, 29 cd and ! (60 characters).
        PatternNode decoy = PatternParser.parse("^(?:aaaa!|b(?:cd|cd)*e)$").getRoot();
        assertThat(analyze(decoy, 60).isBoundedByLength(), is(false));
        assertThat(analyze(decoy, 20).isBoundedByLength(), is(true));

        PatternNode quadratic = PatternParser.parse("^[a-z]*[a-z]*$").getRoot();
        assertThat(analyze(quadratic, 100).isBoundedByLength(), is(true));
        // A polynomial of a high degree is not small, it has about 100 choose 10 paths.
        PatternNode degreeTen = PatternParser.parse("^(.*a){10}$").getRoot();
        assertThat(analyze(degreeTen, 100).isBoundedByLength(), is(false));

        PatternNode nested = PatternParser.parse("^(?:[a-z]{1,10}){1,10}$").getRoot();
        assertThat(analyze(nested, 100).getKind(), equalTo(Kind.MANY_PATHS));
        assertThat(analyze(nested, 20).getKind(), equalTo(Kind.NONE));
    }

    @Test
    public void approximatesBigCounts() {
        // Positions are limited, so counts above a limit are loops.
        assertThat(analyze("^[a-z]{1,255}$").getKind(), equalTo(Kind.NONE));
        assertThat(analyze("^[a-z]{100000}$").getKind(), equalTo(Kind.NONE));
        assertThat(analyze("^(?:[a-z]{1,10}){1,}$").getKind(), equalTo(Kind.EXPONENTIAL));
        PatternAmbiguity big = analyze("^(?:(?:[a-z]{1,30}){1,30}){1,30}$");
        assertThat(big.getKind(), equalTo(Kind.EXPONENTIAL));
        assertThat(big.getHeuristics().contains(Heuristic.COUNTS_APPROXIMATED), is(true));
    }

    @Test
    public void countsThePathsWhenTheAmbiguityIsFinite() {
        // Measured on Java 8 with 'a' repeated and then '!': 142 ms for {1,8}, 3.4 seconds for {1,9}, and more than
        // 4 seconds for {1,10}. {1,5} and {1,7} are instant.
        assertKind(Kind.MANY_PATHS, "^(?:[a-z]{1,9}){1,9}$", "^(?:[a-z]{1,10}){1,10}$");
        assertKind(Kind.NONE,
                "^(?:[a-z]{1,5}){1,5}$",
                "^(?:[a-z]{1,7}){1,7}$",
                "^(?:[a-z]{1,8}){1,8}$",
                "^(?:a|aa){1,14}$",
                "^[a-z]{1,10}[a-z]{1,10}[a-z]{1,10}$",
                "^(?:[a-z]{1,3}){1,8}$");

        PatternAmbiguity result = analyze("^(?:[a-z]{1,10}){1,10}$");
        assertThat(result.getPathCount() > 1e8, is(true));
        assertThat(result.getOffset() >= 0, is(true));
        assertThat(analyze("^[a-z]+$").getPathCount(), equalTo(0.0));
    }

    @Test
    public void countsOptionalParts() {
        // The parts that are written out are what makes it slow on Java 8 (835 ms for 26 of them) and shorter ones are
        // fast. Counted groups of an optional part, like (a?){30}, are also counted but engines are quicker with them.
        StringBuilder many = new StringBuilder("^");
        StringBuilder few = new StringBuilder("^");
        for (int i = 0; i < 30; i++) {
            many.append("a?");
        }
        for (int i = 0; i < 10; i++) {
            few.append("a?");
        }
        for (int i = 0; i < 30; i++) {
            many.append('a');
        }
        for (int i = 0; i < 10; i++) {
            few.append('a');
        }
        assertKind(Kind.MANY_PATHS, many.append('$').toString());
        // Java 8 and V8 are quick with this form (0 ms for an input of 29 a), others are not.
        assertKind(Kind.MANY_PATHS, "^(a?){30}a{30}$");
        assertKind(Kind.NONE, few.append('$').toString());
    }

    @Test
    public void infiniteAmbiguityIsReportedBeforeManyPaths() {
        assertKind(Kind.EXPONENTIAL, "^(?:[a-z]{1,10}){1,}$");
        assertKind(Kind.POLYNOMIAL, "^[a-z]*[a-z]*$");
    }

    @Test
    public void handlesFlagsAndClasses() {
        assertKind(Kind.NONE, "(?i)^[a-z]+$", "^[a-c]+[d-f]+$", "^\\p{L}+\\p{N}+$", "(?s)^.+\\n$".replace("\\n", "x"));
        assertKind(Kind.POLYNOMIAL, "^[a-c]+[b-d]+$", "^\\w+\\d+$", "^\\p{L}+[a-z]+$");
        assertKind(Kind.EXPONENTIAL, "^(?:[a-c]|[b-d])+$", "^(\\p{L}|[a-z])+$");
    }

    @Test
    public void randomPatternsAreAnalyzedOrReported() {
        Random random = new Random(5);
        int analyzed = 0;
        for (int i = 0; i < 300; i++) {
            String pattern = "^" + PatternAutomataTest.randomPattern(random, 3) + "$";
            try {
                analyze(pattern);
                analyzed++;
            } catch (PatternAnalysisException e) {
                // Too big.
            }
        }
        assertThat(analyzed > 250, is(true));
    }

    @Test
    public void analyzesThePatternsOfTheTask() {
        // The patterns that come from real models. Lookaheads are checked on their own, and the one with a
        // backreference cannot be analyzed.
        for (String pattern : PatternTestUtils.TASK_PATTERNS) {
            try {
                analyze(pattern);
            } catch (PatternAnalysisException e) {
                assertThat(pattern, pattern.contains("\\1"), is(true));
            }
        }
    }

    private static Map<Integer, Double> paths(String pattern) {
        return PatternAmbiguity.analyze(PatternParser.parse(pattern).getRoot()).getPathsByLength();
    }

    @Test
    public void estimatesThePathsForRiskyPatterns() {
        // The paths at once grow with the length, in a way that tells the degree.
        Map<Integer, Double> linear = paths("^a*a*$");
        assertThat(linear.get(PatternAmbiguity.SHORT_LENGTH), equalTo(101.0));
        assertThat(linear.get(PatternAmbiguity.LONG_LENGTH), equalTo(1001.0));

        Map<Integer, Double> quadratic = paths("^[a-z]*[a-z]*[a-z]*$");
        assertThat(quadratic.get(PatternAmbiguity.LONG_LENGTH) > 100_000, is(true));

        Map<Integer, Double> exponential = paths("^(a+)+$");
        assertThat(exponential.get(PatternAmbiguity.SHORT_LENGTH) > 1e20, is(true));
    }

    @Test
    public void estimatesAreEmptyWithoutRisk() {
        assertThat(paths("^[a-z]+$").isEmpty(), is(true));
        assertThat(PatternAmbiguity.analyze(PatternParser.parse("^(?:[a-z]{1,10}){1,10}$").getRoot())
                .getPathsByLength()
                .isEmpty(), is(true));
    }

    @Test
    public void estimatesTryARepeatedMatch() {
        // The pattern needs literals between the repeats, so a string of one character does not exercise them, but a
        // match of the pattern repeated does.
        assertThat(paths("^arn:.+:mediaconnect.+:flow:.+$").get(PatternAmbiguity.LONG_LENGTH) > 100, is(true));
    }

    @Test
    public void estimatesDoNotGoPastTheLengthLimit() {
        PatternNode node = PatternParser.parse("^a*a*$").getRoot();
        assertThat(analyze(node, 30).getPathsByLength().isEmpty(), is(true));
        assertThat(analyze(node, 500).getPathsByLength().keySet(),
                equalTo(Collections.singleton(PatternAmbiguity.SHORT_LENGTH)));
    }

    @Test
    public void workThatOverflowsIsNotBounded() {
        // The counts overflow a double, which must not read as a small amount of work.
        PatternNode node = PatternParser.parse("^(a|a)*$").getRoot();
        assertThat(analyze(node, 1_000_000).isBoundedByLength(), is(false));
        assertThat(analyze(node, Long.MAX_VALUE).isBoundedByLength(), is(false));
    }
}
