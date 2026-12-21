/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Random;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;

public class PatternRewriterTest {

    /** Rewrites from the automaton, also patterns without lookarounds, to test how patterns are written. */
    private static String rewrite(String pattern) {
        PatternRewrite result = PatternRewriter.rewrite(pattern,
                PatternRewriter.DEFAULT_MAX_STATES,
                PatternRewriter.DEFAULT_MAX_LENGTH);
        assertThat(pattern + " " + result, result.isSuccess(), is(true));
        return result.getPattern();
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

    /**
     * Checks with Java that the new pattern is satisfied by the same strings, reading $ as \z in both.
     */
    private static void assertSameStrings(String original, String rewritten, List<String> inputs) {
        Pattern before = Pattern.compile(original.replace("$", "\\z"));
        Pattern after = Pattern.compile(rewritten.replace("$", "\\z"));
        for (String input : inputs) {
            assertThat(original + " -> " + rewritten + " on '" + input.replace("\n", "\\n") + "'",
                    after.matcher(input).find(),
                    equalTo(before.matcher(input).find()));
        }
    }

    private static void assertHasNoLookarounds(String pattern) {
        assertHasNoLookarounds(pattern, false);
    }

    /**
     * @param properties True if the new pattern can use the Unicode properties that the original used.
     */
    private static void assertHasNoLookarounds(String pattern, boolean properties) {
        PatternFeatures features = PatternParser.parse(pattern).getFeatures();
        for (PatternFeature feature : new PatternFeature[] {PatternFeature.LOOKAHEAD,
                PatternFeature.NEGATIVE_LOOKAHEAD,
                PatternFeature.LOOKBEHIND,
                PatternFeature.NEGATIVE_LOOKBEHIND,
                PatternFeature.BACKREFERENCE,
                PatternFeature.ATOMIC_GROUP,
                PatternFeature.POSSESSIVE_QUANTIFIER,
                PatternFeature.INLINE_FLAGS,
                PatternFeature.PROPERTY_CLASS}) {
            if (properties && feature == PatternFeature.PROPERTY_CLASS) {
                continue;
            }
            assertThat(pattern + " has " + feature, features.has(feature), is(false));
        }
    }

    @Test
    public void rewritesThePatternsOfTheTaskWithoutLookarounds() {
        assertThat(rewrite("^[0-9]+(?![\\s\\S])"), equalTo("^[0-9]+$"));
        // The rewrite that was agreed with the generator of Rust.
        assertThat(rewrite("^(?!-)[a-zA-Z0-9-]{2,32}$"), equalTo("^[0-9A-Za-z][\\-0-9A-Za-z]{1,31}$"));

        for (String pattern : PatternTestUtils.TASK_PATTERNS) {
            PatternRewrite result = PatternRewriter.removeLookarounds(pattern);
            if (pattern.contains("\\1")) {
                assertThat(result.getFailure(), equalTo(PatternRewrite.Failure.UNSUPPORTED));
                continue;
            }
            if (pattern.contains("(?=.{1,64}$)")) {
                // The length lookahead over a structured name is the one that is too big, about 54000 characters.
                assertThat(result.getFailure(), equalTo(PatternRewrite.Failure.TOO_LARGE));
                continue;
            }
            assertThat(pattern + " " + result, result.isSuccess(), is(true));
            assertHasNoLookarounds(result.getPattern(), pattern.contains("\\p{"));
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
                int length = random.nextInt(40);
                for (int j = 0; j < length; j++) {
                    input.append(alphabet.charAt(random.nextInt(alphabet.length())));
                }
                inputs.add(input.toString());
            }
            assertSameStrings(pattern, result.getPattern(), inputs);
        }
    }

