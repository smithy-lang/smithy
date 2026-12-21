/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.instanceOf;
import static org.hamcrest.Matchers.is;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.regex.Pattern;
import java.util.regex.PatternSyntaxException;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.pattern.PatternNode.Anchor;
import software.amazon.smithy.pattern.PatternNode.Group;
import software.amazon.smithy.pattern.PatternNode.Repeat;

public class PatternParserTest {

    private static PatternNode root(String pattern) {
        return PatternParser.parse(pattern).getRoot();
    }

    @Test
    public void parsesLiteralSequence() {
        PatternNode node = root("ab");

        assertThat(node, instanceOf(PatternNode.Sequence.class));
        List<PatternNode> elements = ((PatternNode.Sequence) node).getElements();
        assertThat(elements, hasSize(2));
        assertThat(((PatternNode.Literal) elements.get(0)).getCodePoint(), equalTo((int) 'a'));
        assertThat(elements.get(1).getStart(), equalTo(1));
        assertThat(elements.get(1).getEnd(), equalTo(2));
    }

    @Test
    public void parsesSupplementaryCodePointsAsOneLiteral() {
        PatternNode node = root("\uD83D\uDE00");

        assertThat(((PatternNode.Literal) node).getCodePoint(), equalTo(0x1F600));
        assertThat(node.getEnd(), equalTo(2));
    }

    @Test
    public void parsesAlternationAndRepeat() {
        PatternNode node = root("a+?|b{2,}+|c{3}");

        List<PatternNode> alternatives = ((PatternNode.Alternation) node).getAlternatives();
        assertThat(alternatives, hasSize(3));
        Repeat first = (Repeat) alternatives.get(0);
        assertThat(first.getMin(), equalTo(1));
        assertThat(first.getMax(), equalTo(Repeat.UNBOUNDED));
        assertThat(first.getMode(), equalTo(Repeat.Mode.LAZY));
        Repeat second = (Repeat) alternatives.get(1);
        assertThat(second.getMin(), equalTo(2));
        assertThat(second.getMax(), equalTo(Repeat.UNBOUNDED));
        assertThat(second.getMode(), equalTo(Repeat.Mode.POSSESSIVE));
        Repeat third = (Repeat) alternatives.get(2);
        assertThat(third.getMin(), equalTo(3));
        assertThat(third.getMax(), equalTo(3));
    }

    @Test
    public void parsesGroups() {
        Group group = (Group) root("(?<name>a)");
        assertThat(group.getKind(), equalTo(Group.Kind.NAMED_CAPTURING));
        assertThat(group.getName(), equalTo("name"));

        assertThat(((Group) root("(?=a)")).getKind(), equalTo(Group.Kind.LOOKAHEAD));
        assertThat(((Group) root("(?!a)")).getKind(), equalTo(Group.Kind.NEGATIVE_LOOKAHEAD));
        assertThat(((Group) root("(?<=a)")).getKind(), equalTo(Group.Kind.LOOKBEHIND));
        assertThat(((Group) root("(?<!a)")).getKind(), equalTo(Group.Kind.NEGATIVE_LOOKBEHIND));
        assertThat(((Group) root("(?>a)")).getKind(), equalTo(Group.Kind.ATOMIC));
        assertThat(((Group) root("(a)")).getKind(), equalTo(Group.Kind.CAPTURING));
        assertThat(((Group) root("(?:a)")).getKind(), equalTo(Group.Kind.NON_CAPTURING));
    }

    @Test
    public void tracksFlagsInEffect() {
        // Inline flag expressions are not nodes, they set the flags of the nodes after them.
        List<PatternNode> elements = ((PatternNode.Sequence) root("a(?i)b(?-i:c)d")).getElements();

        assertThat(elements, hasSize(4));
        assertThat(elements.get(0).getFlags(), is(empty()));
        assertThat(elements.get(1).getFlags(), contains(PatternFlag.CASE_INSENSITIVE));
        Group scoped = (Group) elements.get(2);
        assertThat(scoped.getFlags(), contains(PatternFlag.CASE_INSENSITIVE));
        assertThat(scoped.getBody().getFlags(), is(empty()));
        assertThat(elements.get(3).getFlags(), contains(PatternFlag.CASE_INSENSITIVE));
    }

