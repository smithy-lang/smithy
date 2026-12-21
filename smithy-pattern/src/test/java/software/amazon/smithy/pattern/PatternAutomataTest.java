/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.is;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;

public class PatternAutomataTest {

    /** The automaton of the strings that a pattern matches as a whole, like {@code Matcher.matches()}. */
    private static PatternDfa dfa(String pattern, int maxStates) {
        return PatternDfa.ofPattern(PatternParser.parse("^(?:" + pattern + ")$").getRoot(), maxStates);
    }

    private static PatternDfa dfa(String pattern) {
        return dfa(pattern, PatternTestUtils.MAX_STATES);
    }

    /** All the strings up to a length over an alphabet. */
    private static List<String> strings(String alphabet, int maxLength) {
        List<String> result = new ArrayList<>();
        result.add("");
        int start = 0;
        for (int length = 1; length <= maxLength; length++) {
            int end = result.size();
            for (int i = start; i < end; i++) {
                for (int j = 0; j < alphabet.length(); j++) {
                    result.add(result.get(i) + alphabet.charAt(j));
                }
            }
            start = end;
        }
        return result;
    }

    private static final int TEST_MAX_STATES = 3000;

    /**
     * @return false if the automaton was too big to be checked.
     */
    private static boolean assertMatchesLikeJava(String pattern, List<String> inputs) {
        Pattern java = Pattern.compile(pattern);
        PatternDfa dfa;
        try {
            dfa = dfa(pattern, TEST_MAX_STATES);
        } catch (PatternAnalysisException e) {
            return false;
        }
        PatternDfa minimal = dfa.minimize();
        PatternDfa complement = minimal.complement();
        for (String input : inputs) {
            boolean expected = java.matcher(input).matches();
            String where = pattern + " on '" + input.replace("\n", "\\n") + "'";
            assertThat("dfa " + where, dfa.accepts(input), equalTo(expected));
            assertThat("minimal " + where, minimal.accepts(input), equalTo(expected));
            assertThat("complement " + where, complement.accepts(input), equalTo(!expected));
        }
        return true;
    }

    @Test
    public void matchesLikeJavaForBasicPatterns() {
        List<String> inputs = strings("abc1 ", 4);
        for (String pattern : new String[] {"",
                "a",
                "ab",
                "a|b",
                "a|bc|",
                "(a|b)c",
                "a*",
                "a+",
                "a?",
                "(ab)*",
                "(a|b)*c",
                "a{2}",
                "a{2,}",
                "a{2,3}",
                "a{0}",
                "a{0,2}",
                "(a{2}){2}",
                "(?:a|b){1,3}c?",
                "[ab]",
                "[^a]",
                "[a-c]+",
                "[^a-b1]*",
                ".",
                ".*",
                "..",
                "a.c",
                "\\d",
                "\\D+",
                "\\w+",
                "\\W",
                "\\s",
                "\\S*",
                "[\\d&&[^1]]",
                "[a-c&&[^b]]",
                "[^a&&b]",
                "[abc&&[^b]c]",
                "a*?",
                "a+?b",
                "(a*)*",
                "(a|a)*",
                "(a*)+b",
                "(?:)",
                "(a)(b)",
                "(?<n>a)b",
                "[]a]",
                "[a-]",
                "\\.",
                "\\Qa.b\\E",
                "a{1,3}?b",
                "((a|b)c)*",
                "(a?){3}"}) {
            assertMatchesLikeJava(pattern, inputs);
        }
    }

    @Test
    public void matchesLikeJavaWithFlags() {
        List<String> inputs = strings("aAbB\n1", 4);
        for (String pattern : new String[] {"(?i)a",
                "(?i)ab",
                "(?i)[a-b]+",
                "(?i)[^a]",
                "(?i:a)b",
                "a(?i)b",
                "(a(?i)b)A",
                "(?s).",
                "(?s).*",
                "(?d).",
                ".",
                "(?i)[a-b&&[^A]]",
                "(?i)\\w",
                "(?i)[ab]|c",
                "(?-i)a",
                "(?is).+"}) {
            assertMatchesLikeJava(pattern, inputs);
        }
    }