    @Test
    public void usesOnlyTheAnchorsThatAreNeeded() {
        assertThat(rewrite("abc"), equalTo("abc"));
        assertThat(rewrite("(?<=a)b"), equalTo("ab"));
        assertThat(rewrite("(?=a)"), equalTo("a"));
        assertThat(rewrite("^ab"), equalTo("^ab"));
        assertThat(rewrite("ab$"), equalTo("ab$"));
        assertThat(rewrite("^(?!ab)[ab]{2}$"), equalTo("^(?:aa|b[ab])$"));
        // Every string, and no string.
        assertThat(rewrite("^"), equalTo(""));
        assertThat(rewrite("(?!)"), equalTo("[^\\s\\S]"));
    }

    @Test
    public void simplifiesTheExpressions() {
        assertThat(rewrite("^[a-z]+(?:-[a-z]+)*$"), equalTo("^[a-z](?:-?[a-z])*$"));
        assertThat(rewrite("^(?:a|b|c)$"), equalTo("^[a-c]$"));
        assertThat(rewrite("^a{2,5}$"), equalTo("^a{2,5}$"));
        assertThat(rewrite("^(?:ab|ac)$"), equalTo("^a[bc]$"));
        assertThat(rewrite("^(?:ba|ca)$"), equalTo("^[bc]a$"));
        assertThat(rewrite("^a*$"), equalTo("^a*$"));
        assertThat(rewrite("^[^/]+$"), equalTo("^[^/]+$"));
        assertThat(rewrite("^[\\s\\S]$"), equalTo("^[\\s\\S]$"));
    }

    private static final String[] ATOMS = {"a", "b", "-", ".", "[ab]", "[^a]", "\\w", "(?:)"};

    private static void generate(
            Random random,
            int depth,
            boolean bounded,
            boolean inAhead,
            boolean inBehind,
            StringBuilder out
    ) {
        int count = 1 + random.nextInt(3);
        for (int i = 0; i < count; i++) {
            int choice = random.nextInt(depth > 0 ? 8 : 3);
            if (choice <= 1) {
                out.append(ATOMS[random.nextInt(ATOMS.length)]);
            } else if (choice == 2) {
                out.append(random.nextBoolean() ? "^" : "$");
            } else if (choice == 3) {
                out.append("(?:");
                generate(random, depth - 1, bounded, inAhead, inBehind, out);
                out.append('|');
                generate(random, depth - 1, bounded, inAhead, inBehind, out);
                out.append(')');
            } else if (choice <= 5 && !inBehind) {
                out.append(random.nextBoolean() ? "(?=" : "(?!");
                generate(random, depth - 1, bounded, true, false, out);
                out.append(')');
            } else if (!inAhead) {
                out.append(random.nextBoolean() ? "(?<=" : "(?<!");
                generate(random, depth - 1, true, false, true, out);
                out.append(')');
            } else {
                out.append('a');
            }
            int quantifier = random.nextInt(8);
            if (quantifier == 0) {
                out.append(bounded ? "?" : "*");
            } else if (quantifier == 1) {
                out.append(bounded ? "{1,2}" : "+");
            } else if (quantifier == 2) {
                out.append('?');
            }
        }
    }

    @Test
    public void rewritesRandomPatterns() {
        Random random = new Random(77);
        List<String> inputs = strings("ab-\n", 5);
        int rewritten = 0;
        for (int i = 0; i < 400; i++) {
            StringBuilder builder = new StringBuilder();
            generate(random, 3, false, false, false, builder);
            String pattern = builder.toString();
            try {
                Pattern.compile(pattern.replace("$", "\\z"));
            } catch (RuntimeException e) {
                continue;
            }
            PatternRewrite result = PatternRewriter.removeLookarounds(pattern, 5000, 4096);
            if (!result.isSuccess()) {
                continue;
            }
            rewritten++;
            assertHasNoLookarounds(result.getPattern());
            assertSameStrings(pattern, result.getPattern(), inputs);
        }
        assertThat("most patterns are rewritten, " + rewritten, rewritten > 300, is(true));
    }