    @Test
    public void flagsInGroupAreScopedToTheGroup() {
        List<PatternNode> elements = ((PatternNode.Sequence) root("(a(?i)b)c")).getElements();

        assertThat(elements.get(1).getFlags(), is(empty()));
    }

    @Test
    public void aFlagGroupThatEndsARunOfLiteralsIsKept() {
        // The JDK folds a single (?iu)ß differently from one in a run of literals, and a flag group ends the run.
        assertThat(PatternWriter.write(root("(?iu)a(?iu)\u00df")), equalTo("(?iu)a(?:)\\xdf"));
        assertThat(PatternDfa.ofPattern(root("^(?iu)a(?iu)\u00df$"), 100).accepts("a\u1e9e"), is(false));
        assertThat(PatternDfa.ofPattern(root("^(?iu)a\u00df$"), 100).accepts("a\u1e9e"), is(true));
        // Not when both literals stay in a run or are not case-insensitive.
        assertThat(PatternWriter.write(root("(?i)ab(?-i)cd")), equalTo("(?i)ab(?-i)cd"));
        assertThat(PatternWriter.write(root("a(?s)b")), equalTo("a(?s)b"));
    }

    @Test
    public void flagsContinueIntoLaterAlternatives() {
        List<PatternNode> alternatives = ((PatternNode.Alternation) root("a(?i)b|c")).getAlternatives();

        assertThat(alternatives.get(1).getFlags(), contains(PatternFlag.CASE_INSENSITIVE));
    }

    @Test
    public void unicodeCharacterClassImpliesUnicodeCase() {
        assertThat(root("(?U)a").getFlags(),
                containsInAnyOrder(PatternFlag.UNICODE_CHARACTER_CLASS, PatternFlag.UNICODE_CASE));
        assertThat(root("(?U)(?-u)a").getFlags(), contains(PatternFlag.UNICODE_CHARACTER_CLASS));
    }

    @Test
    public void commentsModeSkipsWhitespaceAndCommentsBeforeAPropertyName() {
        assertThat(PatternWriter.write(root("(?x)\\p{ Lu}")), equalTo("\\p{Lu}"));
        assertThat(PatternWriter.write(root("(?x)\\P{#c\nL}")), equalTo("\\P{L}"));
        // Only at the start: the rest of the name is taken as is, and the JDK rejects it.
        assertThat(((PatternNode.Property) root("(?x)\\p{Lu }")).getName(), equalTo("Lu "));
        assertThrows(PatternAnalysisException.class, () -> PatternCharSets.charSet(root("(?x)\\p{Lu }")));
    }

    @Test
    public void controlEscapeNeedsACharEvenInCommentsMode() {
        // The literal must not be built: here a flag group after it would look at its code point.
        PatternParseException e = assertThrows(PatternParseException.class,
                () -> PatternParser.parse("(?x)(a(?i)\\c "));
        assertThat(e.getMessage(), containsString("Illegal control escape sequence"));
    }

    @Test
    public void commentsModeSkipsWhitespaceAndComments() {
        PatternNode node = root("(?x) a b # comment\n c");

        List<PatternNode> elements = ((PatternNode.Sequence) node).getElements();
        assertThat(elements, hasSize(3));
        // The flag only changes how the pattern is tokenized.
        assertThat(elements.get(0).getFlags(), is(empty()));
        assertThat(PatternWriter.write(node), equalTo("abc"));
    }