    @Test
    public void matchesLikeJavaWithUnicode() {
        // Letters with special case mappings, a supplementary character, spaces, and a lone digit.
        String alphabet = "kK\u212Aiı\u0130sſSσςΣ\uD83D\uDE00 \u00a0\u2028Ǆǅǆ٣x";
        List<String> inputs = new ArrayList<>();
        for (int i = 0; i < alphabet.length(); i++) {
            int cp = alphabet.codePointAt(i);
            if (Character.isHighSurrogate(alphabet.charAt(i))) {
                i++;
            }
            inputs.add(new String(Character.toChars(cp)));
        }
        inputs.add("");
        List<String> single = new ArrayList<>(inputs);
        for (String a : single) {
            for (String b : single) {
                inputs.add(a + b);
            }
        }
        for (String pattern : new String[] {"(?iu)k",
                "(?i)k",
                "(?iu)[a-z]",
                "(?i)[a-z]",
                "(?iu)[^k]",
                "(?iu)s",
                "(?iu)i",
                "(?iu)σ",
                "(?iu)[σ]",
                "(?iu)ǆ",
                "(?iu)[a-k]+",
                "(?U)\\w",
                "(?U)\\d",
                "(?U)\\s",
                "(?U)\\W+",
                "\\d",
                "\\w",
                "\\s",
                ".",
                "(?s).",
                "\\p{L}",
                "\\p{Lu}",
                "\\P{L}",
                "\\p{IsAlphabetic}",
                "\\p{javaLowerCase}",
                "[\\p{L}&&[^a]]",
                "\\p{Nd}+",
                "\\h",
                "\\v",
                "\\H",
                "\\R",
                "\\R+",
                "[\\R]".substring(0, 0),
                "[\uD83D\uDE00x]",
                "[^\uD83D\uDE00]"}) {
            assertMatchesLikeJava(pattern, inputs);
        }
    }

    private static final String[] ATOMS = {"a",
            "b",
            "c",
            "A",
            "1",
            ".",
            "[ab]",
            "[^a]",
            "[a-c]",
            "\\d",
            "\\w",
            "\\s",
            "[A-b]",
            "[^b-c1]",
            "(?:)",
            "\\D",
            "[a\\d]",
            "[\\w&&[^a]]"};

    static String randomPattern(Random random, int depth) {
        StringBuilder builder = new StringBuilder();
        int count = 1 + random.nextInt(3);
        for (int i = 0; i < count; i++) {
            String atom;
            int choice = random.nextInt(depth > 0 ? 5 : 2);
            if (choice <= 1) {
                atom = ATOMS[random.nextInt(ATOMS.length)];
            } else if (choice == 2) {
                atom = "(" + randomPattern(random, depth - 1) + ")";
            } else if (choice == 3) {
                atom = "(?:" + randomPattern(random, depth - 1) + "|" + randomPattern(random, depth - 1) + ")";
            } else {
                atom = "(?i:" + randomPattern(random, depth - 1) + ")";
            }
            builder.append(atom);
            switch (random.nextInt(10)) {
                case 0:
                    builder.append('*');
                    break;
                case 1:
                    builder.append('+');
                    break;
                case 2:
                    builder.append('?');
                    break;
                case 3:
                    builder.append("{").append(random.nextInt(3)).append("}");
                    break;
                case 4:
                    builder.append("{1,").append(1 + random.nextInt(3)).append("}");
                    break;
                case 5:
                    builder.append("{2,}");
                    break;
                case 6:
                    builder.append("*?");
                    break;
                default:
                    break;
            }
        }
        return builder.toString();
    }

    @Test
    public void matchesLikeJavaForRandomPatterns() {
        Random random = new Random(2024);
        List<String> inputs = strings("abA1 -", 4);
        int checked = 0;
        for (int i = 0; i < 400; i++) {
            if (assertMatchesLikeJava(randomPattern(random, 3), inputs)) {
                checked++;
            }
        }
        assertThat("most of the patterns are small enough", checked > 300, is(true));
    }

