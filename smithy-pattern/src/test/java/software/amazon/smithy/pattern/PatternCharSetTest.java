/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.is;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.BitSet;
import java.util.Random;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;

public class PatternCharSetTest {

    private static final int DOMAIN = 64;

    private static PatternCharSet random(Random random, BitSet model) {
        PatternCharSet.Builder builder = PatternCharSet.builder();
        int ranges = random.nextInt(6);
        for (int i = 0; i < ranges; i++) {
            int low = random.nextInt(DOMAIN);
            int high = Math.min(DOMAIN - 1, low + random.nextInt(12));
            builder.add(low, high);
            model.set(low, high + 1);
        }
        return builder.build();
    }

    private static void assertSame(PatternCharSet set, BitSet model) {
        for (int cp = 0; cp < DOMAIN; cp++) {
            assertThat("code point " + cp + " of " + set, set.contains(cp), equalTo(model.get(cp)));
        }
    }

    @Test
    public void setOperationsAgreeWithABitSet() {
        Random random = new Random(11);
        for (int i = 0; i < 5000; i++) {
            BitSet modelA = new BitSet();
            BitSet modelB = new BitSet();
            PatternCharSet a = random(random, modelA);
            PatternCharSet b = random(random, modelB);

            BitSet union = (BitSet) modelA.clone();
            union.or(modelB);
            assertSame(a.union(b), union);

            BitSet intersection = (BitSet) modelA.clone();
            intersection.and(modelB);
            assertSame(a.intersection(b), intersection);

            BitSet difference = (BitSet) modelA.clone();
            difference.andNot(modelB);
            assertSame(a.subtract(b), difference);

            // The complement has everything outside of the domain too.
            PatternCharSet complement = a.complement();
            for (int cp = 0; cp < DOMAIN; cp++) {
                assertThat(complement.contains(cp), equalTo(!modelA.get(cp)));
            }
            assertThat(complement.contains(PatternCharSet.MAX), is(true));
            assertThat(complement.complement(), equalTo(a));
            assertThat(a.union(complement).isFull(), is(true));
            assertThat(a.intersection(complement).isEmpty(), is(true));
        }
    }

    @Test
    public void rangesAreNormalized() {
        PatternCharSet set = PatternCharSet.builder().add(10, 12).add(1, 3).add(4, 5).add(11, 20).add(30).build();

        assertThat(set.getRangeCount(), equalTo(3));
        assertThat(set.getRangeLow(0), equalTo(1));
        assertThat(set.getRangeHigh(0), equalTo(5));
        assertThat(set.getRangeLow(1), equalTo(10));
        assertThat(set.getRangeHigh(1), equalTo(20));
        assertThat(set.getRangeLow(2), equalTo(30));
        assertThat(set.getRangeHigh(2), equalTo(30));
        assertThat(set.getFirst(), equalTo(1));
        assertThat(set.toString(), equalTo("[1-5, a-14, 1e]"));
    }

    @Test
    public void handlesTheLimits() {
        assertThat(PatternCharSet.EMPTY.complement(), equalTo(PatternCharSet.FULL));
        assertThat(PatternCharSet.FULL.complement(), equalTo(PatternCharSet.EMPTY));
        assertThat(PatternCharSet.of(0).complement(), equalTo(PatternCharSet.of(1, PatternCharSet.MAX)));
        assertThat(PatternCharSet.of(PatternCharSet.MAX).complement(),
                equalTo(PatternCharSet.of(0, PatternCharSet.MAX - 1)));
        assertThat(PatternCharSet.of(0xD800, 0xDFFF).contains(0xDC00), is(true));
        assertThat(PatternCharSet.EMPTY.contains(0), is(false));
        assertThat(PatternCharSet.EMPTY.isEmpty(), is(true));
    }

    @Test
    public void validatesArguments() {
        assertThrows(IllegalArgumentException.class, () -> PatternCharSet.of(-1));
        assertThrows(IllegalArgumentException.class, () -> PatternCharSet.of(0x110000));
        assertThrows(IllegalArgumentException.class, () -> PatternCharSet.of(5, 4));
        assertThrows(IllegalStateException.class, PatternCharSet.EMPTY::getFirst);
    }

    @Test
    public void probesTheJdkForClasses() {
        PatternCharSet digits = PatternCharSets.probe("\\d", 0);
        PatternCharSet unicodeDigits = PatternCharSets.probe("\\d", Pattern.UNICODE_CHARACTER_CLASS);

        assertThat(digits, equalTo(PatternCharSet.of('0', '9')));
        assertThat(unicodeDigits.contains(0x0663), is(true)); // Arabic-indic digit three
        for (int cp = 0; cp <= PatternCharSet.MAX; cp += 7) {
            assertThat(unicodeDigits.contains(cp), equalTo(Character.getType(cp) == Character.DECIMAL_DIGIT_NUMBER));
        }
        assertThat(PatternCharSets.probe("\\p{Lu}", 0).contains('A'), is(true));
        assertThat(PatternCharSets.probe("\\p{Lu}", 0).contains('a'), is(false));
        assertThat(PatternCharSets.probe("\\P{Lu}", 0).contains('a'), is(true));
        assertThat(PatternCharSets.probe(".", 0).contains('\n'), is(false));
        assertThat(PatternCharSets.probe(".", Pattern.DOTALL).contains('\n'), is(true));
        assertThat(PatternCharSets.probe(".", 0).contains(0x1F600), is(true));
    }