    @Test
    public void reportsFailures() {
        assertThat(PatternRewriter.removeLookarounds("(").getFailure(),
                equalTo(PatternRewrite.Failure.INVALID_PATTERN));
        assertThat(PatternRewriter.removeLookarounds("(?=a)(a)\\1").getFailure(),
                equalTo(PatternRewrite.Failure.UNSUPPORTED));
        assertThat(PatternRewriter.removeLookarounds("^(?=(?<=a)b)").getFailure(),
                equalTo(PatternRewrite.Failure.UNSUPPORTED));
        assertThat(PatternRewriter.removeLookarounds("^(?!a)[a-z]{1,20}$", 10000, 5).getFailure(),
                equalTo(PatternRewrite.Failure.TOO_LARGE));
        assertThat(PatternRewriter.removeLookarounds("(?=[ab])[ab]*a[ab]{12}", 1000, 100000).getFailure(),
                equalTo(PatternRewrite.Failure.TOO_LARGE));

        PatternRewrite failure = PatternRewriter.removeLookarounds("(?=a)(a)\\1");
        assertThat(failure.isSuccess(), is(false));
        assertThat(failure.getPattern() == null, is(true));
        assertThat(failure.getNode() == null, is(true));
        assertThat(failure.getMessage().contains("\\1"), is(true));
    }

    @Test
    public void returnsPatternsWithoutLookaroundsAsTheyAre() {
        for (String pattern : new String[] {"^\\p{L}+$", "(a)\\1", "^[a-z]+(?:-[a-z]+)*$", "a*+", "(?i)a"}) {
            PatternRewrite result = PatternRewriter.removeLookarounds(pattern);
            assertThat(pattern, result.isSuccess(), is(true));
            assertThat(result.getPattern(), equalTo(pattern));
        }
    }

    @Test
    public void smallLimitsAreFailuresAndNotExceptions() {
        for (String pattern : new String[] {"(?=a)\\B", "(?<=a)b\\B", "^(?!-)[a-z-]{2,8}$", "(?=.*[0-9])[a-z0-9]{3}"}) {
            for (int maxStates = 1; maxStates < 80; maxStates++) {
                for (int maxLength : new int[] {1, 10, 100, 4096}) {
                    PatternRewrite result = PatternRewriter.removeLookarounds(pattern, maxStates, maxLength);
                    assertThat(pattern + " " + maxStates + " " + result,
                            result.isSuccess() || result.getFailure() == PatternRewrite.Failure.TOO_LARGE,
                            is(true));
                }
            }
        }
    }

    @Test
    public void keepsCodePointsThatAreNotAscii() {
        String rewritten = rewrite("^(?!é)[éa]+$");
        assertThat(rewritten, equalTo("^a[a\\xe9]*$"));
        assertSameStrings("^(?!é)[éa]+$", rewritten, strings("aé", 4));
    }

    private static final String ARN = "^arn:aws[-a-z]*:aps:[-a-z0-9]+:[0-9]{12}:anomalydetector/ws-.+/ad-.+$";

    @Test
    public void removesPolynomialAmbiguity() {
        PatternRewrite result = PatternRewriter.removeAmbiguity(ARN);

        assertThat(result.toString(), result.isSuccess(), is(true));
        assertThat(result.getPattern().equals(ARN), is(false));
        Pattern.compile(result.getPattern());
        assertThat(PatternAmbiguity.analyze(PatternParser.parse(result.getPattern()).getRoot()).getKind(),
                equalTo(PatternAmbiguity.Kind.NONE));
        assertSameStrings(ARN,
                result.getPattern(),
                Arrays.asList("arn:aws:aps:us-east-1:123456789012:anomalydetector/ws-a/ad-b",
                        "arn:aws:aps:us-east-1:123456789012:anomalydetector/ws-a/b/ad-c/ad-d",
                        "arn:aws:aps:us-east-1:123456789012:anomalydetector/ws-a/ad-",
                        "arn:aws:aps:us-east-1:123456789012:anomalydetector/ws-/ad-b",
                        "arn:aws:aps:us-east-1:123456789012:anomalydetector/ws-a/ad-b\nc",
                        "arn:aws:aps:us-east-1:12345678901:anomalydetector/ws-a/ad-b",
                        "xarn:aws:aps:us-east-1:123456789012:anomalydetector/ws-a/ad-b"));
    }