    @Test
    public void combinesAutomataLikeSets() {
        Random random = new Random(99);
        List<String> inputs = strings("abA1 ", 4);
        for (int i = 0; i < 150; i++) {
            String first = randomPattern(random, 2);
            String second = randomPattern(random, 2);
            Pattern a = Pattern.compile(first);
            Pattern b = Pattern.compile(second);
            PatternDfa dfaA;
            PatternDfa dfaB;
            try {
                dfaA = dfa(first, TEST_MAX_STATES).minimize();
                dfaB = dfa(second, TEST_MAX_STATES).minimize();
            } catch (PatternAnalysisException e) {
                continue;
            }
            PatternDfa and = dfaA.intersect(dfaB, PatternTestUtils.MAX_STATES);
            for (String input : inputs) {
                boolean inA = a.matcher(input).matches();
                boolean inB = b.matcher(input).matches();
                String where = first + " and " + second + " on '" + input + "'";
                assertThat("and " + where, and.accepts(input), equalTo(inA && inB));
            }
            assertThat(dfaA.isEquivalentTo(dfaA.minimize(), PatternTestUtils.MAX_STATES), is(true));
            assertThat(dfaA.intersect(dfaA.complement(), PatternTestUtils.MAX_STATES).isEmpty(), is(true));
            assertThat(dfaA.complement().complement().isEquivalentTo(dfaA, PatternTestUtils.MAX_STATES), is(true));
        }
    }

    private static void assertSameStructure(PatternDfa a, PatternDfa b) {
        assertThat(a.getStateCount(), equalTo(b.getStateCount()));
        assertThat(a.getClassCount(), equalTo(b.getClassCount()));
        for (int c = 0; c < a.getClassCount(); c++) {
            assertThat(a.getClassSet(c), equalTo(b.getClassSet(c)));
        }
        for (int s = 0; s < a.getStateCount(); s++) {
            assertThat(a.isAccepting(s), equalTo(b.isAccepting(s)));
            for (int c = 0; c < a.getClassCount(); c++) {
                assertThat(a.getTarget(s, c), equalTo(b.getTarget(s, c)));
            }
        }
    }

    @Test
    public void minimalAutomataForTheSameStringsAreIdentical() {
        String[][] same = {
                {"a|b", "[ab]"},
                {"(a*)*", "a*"},
                {"a{2,3}", "aa|aaa"},
                {"(a|b)*", "(a*b*)*"},
                {"a+", "aa*"},
                {"(?:)", ""},
                {"[a-c]|[b-d]", "[a-d]"},
                {"(?i)a", "[aA]"},
                {"\\d", "[0-9]"},
                {"[^a]", "[\\x00-`b-\\x{10FFFF}]"},
                {"a?a?", "a{0,2}"},
        };
        for (String[] pair : same) {
            assertSameStructure(dfa(pair[0]).minimize(), dfa(pair[1]).minimize());
            assertThat(pair[0] + " " + pair[1],
                    dfa(pair[0]).isEquivalentTo(dfa(pair[1]), PatternTestUtils.MAX_STATES),
                    is(true));
        }
        assertThat(dfa("a*").isEquivalentTo(dfa("a+"), PatternTestUtils.MAX_STATES), is(false));
        assertThrows(PatternAnalysisException.class, () -> dfa("a{20}").isEquivalentTo(dfa("a{20}"), 10));
    }

    @Test
    public void minimizingIsIdempotentAndSmall() {
        assertThat(dfa("a*").minimize().getStateCount(), equalTo(2));
        assertThat(dfa("(a|b)*abb").minimize().getStateCount(), equalTo(5));
        assertThat(dfa("(a|b)*abb").minimize().getClassCount(), equalTo(3));
        assertSameStructure(dfa("(a|b)*abb").minimize(), dfa("(a|b)*abb").minimize().minimize());
        assertThat(dfa("[^\\x00-\\x{10FFFF}]").minimize().getStateCount(), equalTo(1));
        assertThat(dfa("[^\\x00-\\x{10FFFF}]").isEmpty(), is(true));
        assertThat(dfa("a").isEmpty(), is(false));
        assertThat(dfa("[\\x00-\\x{10FFFF}]*").complement().isEmpty(), is(true));
    }