    @Test
    public void nulEndsAComment() {
        List<PatternNode> elements = ((PatternNode.Sequence) root("(?x)a#b\u0000c")).getElements();

        assertThat(elements, hasSize(3));
        assertThat(((PatternNode.Literal) elements.get(1)).getCodePoint(), equalTo(0));
    }

    @Test
    public void parsesCharacterClasses() {
        PatternNode.CharClass simple = (PatternNode.CharClass) root("[^a-c\\d]");
        assertThat(simple.isNegated(), is(true));
        assertThat(simple.getOperands(), hasSize(1));
        List<PatternNode> items = simple.getOperands().get(0).getItems();
        assertThat(items.get(0), instanceOf(PatternNode.ClassRange.class));
        assertThat(items.get(1), instanceOf(PatternNode.PredefinedClass.class));

        PatternNode.CharClass intersection = (PatternNode.CharClass) root("[a-z&&[^aeiou]]");
        assertThat(intersection.getOperands(), hasSize(2));
        assertThat(intersection.getOperands().get(1).getItems().get(0), instanceOf(PatternNode.CharClass.class));
    }

    @Test
    public void closingBracketFirstInClassIsLiteral() {
        PatternNode.CharClass node = (PatternNode.CharClass) root("[]a]");

        assertThat(node.getOperands().get(0).getItems(), hasSize(2));
        assertThat(PatternWriter.write(node), equalTo("[\\]a]"));
    }

    @Test
    public void verticalTabIsACharacterWhenItIsPartOfARange() {
        assertThat(PatternWriter.write(root("[\\x01-\\v]")), equalTo("[\\x01-\\x0b]"));
        assertThat(PatternWriter.write(root("[\\v-\\x7f]")), equalTo("[\\x0b-\\x7f]"));
        PatternNode.CharClass alone = (PatternNode.CharClass) root("[\\v]");
        assertThat(alone.getOperands().get(0).getItems().get(0), instanceOf(PatternNode.PredefinedClass.class));
        PatternNode.CharClass beforeDash = (PatternNode.CharClass) root("[\\v-]");
        assertThat(beforeDash.getOperands().get(0).getItems().get(0), instanceOf(PatternNode.Literal.class));
    }

    @Test
    public void keepsEmptyIntersectionOperands() {
        PatternNode.CharClass leading = (PatternNode.CharClass) root("[^&&a]");
        assertThat(leading.getOperands(), hasSize(2));
        assertThat(leading.getOperands().get(0).getItems(), is(empty()));
        assertThat(PatternWriter.write(leading), equalTo("[^&&a]"));

        assertThat(PatternWriter.write(root("[a&&]")), equalTo("[a&&]"));
    }

    @Test
    public void singleAmpersandAfterNestedClassesEndsTheRightOperand() {
        PatternNode.CharClass node = (PatternNode.CharClass) root("[a-z&&[^a]&]");

        assertThat(node.getOperands(), hasSize(1));
        List<PatternNode> union = node.getOperands().get(0).getItems();
        assertThat(union, hasSize(2));
        PatternNode.CharClass intersection = (PatternNode.CharClass) union.get(0);
        assertThat(intersection.getOperands(), hasSize(2));
        assertThat(((PatternNode.Literal) union.get(1)).getCodePoint(), equalTo((int) '&'));
        assertThat(PatternWriter.write(node), equalTo("[[a-z&&[^a]]\\&]"));
    }

    @Test
    public void classOperandsHaveOffsets() {
        PatternNode.CharClass node = (PatternNode.CharClass) root("[^ab&&c-d&&]");

        assertThat(node.getOperands(), hasSize(3));
        assertThat(node.getOperands().get(0).getStart(), equalTo(2));
        assertThat(node.getOperands().get(0).getEnd(), equalTo(4));
        assertThat(node.getOperands().get(1).getStart(), equalTo(6));
        assertThat(node.getOperands().get(1).getEnd(), equalTo(9));
        assertThat(node.getOperands().get(2).getStart(), equalTo(11));
        assertThat(node.getOperands().get(2).getEnd(), equalTo(11));
    }