    @Test
    public void keepsTheStartAnchorWhenTheReversedAutomatonIsTooBig() {
        // The reversed automaton has about 2^17 states, which is only needed to decide if ^ can be left out.
        assertThat(PatternRewriter.removeAmbiguity("^\\d+\\d+[ab]{17}a").getPattern(),
                equalTo("^[0-9]{2,}[ab]{17}a"));
    }

    @Test
    public void leavesPatternsThatAreNotAmbiguous() {
        for (String pattern : new String[] {"^[a-z]+$", "^a+b+$", "^(?!-)[a-z-]+$"}) {
            PatternRewrite result = PatternRewriter.removeAmbiguity(pattern);
            assertThat(result.toString(), result.getPattern(), equalTo(pattern));
        }
    }

    @Test
    public void removesAmbiguityFromPatternsWithEmptyClasses() {
        // An empty class matches nothing, and it is what the rewrite gives for a pattern that matches nothing.
        assertThat(PatternRewriter.removeAmbiguity("[^\\s\\S]").getPattern(), equalTo("[^\\s\\S]"));
        assertThat(PatternRewriter.removeAmbiguity("^(?:[a&&b]|x)$").getPattern(), equalTo("^(?:[a&&b]|x)$"));
        assertThat(PatternRewriter.removeAmbiguity("(?=a)A+(-|.a)+").getPattern(), equalTo("[^\\s\\S]"));
        assertThat(PatternRewriter.removeAmbiguity("^a+.*a+$|[^\\s\\S]").isSuccess(), is(true));
    }

    @Test
    public void rewritesExponentialAmbiguityAndManyPaths() {
        assertThat(PatternRewriter.removeAmbiguity("^(a+)+$").getPattern(), equalTo("^a+$"));
        assertThat(PatternRewriter.removeAmbiguity("^(a|a)*$").getPattern(), equalTo("^a*$"));
        assertThat(PatternRewriter.removeAmbiguity("^(a?){30}a{30}$").getPattern(), equalTo("^a{30,60}$"));
        assertThat(PatternRewriter.removeAmbiguity("^(a+)+\\1$").getFailure(),
                equalTo(PatternRewrite.Failure.UNSUPPORTED));
    }

    @Test
    public void doesNotReplaceWithABigPattern() {
        PatternRewrite result = PatternRewriter.removeAmbiguity(ARN, 10_000, 1024, 2);

        assertThat(result.isSuccess(), is(false));
        assertThat(result.getFailure(), equalTo(PatternRewrite.Failure.TOO_LARGE));
    }

    @Test
    public void reportsInvalidPatternsWhenRemovingAmbiguity() {
        assertThat(PatternRewriter.removeAmbiguity("(").getFailure(), equalTo(PatternRewrite.Failure.INVALID_PATTERN));
    }

    @Test
    public void keepsCountedQuantifiersWhenLookaroundsAreDecidedEarly() {
        // State elimination writes a copy of the classes for each count of these, the derivatives keep the counts.
        String rewritten = PatternRewriter.removeLookarounds("^(?![-])[a-zA-Z0-9-]{1,62}[a-zA-Z0-9]$").getPattern();
        assertThat(rewritten, equalTo("^[0-9A-Za-z][\\-0-9A-Za-z]{0,61}[0-9A-Za-z]$"));
        assertSameStrings("^(?![-])[a-zA-Z0-9-]{1,62}[a-zA-Z0-9]$", rewritten, strings("a-", 6));

        String prefix = PatternRewriter.removeLookarounds("^(?!aws:)[a-z:]*$").getPattern();
        assertSameStrings("^(?!aws:)[a-z:]*$", prefix, strings("aws:", 6));
        assertThat(prefix.length() < 100, is(true));

        String both = PatternRewriter.removeLookarounds("^(?! )[a-z ]*(?<! )$").getPattern();
        assertSameStrings("^(?! )[a-z ]*(?<! )$", both, strings("a ", 7));
    }