    @Test
    public void foldsCase() {
        PatternCharSet k = PatternCharSet.of('k');

        assertThat(PatternCharSets.foldCase(k, false, false),
                equalTo(PatternCharSet.builder().add('k').add('K').build()));
        // The Kelvin sign matches k when case is ignored and the unicode case flag is on.
        assertThat(PatternCharSets.foldCase(k, true, false).contains(0x212A), is(true));
        assertThat(PatternCharSets.foldCase(k, false, false).contains(0x212A), is(false));
        assertThat(PatternCharSets.foldCase(PatternCharSet.of('1'), true, false), equalTo(PatternCharSet.of('1')));
    }

    private static void assertClassLikeJava(String regex) {
        PatternCharSet set = PatternCharSets.charSet(PatternParser.parse(regex).getRoot());
        Matcher matcher = Pattern.compile(regex).matcher("");
        String written = PatternWriter.write(PatternParser.parse(regex).getRoot());
        Matcher writtenMatcher = Pattern.compile(written).matcher("");
        for (int cp = 0; cp < 0x300; cp++) {
            String input = new String(Character.toChars(cp));
            assertThat(regex + " on " + cp, set.contains(cp), equalTo(matcher.reset(input).matches()));
            assertThat(written + " on " + cp, writtenMatcher.reset(input).matches(), equalTo(matcher.matches()));
        }
    }

    @Test
    public void emptyIntersectionOperandsAreReadLikeTheJdk() {
        // An empty left operand is ignored, and an empty right one intersects with the last item before it.
        for (String regex : new String[] {"[a&&]",
                "[ab&&]",
                "[a-c\\d&&]",
                "[a\\d&&]",
                "[&&a]",
                "[a&&b&&]",
                "[x\\d&&[0-5]&&]",
                "[a&&&&b]"}) {
            assertClassLikeJava(regex);
        }
        // Java 8 intersects with every single char of the class there, and later versions fail.
        assertThrows(PatternAnalysisException.class,
                () -> PatternCharSets.charSet(PatternParser.parse("[\\da&&]").getRoot()));
    }

    @Test
    public void singleAmpersandAfterANestedRightOperandKeepsTheSingleChars() {
        // The JDK adds its bit set of single chars to the union again with the "&", so a stays in [a&&[b]&].
        for (String regex : new String[] {"[a&&[b]&]",
                "[ab&&[^a]&c]",
                "[\\da&&[0-5]&]",
                "[a-c&&[b]&]",
                "(?i)[ks&&[a]&]",
                "(?iu)[ks&&[a]&]",
                "[a&&&b]",
                "[a\\x{100}&&[b]&]",
                "[a-c&&[b]&d&&[e]&]"}) {
            assertClassLikeJava(regex);
        }
    }

    @Test
    public void inCommentsModeTheBitSetComesBackWithTheNextSingleChar() {
        // The JDK drops a bare "&" that whitespace follows, and adds its bit set again with the next single char.
        for (String regex : new String[] {"(?x)[c\\P{L}&&& \\P{L}]", "(?x)[c&&[b]& d]", "(?x)[c&&[b]& &&[x]&]"}) {
            assertClassLikeJava(regex);
        }
    }

    @Test
    public void restOfAClassAfterANestedRightOperandIsAClassOfItsOwn() {
        // The JDK reads [x&&ab&&[c]&] as [x&&[ab&&[c]&]], so the "&" only adds a and b, inside the right operand.
        assertClassLikeJava("[x&&ab&&[c]&]");
        // Java 17 and later read it as [a-z&&[b][c&&d]], and Java 8 and 11 drop [b].
        assertThat(PatternCharSets.charSet(PatternParser.parse("[a-z&&[b]c&&d]").getRoot()),
                equalTo(PatternCharSet.of('b')));
        assertThat(PatternWriter.write(PatternParser.parse("[a-z&&[b]c&&d]").getRoot()),
                equalTo("[a-z&&[b][c&&d]]"));
    }

    @Test
    public void unicodeCaseCanBeTurnedOffAfterUnicodeCharacterClass() {
        PatternCharSet k = PatternCharSets.charSet(PatternParser.parse("(?iU)(?-u)k").getRoot());
        PatternCharSet word = PatternCharSets.charSet(PatternParser.parse("(?iU)(?-u)\\p{Lu}").getRoot());

        assertThat(k, equalTo(PatternCharSet.builder().add('k').add('K').build()));
        assertThat(word, equalTo(PatternCharSets.probe("(?iU)(?-u)\\p{Lu}", 0)));
    }
}