    @Test
    public void parsesQuoting() {
        PatternNode node = root("\\Qa.b\\E+");

        List<PatternNode> elements = ((PatternNode.Sequence) node).getElements();
        assertThat(elements, hasSize(3));
        assertThat(elements.get(2), instanceOf(Repeat.class));
        assertThat(PatternWriter.write(node), equalTo("a\\.b+"));
    }

    @Test
    public void numberedReferenceOnlyTakesDigitsOfExistingGroups() {
        List<PatternNode> elements = ((PatternNode.Sequence) root("(a)\\11")).getElements();

        assertThat(elements, hasSize(3));
        assertThat(((PatternNode.Backreference) elements.get(1)).getNumber(), equalTo(1));
        assertThat(((PatternNode.Literal) elements.get(2)).getCodePoint(), equalTo((int) '1'));
        assertThat(PatternWriter.write(root("(a)\\11")), equalTo("(a)\\1(?:)1"));
    }

    @Test
    public void quantifierOnNothingIsParsed() {
        PatternNode node = root("{2}");

        assertThat(node, instanceOf(Repeat.class));
        assertThat(PatternParser.parse("{2}").getFeatures().has(PatternFeature.QUANTIFIED_EMPTY), is(true));
    }

    @Test
    public void collectsFeatures() {
        PatternFeatures features = PatternParser
                .parse("^(?!-)(?<=a)\\p{L}+?(?>b)*+\\1\\Qx\\E[a&&b]\\h\\R\\A\\z\\Z\\G\\01\\a\\e\\x{41}(?i)")
                .getFeatures();

        assertThat(features.getFirstOffset(PatternFeature.NEGATIVE_LOOKAHEAD), equalTo(1));
        assertThat(features.getFirstOffset(PatternFeature.LOOKBEHIND), equalTo(6));
        for (PatternFeature feature : new PatternFeature[] {
                PatternFeature.NEGATIVE_LOOKAHEAD,
                PatternFeature.LOOKBEHIND,
                PatternFeature.PROPERTY_CLASS,
                PatternFeature.ATOMIC_GROUP,
                PatternFeature.POSSESSIVE_QUANTIFIER,
                PatternFeature.BACKREFERENCE,
                PatternFeature.QUOTING,
                PatternFeature.CLASS_INTERSECTION,
                PatternFeature.LINE_BREAK,
                PatternFeature.INPUT_END_BEFORE_TERMINATOR_ANCHOR,
                PatternFeature.LAST_MATCH_ANCHOR,
                PatternFeature.OCTAL_ESCAPE,
                PatternFeature.ESCAPE_ESCAPE,
                PatternFeature.INLINE_FLAGS}) {
            assertThat(feature.toString(), features.has(feature), is(true));
        }
        assertThat(features.has(PatternFeature.LOOKAHEAD), is(false));
    }

    @Test
    public void deepNestingIsAParseError() {
        StringBuilder pattern = new StringBuilder();
        for (int i = 0; i < 200_000; i++) {
            pattern.append("(?:");
        }

        assertThrows(PatternParseException.class, () -> PatternParser.parse(pattern.toString()));
    }

    @Test
    public void nestingIsLimitedWhateverTheStackSize() {
        for (String[] shape : new String[][] {{"(?:a", ")?"}, {"[", "]"}, {"(?=", ")"}}) {
            StringBuilder pattern = new StringBuilder("b");
            for (int i = 0; i < PatternParser.MAX_NESTING; i++) {
                pattern.insert(0, shape[0]).append(shape[1]);
            }
            // The tree can be walked recursively.
            PatternNode root = PatternParser.parse(pattern.toString()).getRoot();
            assertThat(PatternParser.parse(PatternWriter.write(root)).getRoot(), equalTo(root));
            assertThat(root.hashCode(), equalTo(PatternParser.parse(pattern.toString()).getRoot().hashCode()));

            String deeper = "(?:" + pattern + ")";
            PatternParseException e = assertThrows(PatternParseException.class, () -> PatternParser.parse(deeper));
            assertThat(e.getMessage(), containsString("nested too deeply"));
        }
    }