    @Test
    public void usesTheAutomatonForLookaroundsThatAreNotDecidedEarly() {
        // The lookahead looks at the whole string, so it is not decided after a few code points.
        PatternRewrite result = PatternRewriter.removeLookarounds("^(?!.*--)[a-z-]{1,8}$");
        assertThat(result.isSuccess(), is(true));
        assertSameStrings("^(?!.*--)[a-z-]{1,8}$", result.getPattern(), strings("a-", 9));
    }

    @Test
    public void removesAmbiguityFromPatternsWithLookarounds() {
        // The derivatives keep the ambiguity of the original, so they are not used for this.
        PatternRewrite result = PatternRewriter.removeAmbiguity("^(?!-)a+.*a+$");
        assertThat(result.toString(), result.isSuccess(), is(true));
        assertThat(PatternAmbiguity.analyze(PatternParser.parse(result.getPattern()).getRoot()).getKind(),
                equalTo(PatternAmbiguity.Kind.NONE));
        assertSameStrings("^(?!-)a+.*a+$", result.getPattern(), strings("a-b", 6));
    }

    @Test
    public void writesTheUnicodePropertiesThatTheOriginalUses() {
        String original = "^(?!aws:)[\\p{L}\\p{N}_.:-]*$";
        String rewritten = PatternRewriter.removeLookarounds(original).getPattern();
        // Letters without a are [^a\P{L}], which has no set operations, so RE2 and Rust can read it.
        assertThat(rewritten, containsString("[^a\\P{L}]"));
        assertThat(rewritten, not(containsString("&&")));
        assertThat(rewritten.length() < 200, is(true));
        assertSameStrings(original, rewritten, strings("aws:\u00e9\u0660_x", 5));

        // Properties that are inside of others do not make the alternatives match the same code points.
        String nested = PatternRewriter.removeLookarounds("^(?!x)[\\p{Lu}\\p{L}0-9]{2,5}$").getPattern();
        assertThat(PatternAmbiguity.analyze(PatternParser.parse(nested).getRoot()).getKind(),
                equalTo(PatternAmbiguity.Kind.NONE));
        assertSameStrings("^(?!x)[\\p{Lu}\\p{L}0-9]{2,5}$", nested, strings("xA\u00e91", 6));

        // A pattern without properties does not get them.
        assertThat(PatternRewriter.removeLookarounds("^(?!a)[^b]+$").getPattern(), not(containsString("\\p")));
    }

    @Test
    public void movesLookaheadsThatLimitTheLength() {
        PatternRewrite result = PatternRewriter.removeLookaroundsMovingLength("^(?=.{1,32}$)[a-z](-*[a-z])*$");
        assertThat(result.getPattern(), equalTo("^[a-z](?:-*[a-z])*$"));
        assertThat(result.getMinLength().get(), equalTo(1L));
        assertThat(result.getMaxLength().get(), equalTo(32L));

        // A lookahead with ^ inside anchors the pattern, and the other lookaheads are still removed.
        PatternRewrite anchored = PatternRewriter.removeLookaroundsMovingLength("(?=^.{3,63}$)(?!a)[a-z]+$");
        assertThat(anchored.getPattern(), equalTo("^[b-z][a-z]*$"));
        assertThat(anchored.getMinLength().get(), equalTo(3L));

        // The rest can match line terminators, which the dot does not, so its classes leave them out.
        PatternRewrite narrowed = PatternRewriter.removeLookaroundsMovingLength("^(?=.{1,64}$)[^/]+/.+$");
        assertThat(narrowed.getPattern(), not(containsString("[^/]")));
        assertSameStrings("^[^/]+/.+$".replace("[^/]", "[^/\\n\\r\\u0085\\u2028\\u2029]"),
                narrowed.getPattern(),
                strings("a/\n", 5));

        // Without the option, the limit stays in the pattern.
        PatternRewrite kept = PatternRewriter.removeLookarounds("^(?=.{1,8}$)[a-z]+$");
        assertThat(kept.hasLengthLimit(), is(false));
        assertThat(kept.getPattern(), equalTo("^[a-z]{1,8}$"));
    }

