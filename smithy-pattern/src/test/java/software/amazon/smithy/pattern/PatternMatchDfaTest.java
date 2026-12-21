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

/**
 * The oracle is {@link java.util.regex.Matcher#find()} on the same pattern with {@code \z} instead of {@code $},
 * which is the meaning {@link PatternDfa#ofPattern(PatternNode, int)} gives to {@code $}.
 */
public class PatternMatchDfaTest {

    private static PatternDfa dfa(String pattern) {
        return PatternDfa.ofPattern(PatternParser.parse(pattern).getRoot(), PatternTestUtils.MAX_STATES);
    }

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

    private static String escape(String value) {
        return value.replace("\n", "\\n");
    }

    /**
     * @return false if the automaton is too big, or the pattern is not supported.
     */
    private static boolean assertFindsLikeJava(String pattern, String oracle, List<String> inputs) {
        Pattern java = Pattern.compile(oracle);
        PatternDfa dfa;
        try {
            dfa = PatternDfa.ofPattern(PatternParser.parse(pattern).getRoot(), 5000);
        } catch (PatternAnalysisException e) {
            return false;
        }
        PatternDfa minimal = dfa.minimize();
        for (String input : inputs) {
            boolean expected = java.matcher(input).find();
            String where = pattern + " on '" + escape(input) + "'";
            assertThat(where, dfa.accepts(input), equalTo(expected));
            assertThat("minimal " + where, minimal.accepts(input), equalTo(expected));
        }
        return true;
    }

    private static void assertFindsLikeJava(String pattern, List<String> inputs) {
        assertThat(pattern,
                assertFindsLikeJava(pattern, pattern.replace("$", "\\z"), inputs),
                is(true));
    }