    @Test
    public void anchorKinds() {
        assertThat(((Anchor) root("^")).getKind(), equalTo(Anchor.Kind.LINE_START));
        assertThat(((Anchor) root("$")).getKind(), equalTo(Anchor.Kind.LINE_END));
        assertThat(((Anchor) root("\\b")).getKind(), equalTo(Anchor.Kind.WORD_BOUNDARY));
    }

    @Test
    public void reportsErrorsWithPosition() {
        PatternParseException e = assertThrows(PatternParseException.class, () -> PatternParser.parse("ab(c"));

        assertThat(e.getDescription(), equalTo("Unclosed group"));
        assertThat(e.getMessage(), containsString("Unclosed group near index"));
    }

    @Test
    public void acceptsAndRejectsLikeJava8() throws IOException {
        List<PatternTestUtils.Jdk8Entry> corpus = PatternTestUtils.jdk8Corpus();
        assertThat(corpus.size() > 1000, is(true));

        StringBuilder report = new StringBuilder();
        for (PatternTestUtils.Jdk8Entry entry : corpus) {
            boolean accepted;
            try {
                PatternParser.parse(entry.pattern);
                accepted = true;
            } catch (PatternParseException e) {
                accepted = false;
            }
            if (accepted != entry.accepted) {
                report.append(entry.accepted ? "Java 8 accepts: " : "Java 8 rejects: ")
                        .append(escape(entry.pattern))
                        .append('\n');
            }
        }
        assertThat(report.toString(), report.length(), equalTo(0));
    }

    @Test
    public void rejectsWhatJava8Rejects() {
        for (String pattern : new String[] {"(?-U)",
                "(?-Ui)",
                "(?-iU)",
                "(?i-U)",
                "x{",
                "a**",
                "[a-\\d]",
                "[\\b]",
                "\\08",
                "[&&]"}) {
            assertThrows(PatternParseException.class, () -> PatternParser.parse(pattern), pattern);
        }
    }

    @Test
    public void parsesLikeJavaForAllTaskPatterns() {
        for (String pattern : PatternTestUtils.TASK_PATTERNS) {
            PatternParser.parse(pattern);
        }
    }

    @Test
    public void parsesAllPatternsInTestModels() throws IOException {
        List<String> corpus = PatternTestUtils.corpusFromTestModels();
        assertThat(corpus.isEmpty(), is(false));
        for (String pattern : corpus) {
            if (PatternTestUtils.compileOrNull(pattern) != null) {
                PatternParser.parse(pattern);
            }
        }
    }

    private static final String[] TOKENS = {"a",
            "b",
            "0",
            "1",
            "9",
            "-",
            " ",
            "#",
            "\n",
            "&",
            "&&",
            "&&&",
            "^",
            "$",
            ".",
            "|",
            "(",
            ")",
            "(?:",
            "(?=",
            "(?!",
            "(?<=",
            "(?<!",
            "(?>",
            "(?<n>",
            "(?i)",
            "(?x)",
            "(?-i)",
            "(?i:",
            "(?s)",
            "(?-U)",
            "(?U)",
            "[",
            "]",
            "[^",
            "{",
            "}",
            "{2}",
            "{1,3}",
            "{2,}",
            "{,",
            ",",
            "?",
            "*",
            "+",
            "*?",
            "++",
            "\\",
            "\\d",
            "\\D",
            "\\w",
            "\\s",
            "\\S",
            "\\b",
            "\\B",
            "\\A",
            "\\z",
            "\\Z",
            "\\G",
            "\\R",
            "\\h",
            "\\v",
            "\\1",
            "\\2",
            "\\k<n>",
            "\\Q",
            "\\E",
            "\\0",
            "\\07",
            "\\x41",
            "\\x{41}",
            "\\u0041",
            "\\cA",
            "\\p{L}",
            "\\pL",
            "\\P{Lu}",
            "\\t",
            "\\n",
            "\\e",
            "\\a",
            "\\.",
            "\\_",
            "é",
            "\uD83D\uDE00",
            "\u0000"};