    @Test
    public void rewritesTheRestOfAPatternWhoseLengthIsMoved() {
        // The rest has no lookarounds left, but it is written with explicit classes and no flags like any other
        // rewrite, so other engines read it like Java, and they can compile it without \Z.
        PatternRewrite dot = PatternRewriter.removeLookaroundsMovingLength("^(?=.{1,10}$)a.b$");
        assertThat(dot.getPattern(), equalTo("^a[^\\x0a\\x0d\\x85\\x{2028}\\x{2029}]b$"));
        assertThat(dot.getMaxLength().get(), equalTo(10L));
        assertThat(PatternRewriter.removeLookaroundsMovingLength("^(?=.{1,64}$)\\w+$").getPattern(),
                equalTo("^[0-9A-Z_a-z]+$"));
        assertThat(PatternRewriter.removeLookaroundsMovingLength("^(?=.{1,8}$)(?i)ab+$").getPattern(),
                equalTo("^[Aa][Bb]+$"));
        PatternRewrite end = PatternRewriter.removeLookaroundsMovingLength("^(?=[\\s\\S]{1,}$)a*\\Z");
        assertHasNoLookarounds(end.getPattern());
        assertThat(PatternParser.parse(end.getPattern())
                .getFeatures()
                .has(PatternFeature.INPUT_END_BEFORE_TERMINATOR_ANCHOR), is(false));
    }

    @Test
    public void doesNotMoveLengthLookaheadsThatCannotBeMoved() {
        // Without $ the rest does not look at the end of the string, so the code points there are not checked.
        PatternRewrite unanchored = PatternRewriter.removeLookaroundsMovingLength("^(?=.{1,8}$)[^/]");
        assertThat(unanchored.hasLengthLimit(), is(false));
        assertSameStrings("^(?=.{1,8}$)[^/]", unanchored.getPattern(), strings("a/\n", 9));
    }

    @Test
    public void doesNotMergeCountsPastWhatRe2Accepts() {
        // RE2 and Go reject counts above 1000.
        assertThat(PatternRewriter.removeLookarounds("^(?!-)[a-z]{600}[a-z]{0,600}$").getPattern(),
                equalTo("^[a-z]{600}[a-z]{0,600}$"));
    }

    @Test
    public void doesNotWriteSurrogates() {
        // Rust does not accept surrogate code points, even as the ends of a range, so the class that excludes them
        // is not written negated.
        assertThat(PatternRewriter.removeLookarounds("^(?!-)[\\u0000-\\uD7FF\\uE000-\\x{10FFFF}]+$").getPattern(),
                equalTo("^[\\x00-,.-\\x{d7ff}\\x{e000}-\\x{10ffff}][\\x00-\\x{d7ff}\\x{e000}-\\x{10ffff}]*$"));
        PatternRewrite properties = PatternRewriter.removeLookarounds("^(?!a)[^\\p{L}\\uD800-\\uDFFF]+$");
        if (properties.isSuccess()) {
            assertThat(properties.getPattern(),
                    Pattern.compile("\\\\x\\{d[89a-f]").matcher(properties.getPattern()).find(),
                    is(false));
        }
    }

    @Test
    public void doesNotUseCategoriesThatAnEngineDoesNotKnow() {
        // RE2 does not know Cn, so a rewrite does not write it even if the original has it.
        String rewritten = PatternRewriter.removeLookarounds("^(?!a)[a-z\\p{Cn}]+$").getPattern();
        assertThat(rewritten, not(containsString("Cn")));
    }

    @Test
    public void aLookaheadWithoutLimitsIsNotALength() {
        PatternRewrite result = PatternRewriter.removeLookaroundsMovingLength("^(?=.*$)[a-z]+$");
        assertThat(result.getPattern(), equalTo("^[a-z]+$"));
        assertThat(result.hasLengthLimit(), is(false));
    }
}