    @Test
    public void reportsConstructsThatAreNotSupported() {
        for (String pattern : new String[] {"(a)\\1",
                "(?>a)",
                "a*+",
                "a++",
                "(?c)a"}) {
            assertThrows(PatternAnalysisException.class, () -> dfa(pattern), pattern);
        }
    }

    @Test
    public void limitsTheNumberOfStates() {
        assertThrows(PatternAnalysisException.class, () -> dfa("a{1,100000}"));
        assertThrows(PatternAnalysisException.class, () -> dfa("a{2147483647}"));

        // The strings with an a 16 characters from the end need 2^16 states, and one more for the other characters.
        String blowup = "[ab]*a[ab]{15}";
        assertThrows(PatternAnalysisException.class, () -> dfa(blowup, 1000));
        assertThat(dfa(blowup).minimize().getStateCount(), equalTo((1 << 16) + 1));

        // Running out of states is reported as too large, not as a construct that is not supported, also when it
        // happens combining two automata.
        PatternAnalysisException small = assertThrows(PatternAnalysisException.class, () -> dfa(blowup, 1000));
        assertThat(small.isTooLarge(), is(true));
        PatternDfa first = dfa(blowup);
        PatternDfa second = dfa("[ab]*b[ab]{15}");
        PatternAnalysisException combined = assertThrows(PatternAnalysisException.class,
                () -> first.intersect(second, PatternTestUtils.MAX_STATES));
        assertThat(combined.isTooLarge(), is(true));
    }

    @Test
    public void limitsTheWorkWithAMarginOverTheStates() {
        // Not anchored at the start, each state follows about 45,000 edges, and a limit of 20,000 for each state of the
        // limit refused it, although it needs half of the 10,000 states of the rewriter.
        PatternNode unanchored = PatternParser.parse("[ -~]{1,1600}/$").getRoot();
        assertThat(PatternDfa.ofPattern(unanchored, 10_000).getStateCount(), equalTo(4804));
    }

    @Test
    public void deepPatternsAreAnalysisErrors() {
        StringBuilder pattern = new StringBuilder();
        // The parser allows 200 nested groups, and dfa() adds one.
        for (int i = 0; i < PatternParser.MAX_NESTING - 1; i++) {
            pattern.append("(?:a");
        }
        for (int i = 0; i < PatternParser.MAX_NESTING - 1; i++) {
            pattern.append(")*");
        }

        // Either the automaton is built or it is reported as too deep, never a StackOverflowError.
        try {
            dfa(pattern.toString());
        } catch (PatternAnalysisException e) {
            assertThat(e.getMessage().isEmpty(), is(false));
        }
    }

    @Test
    public void buildsAutomataFromNfas() {
        // (a|b)*c with an epsilon loop, written by hand: 0 -a-> 1, 0 -b-> 1, 1 -eps-> 0, 1 -c-> 2.
        List<List<PatternNfa.Edge>> edges = new ArrayList<>();
        for (int i = 0; i < 3; i++) {
            edges.add(new ArrayList<PatternNfa.Edge>());
        }
        edges.get(0).add(new PatternNfa.Edge(PatternCharSet.of('a', 'b'), 1));
        edges.get(1).add(new PatternNfa.Edge(null, 0));
        edges.get(1).add(new PatternNfa.Edge(PatternCharSet.of('c'), 2));
        PatternNfa nfa = new PatternNfa(edges, 0, 2);

        assertThat(
                PatternDfa.of(nfa, PatternTestUtils.MAX_STATES)
                        .isEquivalentTo(dfa("[ab]+c"), PatternTestUtils.MAX_STATES),
                is(true));
        assertThrows(PatternAnalysisException.class, () -> PatternDfa.of(nfa, 1));
    }
}