    private static List<String> randomPatterns(long seed, int count) {
        Random random = new Random(seed);
        List<String> patterns = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            StringBuilder builder = new StringBuilder();
            int length = 1 + random.nextInt(9);
            for (int j = 0; j < length; j++) {
                builder.append(TOKENS[random.nextInt(TOKENS.length)]);
            }
            patterns.add(builder.toString());
        }
        return patterns;
    }

    @Test
    public void fuzzAgreesWithTheRunningJdk() {
        int disagreements = 0;
        StringBuilder report = new StringBuilder();
        for (String pattern : randomPatterns(42, 300_000)) {
            if (PatternTestUtils.hasKnownJdkDifference(pattern)) {
                continue;
            }
            String jdkError = null;
            try {
                Pattern.compile(pattern);
            } catch (PatternSyntaxException e) {
                jdkError = e.getDescription();
            }
            boolean ours;
            try {
                PatternParser.parse(pattern);
                ours = true;
            } catch (PatternParseException e) {
                ours = false;
            }
            // The parser does not check the length of look-behinds, and the property names in the tokens are valid.
            boolean ignorable = ours && jdkError != null && jdkError.contains("Look-behind group");
            if ((jdkError == null) != ours && !ignorable) {
                disagreements++;
                if (disagreements <= 40) {
                    report.append(jdkError == null ? "JDK accepts, we reject: " : "JDK rejects, we accept: ")
                            .append(escape(pattern))
                            .append('\n');
                }
            }
        }
        assertThat(report.toString(), disagreements, equalTo(0));
    }

    @Test
    public void writingIsEquivalentAndIdempotent() throws IOException {
        List<String> patterns = new ArrayList<>(PatternTestUtils.corpusFromTestModels());
        for (String pattern : PatternTestUtils.TASK_PATTERNS) {
            patterns.add(pattern);
        }
        for (PatternTestUtils.Jdk8Entry entry : PatternTestUtils.jdk8Corpus()) {
            if (entry.accepted) {
                patterns.add(entry.pattern);
            }
        }
        patterns.addAll(randomPatterns(7, 20_000));

        StringBuilder report = new StringBuilder();
        int failures = 0;
        for (String pattern : patterns) {
            Pattern original = PatternTestUtils.compileOrNull(pattern);
            if (original == null || !accepts(pattern)) {
                continue;
            }
            String written = PatternWriter.write(PatternParser.parse(pattern).getRoot());
            Pattern rewritten = PatternTestUtils.compileOrNull(written);
            String problem = null;
            if (rewritten == null) {
                problem = "written pattern does not compile";
            } else if (!PatternWriter.write(PatternParser.parse(written).getRoot()).equals(written)) {
                problem = "writing is not idempotent";
            } else if (!PatternTestUtils.hasKnownJdkDifference(pattern)) {
                problem = PatternTestUtils.findDifference(original, rewritten, pattern);
            }
            if (problem != null) {
                failures++;
                if (failures <= 30) {
                    report.append(problem)
                            .append(": ")
                            .append(escape(pattern))
                            .append(" -> ")
                            .append(escape(written))
                            .append('\n');
                }
            }
        }
        assertThat(report.toString(), failures, equalTo(0));
    }

    private static boolean accepts(String pattern) {
        try {
            PatternParser.parse(pattern);
            return true;
        } catch (PatternParseException e) {
            return false;
        }
    }

    private static String escape(String value) {
        return value.replace("\n", "\\n").replace("\t", "\\t").replace("\u0000", "\\0");
    }
}