    @Test
    public void findsAnywhereWhenThePatternIsNotAnchored() {
        List<String> inputs = strings("ab1", 4);
        for (String pattern : new String[] {"a", "ab", "a|b", "a+", "", "[ab]{2}", "\\d", "a.b"}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void handlesAnchors() {
        List<String> inputs = strings("ab \n", 4);
        for (String pattern : new String[] {"^a",
                "a$",
                "^a$",
                "^$",
                "^",
                "$",
                "^^a$$",
                "a^b",
                "(^a|b$)",
                "(?:^|b)a",
                "\\Aa\\z",
                "\\Ga",
                "a\\Z",
                "^a\\Z",
                "\\ba",
                "a\\b",
                "\\Ba",
                "\\b",
                "\\B",
                "^\\b",
                "a\\b$",
                "(?:a|^)b",
                "(?:a|^)*b",
                "^*a",
                "a$*"}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void dollarIsTheEndOfTheInput() {
        // Java also matches before a final line terminator, and this does not.
        assertThat(Pattern.compile("^a$").matcher("a\n").find(), is(true));
        assertThat(dfa("^a$").accepts("a\n"), is(false));
        assertThat(dfa("^a$").accepts("a"), is(true));
        assertThat(dfa("a$").isEquivalentTo(dfa("a\\z"), PatternTestUtils.MAX_STATES), is(true));
        // \Z is the Java one.
        assertThat(dfa("^a\\Z").accepts("a\n"), is(true));
        assertThat(dfa("^a\\Z").accepts("a\r\n"), is(true));
        assertThat(dfa("^a\\Z").accepts("a\n\n"), is(false));
        assertThat(dfa("(?d)^a\\Z").accepts("a\r\n"), is(false));
    }

    @Test
    public void endBeforeTerminatorIsNotInsideOfACarriageReturnAndLineFeed() {
        // Java does not match \\Z between the \r and the \n of a final \r\n.
        for (String pattern : new String[] {"\\r\\Z", "(?!\\Z)", "a\\Z", "\\Z", "(?d)\\r\\Z", "(?<=\\r)\\Z"}) {
            assertFindsLikeJava(pattern, strings("a\r\n", 4));
        }
        assertThat(dfa("\\r\\Z").accepts("a\r\n"), is(false));
        assertThat(dfa("(?!\\Z)").accepts("\r\n"), is(true));
    }

    @Test
    public void foldsCaseLikeTheJdk() {
        // The Kelvin sign and the long s match k and s, the sharp s does not match the capital sharp s.
        List<String> inputs = new ArrayList<>();
        for (String input : new String[] {"k",
                "K",
                "\u212A",
                "s",
                "S",
                "\u017F",
                "\u00DF",
                "\u1E9E",
                "\u0131",
                "i",
                "I",
                "\u0130",
                "\u03C3",
                "\u03C2",
                "\u03A3",
                "\u01C4",
                "\u01C5",
                "\u01C6"}) {
            inputs.add(input);
        }
        for (String pattern : new String[] {"(?iu)\u212A",
                "(?iu)k",
                "(?iu)\u017F",
                "(?iu)s",
                "(?iu)\u00DF",
                "(?iu)\u1E9E",
                "(?iu)[\u212A]",
                "(?iu)[\u212A-\u212A]",
                "(?iu)[\u017F-\u017F]",
                "(?iu)[\u00DF-\u00DF]",
                "(?iu)[a-z]",
                "(?iu)[^k]",
                "(?iu)\u0131",
                "(?iu)\u0130",
                "(?iu)\u03C3",
                "(?iu)\u01C5",
                "(?i)\u212A",
                "(?i)[k-l]",
                "(?iu)(?=\u212A)."}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void foldsCaseOfRunsOfLiteralsLikeTheJdk() {
        // Java compiles two or more literals in a row to a slice, which folds case differently from a single literal:
        // (?iu)\u00df does not match \u1e9e and (?iu)\u00df\u00df matches \u00df\u1e9e.
        List<String> inputs = new ArrayList<>();
        String[] codePoints = {"\u00df", "\u1e9e", "a", "A", "x", "k", "\u212a"};
        for (String first : codePoints) {
            inputs.add(first);
            for (String second : codePoints) {
                inputs.add(first + second);
            }
        }
        for (String pattern : new String[] {"(?iu)\u00df",
                "(?iu)\u00df\u00df",
                "(?iu)a\u00df",
                "(?iu)\u00dfa*",
                "(?iu)\u00df\u00df*",
                "(?iu)\u00df(?:)\u00df",
                "(?iux)\u00df \u00df",
                "(?iu)\\Q\u00df\u00df\\E",
                "(?iu)\\x{df}\\x{df}",
                "(?iu)(?=\u00df\u00df)..",
                "(?iu)\u212a\u212a",
                "(?i)\u00df\u00df",
                "(?iu)[\u00df]\u00df"}) {
            assertFindsLikeJava(pattern, inputs);
        }
        assertThat(dfa("(?iu)\u00df\u00df").accepts("\u00df\u1e9e"), is(true));
        assertThat(dfa("(?iu)\u00df").accepts("\u1e9e"), is(false));
    }

    @Test
    public void wordBoundariesUseAsciiWordCharacters() {
        // Java 8 and 17 count other letters and digits as word characters for \\b, so they do not find \\bx in "éx".
        // Java 21 and later use the same characters as \\w, like this and like ECMA 262.
        assertThat(dfa("\\bx").accepts("éx"), is(true));
        int feature =
                Integer.parseInt(System.getProperty("java.specification.version").replace("1.", "").split("\\.")[0]);
        assertThat(Pattern.compile("\\bx").matcher("éx").find(), is(feature >= 21));
        assertThat(dfa("\\bx\\b").accepts("a x_"), is(false));
        assertThat(dfa("\\bx\\b").accepts("a x-"), is(true));
    }

    @Test
    public void wordBoundariesUseUnicodeWordCharactersWithTheFlag() {
        // With UNICODE_CHARACTER_CLASS, every JDK uses the word characters of \w with that flag.
        assertFindsLikeJava("(?U)\\b", strings("é-", 2));
        assertFindsLikeJava("(?U)a\\B", strings("aé-", 2));
        // Outside of the group, \b uses the ASCII word characters, which only Java 21 and later also use (see
        // wordBoundariesUseAsciiWordCharacters).
        int feature =
                Integer.parseInt(System.getProperty("java.specification.version").replace("1.", "").split("\\.")[0]);
        if (feature >= 21) {
            assertFindsLikeJava("(?U:\\b)é|a\\b", strings("aé-", 2));
        }
        assertThat(dfa("(?U:\\b)é|a\\b").accepts("aé"), is(true));
        assertThat(PatternRewriter.removeLookarounds("^(?U)(?!x)\\bé").getPattern(), equalTo("^\\xe9"));
    }

    @Test
    public void handlesLookaheads() {
        List<String> inputs = strings("ab-\n", 4);
        for (String pattern : new String[] {"(?=a)",
                "(?=a)a",
                "(?=a)b",
                "(?!a)",
                "(?!a).",
                "^(?!a)",
                "(?=a$)",
                "(?=.*b)",
                "^(?=.*b)a",
                "^(?!.*b)a+$",
                "(?=a(?=b))",
                "(?=a(?!b))..",
                "(?!a(?=b))",
                "(?!(?!a))",
                "(?=(?=(?=a)))",
                "^(?:(?=a)[ab])+$",
                "^(?:(?!a)[ab])*$",
                "(?=a)|b",
                "(?=a|b)(?=b|-)",
                "a(?=$)",
                "^(?=$)",
                "(?![\\s\\S])",
                "^(?![\\s\\S])",
                "a(?![\\s\\S])",
                "(?=\\b)a",
                "(?=a{2,})",
                "(?!.{3})^",
                "^(?=.{1,2}$)[ab]+$"}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void handlesLookbehinds() {
        List<String> inputs = strings("ab-\n", 4);
        for (String pattern : new String[] {"(?<=a)",
                "(?<=a)b",
                "(?<!a)b",
                "(?<=^a)b",
                "(?<=a|bb)-",
                "(?<!a|bb)-",
                "(?<=(?<=a)b)-",
                "(?<=(?<!a)b)-",
                "(?<!(?<=a)b)-",
                "^(?:[ab](?<!aa))*$",
                "(?<=\\b)a",
                "(?<=a{1,2})b",
                "(?<![ab])$",
                "(?<=^)a",
                "b(?<=ab)",
                "(?<=-)(?=-)"}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void handlesLookaroundsTogether() {
        List<String> inputs = strings("ab-", 5);
        for (String pattern : new String[] {"(?<=a)(?=b)",
                "(?<!a)(?!b).",
                "^(?=a)(?!ab)(?<!b)a",
                "(?:(?<=a)b|(?=b)b)-"}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void handlesFlagsAndClasses() {
        List<String> inputs = strings("aA\u212A -", 3);
        for (String pattern : new String[] {"(?i)(?=a)A",
                "(?iu)(?<=k)\u212A",
                "(?=\\p{Lu})",
                "(?!\\w)",
                "(?s)(?=.)",
                "(?=.)",
                "(?=\\h)",
                "(?=\\R)"}) {
            assertFindsLikeJava(pattern, inputs);
        }
    }

    private static final String[] ATOMS = {"a", "b", "-", ".", "[ab]", "[^a]", "\\w", "\\s", "(?:)"};

    private static final class Generated {
        private final StringBuilder ours = new StringBuilder();
        private final StringBuilder oracle = new StringBuilder();

        void append(String both) {
            ours.append(both);
            oracle.append(both);
        }
    }

    private static void generate(
            Random random,
            int depth,
            boolean bounded,
            boolean inAhead,
            boolean inBehind,
            Generated out
    ) {
        int count = 1 + random.nextInt(3);
        for (int i = 0; i < count; i++) {
            int choice = random.nextInt(depth > 0 ? 9 : 4);
            switch (choice) {
                case 0:
                case 1:
                    out.append(ATOMS[random.nextInt(ATOMS.length)]);
                    break;
                case 2:
                    int anchor = random.nextInt(4);
                    if (anchor == 0) {
                        out.append("^");
                    } else if (anchor == 1) {
                        out.ours.append("$");
                        out.oracle.append("\\z");
                    } else if (anchor == 2) {
                        out.append("\\b");
                    } else {
                        out.append("\\B");
                    }
                    break;
                case 3:
                    out.append(ATOMS[random.nextInt(ATOMS.length)]);
                    break;
                case 4:
                    out.append("(?:");
                    generate(random, depth - 1, bounded, inAhead, inBehind, out);
                    out.append("|");
                    generate(random, depth - 1, bounded, inAhead, inBehind, out);
                    out.append(")");
                    break;
                case 5:
                case 6:
                    if (inBehind) {
                        out.append("(?<=a)");
                        break;
                    }
                    out.append(random.nextBoolean() ? "(?=" : "(?!");
                    generate(random, depth - 1, bounded, true, false, out);
                    out.append(")");
                    break;
                default:
                    if (inAhead) {
                        out.append("(?=a)");
                        break;
                    }
                    // Java needs a lookbehind to have a bounded length.
                    out.append(random.nextBoolean() ? "(?<=" : "(?<!");
                    generate(random, depth - 1, true, false, true, out);
                    out.append(")");
                    break;
            }
            int quantifier = random.nextInt(8);
            if (quantifier == 0) {
                out.append(bounded ? "?" : "*");
            } else if (quantifier == 1) {
                out.append(bounded ? "{1,2}" : "+");
            } else if (quantifier == 2) {
                out.append("?");
            }
        }
    }

    @Test
    public void findsLikeJavaForRandomPatterns() {
        Random random = new Random(321);
        List<String> inputs = strings("ab-\n", 4);
        int checked = 0;
        for (int i = 0; i < 600; i++) {
            Generated generated = new Generated();
            generate(random, 3, false, false, false, generated);
            String ours = generated.ours.toString();
            String oracle = generated.oracle.toString();
            try {
                Pattern.compile(oracle);
            } catch (RuntimeException e) {
                continue;
            }
            // A quantifier on an anchor or lookaround is accepted by Java, and quantifiers on (?:) are fine too.
            if (assertFindsLikeJava(ours, oracle, inputs)) {
                checked++;
            }
        }
        assertThat("most of the patterns are checked, " + checked, checked > 450, is(true));
    }

    @Test
    public void removesTheLookaroundsOfThePatternsOfTheTask() {
        for (String pattern : PatternTestUtils.TASK_PATTERNS) {
            if (pattern.contains("\\1")) {
                assertThrows(PatternAnalysisException.class, () -> dfa(pattern), pattern);
                continue;
            }
            StringBuilder alphabet = new StringBuilder("aA0-/._@ \n\t");
            for (char c : pattern.toCharArray()) {
                if (c >= 0x20 && c < 0x7f && alphabet.indexOf(String.valueOf(c)) < 0 && alphabet.length() < 14) {
                    alphabet.append(c);
                }
            }
            List<String> inputs = strings(alphabet.toString(), 3);
            Random random = new Random(pattern.hashCode());
            for (int i = 0; i < 3000; i++) {
                StringBuilder input = new StringBuilder();
                int length = random.nextInt(70);
                for (int j = 0; j < length; j++) {
                    input.append(alphabet.charAt(random.nextInt(alphabet.length())));
                }
                inputs.add(input.toString());
            }
            assertFindsLikeJava(pattern, inputs);
        }
    }

    @Test
    public void theRewriteOfThePatternOfTheTaskIsTheSame() {
        // The rewrite that was agreed for the generator of Rust.
        assertThat(dfa("^(?!-)[a-zA-Z0-9-]{2,32}$").isEquivalentTo(dfa("^[a-zA-Z0-9][a-zA-Z0-9-]{1,31}$"),
                PatternTestUtils.MAX_STATES), is(true));
        assertThat(dfa("^[0-9]+(?![\\s\\S])").isEquivalentTo(dfa("^[0-9]+$"), PatternTestUtils.MAX_STATES), is(true));
        assertThat(dfa("^(?!-)[a-zA-Z0-9-]{2,32}$").isEquivalentTo(dfa("^[a-zA-Z0-9-]{2,32}$"),
                PatternTestUtils.MAX_STATES), is(false));
    }

    @Test
    public void reportsWhatIsNotSupported() {
        for (String pattern : new String[] {"(a)\\1",
                "(?>a)",
                "a*+",
                "(?m)^a",
                "(?m)a$",
                "(?=(?<=a)b)",
                "(?<=(?=a)b)",
                "(?c)a",
                // Java ends the loop after the empty iteration, so it does not find this in "\tb1".
                "(\\s|\\B){2}[^a]\\d",
                "((^)([b])*){2}(-)"}) {
            assertThrows(PatternAnalysisException.class, () -> dfa(pattern), pattern);
        }
        // An empty iteration can be the only one, or one that the loop does without.
        assertFindsLikeJava("(\\s|\\B)+[^a]\\d", strings("\tb1", 4));
        assertFindsLikeJava("(\\s|\\B|){2}[^a]\\d", strings("\tb1", 4));
        // A body that only matches the empty string matches it at the same position every time.
        assertFindsLikeJava("(?:\\B|(?<=a)){2}b", strings("ab-", 3));
    }

    @Test
    public void limitsTheNumberOfStates() {
        assertThrows(PatternAnalysisException.class,
                () -> PatternDfa.ofPattern(PatternParser.parse("[ab]*a[ab]{12}").getRoot(), 1000));
    }
}
