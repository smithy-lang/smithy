/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.EnumSet;
import java.util.HashMap;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.Shape;
import software.amazon.smithy.model.validation.Severity;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Reports constructs in {@code @pattern} traits that the regular expression engines of the servers that Smithy
 * generates do not accept, or read differently than Java.
 *
 * <p>Smithy accepts every pattern that {@code java.util.regex.Pattern} accepts. Servers validate strings with the
 * pattern (clients do not, so a change of the pattern in the server does not break them), and each server uses the
 * engine of its language:
 * <ul>
 * <li>Java servers use {@code java.util.regex}.</li>
 * <li>Rust servers use the {@code regex} crate, which does not backtrack. It rejects some constructs, and its
 * {@code \d}, {@code \w}, {@code \s} and {@code \b} are Unicode, unlike Java's.</li>
 * <li>TypeScript servers use RE2 (the {@code re2-wasm} package, with the {@code u} flag), which does not backtrack
 * either, rejects counts above 1000, and reads some Java constructs as other ones without failing.</li>
 * </ul>
 *
 * <p>A pattern that an engine rejects fails when the server validates a string with it, and a pattern that an engine
 * reads differently accepts other strings than the Java server. Both are a {@code WARNING}. Differences that only
 * affect line terminators, non-ASCII letters, digits and spaces, or case folding are a {@code NOTE}: the servers
 * accept somewhat different strings, but none of them fails. Every event has the ID
 * {@code PatternPortability.<Construct>}, and each kind of construct is reported once per pattern at its first
 * use. Use a suppression to ignore a construct, or the {@code severityOverrides} metadata to raise its severity.
 *
 * <p>The behaviors were measured with {@code regex} 1.12 and {@code re2-wasm} 1.0.2. Whether a pattern is too big
 * for the {@code regex} crate is estimated, see {@code TooBigForRust}.
 */
@SmithyUnstableApi
public final class PatternPortabilityValidator extends AbstractPatternValidator {

    private static final String RUST = "Rust servers (the regex crate)";
    private static final String RE2 = "TypeScript servers (RE2)";
    private static final String BOTH = RUST + " and " + RE2;

    /** RE2 rejects counts above this. */
    private static final int RE2_MAX_COUNT = 1000;

    /**
     * The estimated size of a pattern from which the {@code regex} crate rejects it, see {@link #size}. The
     * crate rejects a compiled pattern of more than 10 MB. The estimate was fitted on the patterns of the public AWS
     * models: the biggest one it accepts has a size of about 123,000 and the smallest one it rejects of about 172,000.
     */
    static final double RUST_MAX_SIZE = 160_000;

    /** The size that each copy of a repeated part adds to {@link #size}, besides its code points. */
    private static final double COPY_SIZE = 4;

    /**
     * The general categories that every engine knows by the same name. RE2 does not know Cn (unassigned) and the
     * {@code regex} crate does not know Cs (surrogates).
     */
    private static final Pattern GENERAL_CATEGORY = Pattern.compile(
            "L[ultmo]?|M[nce]?|N[dlo]?|P[cdseifo]?|S[mcko]?|Z[slp]?|C[cfo]?");

    @Override
    Object cacheKey(Model model, Shape shape) {
        // The differences only depend on the pattern.
        return Boolean.TRUE;
    }

    @Override
    List<PatternDifference> findUnparsedDifferences(String pattern) {
        List<PatternDifference> result = new ArrayList<>();
        for (SourceToken token : SourceToken.tokenize(pattern)) {
            if (!token.escape) {
                continue;
            }
            int i = token.start;
            boolean brace = i + 2 < pattern.length() && pattern.charAt(i + 2) == '{';
            if (token.c == 'N' && brace) {
                addJava9(result,
                        i,
                        "NamedCharacter",
                        "a named character like \\N{LATIN SMALL LETTER A}",
                        BOTH
                                + " reject the pattern");
            } else if (token.c == 'X') {
                addJava9(result,
                        i,
                        "GraphemeCluster",
                        "the grapheme cluster matcher \\X",
                        BOTH
                                + " reject the pattern");
            } else if (token.c == 'b' && brace) {
                addJava9(result,
                        i,
                        "GraphemeBoundary",
                        "the grapheme boundary \\b{g}",
                        RUST
                                + " reject the pattern, and " + RE2 + " read it as \\b and the text {g}");
            }
        }
        if (result.isEmpty()) {
            result.add(new PatternDifference("NotAnalyzed",
                    Severity.NOTE,
                    0,
                    "a construct that is not checked",
                    "The pattern is only checked if it uses the syntax of Java 8, and is not nested too deeply."));
        }
        return result;
    }

    private static void addJava9(
            List<PatternDifference> result,
            int offset,
            String id,
            String description,
            String engines
    ) {
        result.add(new PatternDifference(id,
                Severity.WARNING,
                offset,
                description,
                engines + ". Java 8 rejects it too, and the pattern is not checked further, since only the syntax "
                        + "of Java 8 is."));
    }

    @Override
    List<PatternDifference> findDifferences(Model model, Shape shape, ParsedPattern pattern) {
        List<PatternDifference> result = new ArrayList<>();
        PatternFeatures features = pattern.getFeatures();
        addFeatureDifferences(features, result);
        String source = pattern.getSource();
        List<SourceToken> tokens = SourceToken.tokenize(source);
        addSurrogateEscapes(source, tokens, result);
        if (features.has(PatternFeature.OCTAL_ESCAPE)) {
            addOctalEscape(source, features.getFirstOffset(PatternFeature.OCTAL_ESCAPE), result);
        }

        Finder finder = new Finder(source, result);
        Deque<PatternNode> pending = new ArrayDeque<>();
        pending.push(pattern.getRoot());
        while (!pending.isEmpty()) {
            PatternNode node = pending.pop();
            node.accept(finder);
            finder.enter(node);
            List<PatternNode> children = node.getChildren();
            for (int i = children.size() - 1; i >= 0; i--) {
                pending.push(children.get(i));
            }
        }
        addInlineFlags(source, tokens, result);
        addSourceConstructs(source, tokens, result);

        double size = size(pattern.getRoot());
        if (size > RUST_MAX_SIZE) {
            result.add(new PatternDifference("TooBigForRust",
                    Severity.WARNING,
                    0,
                    "parts that are repeated many times",
                    "The regex crate compiles each copy of a counted part, and Unicode classes like \\w and \\p{L} "
                            + "take many states, so " + RUST + " likely reject the pattern for being bigger than 10 "
                            + "MB. This is an estimate. Reduce the counts, or use a @length trait for the length and "
                            + "a loop like [a-z]* in the pattern."));
        }
        return result;
    }

    private static void addFeatureDifferences(PatternFeatures features, List<PatternDifference> result) {
        String lookarounds = BOTH + " reject the pattern, since they do not backtrack. The removePatternLookarounds "
                + "transform of smithy-build can rewrite most patterns without them.";
        feature(features, result, PatternFeature.LOOKAHEAD, "Lookahead", "a lookahead", lookarounds);
        feature(features,
                result,
                PatternFeature.NEGATIVE_LOOKAHEAD,
                "NegativeLookahead",
                "a negative lookahead",
                lookarounds);
        feature(features, result, PatternFeature.LOOKBEHIND, "Lookbehind", "a lookbehind", lookarounds);
        feature(features,
                result,
                PatternFeature.NEGATIVE_LOOKBEHIND,
                "NegativeLookbehind",
                "a negative lookbehind",
                lookarounds);
        feature(features,
                result,
                PatternFeature.BACKREFERENCE,
                "Backreference",
                "a backreference",
                BOTH + " reject the pattern, since they do not backtrack.");
        feature(features,
                result,
                PatternFeature.ATOMIC_GROUP,
                "AtomicGroup",
                "an atomic group",
                BOTH + " reject the pattern.");
        feature(features,
                result,
                PatternFeature.POSSESSIVE_QUANTIFIER,
                "PossessiveQuantifier",
                "a possessive quantifier",
                RE2 + " reject the pattern. " + RUST + " accept it, but read a++ as (a+)+, which can match "
                        + "different strings: ^a++a$ never matches in Java and matches aa in Rust.");
        feature(features,
                result,
                PatternFeature.QUOTING,
                "Quoting",
                "\\Q...\\E quoting",
                RUST + " reject the pattern. Escape the characters instead.");
        feature(features,
                result,
                PatternFeature.CLASS_INTERSECTION,
                "ClassIntersection",
                "a character class intersection (&&)",
                RE2 + " accept the pattern but do not support intersections, so the class matches different "
                        + "strings, without failing. " + RUST + " support them, but differ when a side is empty: "
                        + "Java reads [a&&] as [a], and Rust as a class that matches nothing.");
        feature(features,
                result,
                PatternFeature.NESTED_CLASS,
                "NestedClass",
                "a nested character class",
                RE2 + " accept the pattern but read the first ] as the end of the class, so it matches different "
                        + "strings, without failing. Java 8 also reads a negated class with a nested one "
                        + "differently than later versions, and " + BOTH + " read [[:alpha:]] as a POSIX "
                        + "class.");
        feature(features,
                result,
                PatternFeature.LINE_BREAK,
                "LineBreak",
                "the line break matcher \\R",
                BOTH + " reject the pattern.");
        feature(features,
                result,
                PatternFeature.INPUT_END_BEFORE_TERMINATOR_ANCHOR,
                "InputEndBeforeTerminatorAnchor",
                "the anchor \\Z",
                BOTH + " reject the pattern.");
        feature(features,
                result,
                PatternFeature.LAST_MATCH_ANCHOR,
                "LastMatchAnchor",
                "the anchor \\G",
                BOTH + " reject the pattern.");
        feature(features,
                result,
                PatternFeature.ESCAPE_ESCAPE,
                "EscapeEscape",
                "the escape \\e",
                BOTH + " reject the pattern. Use \\x1b instead.");
        feature(features,
                result,
                PatternFeature.QUANTIFIED_EMPTY,
                "QuantifiedEmpty",
                "a quantifier with nothing to repeat",
                RE2 + " reject the pattern or read the quantifier as text, and " + RUST + " reject it or "
                        + "repeat what comes before. Put what is repeated in a group, like (?:a{2}){3}.");
    }

    private static void feature(
            PatternFeatures features,
            List<PatternDifference> result,
            PatternFeature feature,
            String id,
            String description,
            String explanation
    ) {
        if (features.has(feature)) {
            result.add(new PatternDifference(id,
                    Severity.WARNING,
                    features.getFirstOffset(feature),
                    description,
                    explanation));
        }
    }

    private static void addOctalEscape(String source, int offset, List<PatternDifference> result) {
        // Java reads \0 and up to three octal digits, the third only if the first is at most 3, and RE2 reads \0
        // and two more.
        int digits = 0;
        for (int i = offset + 2; i < source.length() && digits < 3; i++) {
            char c = source.charAt(i);
            if (c < '0' || c > '7' || (digits == 2 && source.charAt(offset + 2) > '3')) {
                break;
            }
            digits++;
        }
        result.add(new PatternDifference("OctalEscape",
                Severity.WARNING,
                offset,
                "an octal escape",
                RUST + " reject the pattern" + (digits == 3
                        ? ", and " + RE2 + " read \\0 and only two more digits, so they match other strings"
                        : "")
                        + ". Use a hexadecimal escape like \\x0a instead."));
    }

    /**
     * Reports {@code \\uD800} to {@code \\uDFFF} escapes, which Java joins into code points above U+FFFF when they
     * are a pair.
     */
    private static void addSurrogateEscapes(String source, List<SourceToken> tokens, List<PatternDifference> result) {
        for (SourceToken token : tokens) {
            if (token.escape && token.c == 'u') {
                int value = hex(source, token.start + 2, token.start + 6);
                if (value >= 0xD800 && value <= 0xDFFF) {
                    result.add(new PatternDifference("SurrogateEscape",
                            Severity.WARNING,
                            token.start,
                            "an escape of half of a UTF-16 pair, like \\uD83D",
                            RUST + " reject the pattern, and " + RE2 + " do not match the code point that Java "
                                    + "makes of a pair. Write the code point instead, like \\x{1F600}."));
                    return;
                }
            }
        }
    }

    private static int hex(String source, int start, int end) {
        if (end > source.length()) {
            return -1;
        }
        int value = 0;
        for (int i = start; i < end; i++) {
            int digit = Character.digit(source.charAt(i), 16);
            if (digit < 0) {
                return -1;
            }
            value = value * 16 + digit;
        }
        return value;
    }

    /**
     * Reports the inline flags that the engines reject, from the source, since the nodes have the flags that are in
     * effect, Java's U turns on u, and a flag that is turned off or with nothing after it is on no node.
     */
    private static void addInlineFlags(String source, List<SourceToken> tokens, List<PatternDifference> result) {
        boolean comments = false;
        boolean unicodeCase = false;
        boolean unixLines = false;
        for (SourceToken token : tokens) {
            int i = token.start;
            if (!token.escape && token.depth == 0
                    && token.c == '('
                    && i + 1 < source.length()
                    && source.charAt(i + 1) == '?') {
                // Flags that are turned off are reported too, since the engines reject them as well.
                boolean off = false;
                for (int j = i + 2; j < source.length(); j++) {
                    char flag = source.charAt(j);
                    if (flag == '-' && !off) {
                        off = true;
                    } else if (flag == 'x' && !comments) {
                        comments = true;
                        result.add(new PatternDifference("CommentsFlag",
                                Severity.WARNING,
                                j,
                                "the flag x",
                                RE2 + " reject the pattern. " + RUST + " support it."));
                    } else if (flag == 'u' && !unicodeCase) {
                        unicodeCase = true;
                        result.add(new PatternDifference("UnicodeCaseFlag",
                                Severity.WARNING,
                                j,
                                "the flag u",
                                RE2 + " reject the pattern. " + (off
                                        ? RUST + " turn off Unicode with -u, which makes \\w, \\d, \\s and \\b "
                                                + "ASCII, and reject the pattern if it has . or a negated class like "
                                                + "[^a] where it is off."
                                        : RUST + " fold Unicode letters without it.")));
                    } else if (flag == 'd' && !unixLines) {
                        unixLines = true;
                        result.add(new PatternDifference("UnixLinesFlag",
                                Severity.WARNING,
                                j,
                                "the flag d",
                                BOTH + " reject the pattern."));
                    } else if ("idmsuxU".indexOf(flag) < 0) {
                        break;
                    }
                }
            }
        }
    }

    /**
     * Reports constructs that the parser reads as plain characters, so they are only seen in the source: {@code \\<}
     * and {@code \\>}, escapes of characters that are not ASCII, {@code ~~} and {@code --} in a class, and POSIX
     * classes like {@code [[:alpha:]]}.
     */
    private static void addSourceConstructs(String source, List<SourceToken> tokens, List<PatternDifference> result) {
        boolean angle = false;
        boolean nonAscii = false;
        boolean tilde = false;
        boolean difference = false;
        boolean posix = false;
        for (int t = 0; t < tokens.size(); t++) {
            SourceToken token = tokens.get(t);
            int i = token.start;
            char c = token.c;
            // The next character, if it comes right after this one and is not escaped.
            SourceToken next = t + 1 < tokens.size() ? tokens.get(t + 1) : null;
            boolean twice = next != null && !token.escape && !next.escape && next.start == i + 1 && next.c == c;
            if (token.escape) {
                if (c >= 0x80 && !nonAscii) {
                    nonAscii = true;
                    result.add(new PatternDifference("NonAsciiEscape",
                            Severity.WARNING,
                            i,
                            "an escape of a character that is not ASCII, like \\é",
                            BOTH + " reject the pattern. Write the character without \\."));
                }
                if ((c == '<' || c == '>') && !angle) {
                    angle = true;
                    result.add(new PatternDifference("AngleBracketEscape",
                            Severity.WARNING,
                            i,
                            "the escape \\" + c,
                            "Java and " + RE2 + " read it as " + c + ", and " + RUST + " read it as a word "
                                    + "boundary, or reject the pattern in a class. Write " + c + " without \\."));
                }
            } else if (token.opensClass) {
                if (token.depth > 0 && !posix
                        && i + 1 < source.length()
                        && source.charAt(i + 1) == ':'
                        && source.indexOf(":]", i + 2) > 0) {
                    posix = true;
                    result.add(new PatternDifference("PosixClass",
                            Severity.WARNING,
                            i,
                            "a class like [[:alpha:]]",
                            BOTH + " read it as a POSIX class, like the ASCII letters, and Java as a class "
                                    + "with the characters :, a, l, p and h."));
                }
            } else if (token.depth > 0 && c == '~' && twice && !tilde) {
                tilde = true;
                result.add(new PatternDifference("ClassSymmetricDifference",
                        Severity.WARNING,
                        i,
                        "~~ in a class",
                        RUST + " read it as the symmetric difference of the sets around it, and Java and RE2 as "
                                + "the character ~. Escape it as \\~."));
            } else if (token.depth > 0 && c == '-' && twice && !difference && !onlyDashes(source, i)) {
                difference = true;
                result.add(new PatternDifference("ClassDifference",
                        Severity.WARNING,
                        i,
                        "-- in a class",
                        RUST + " read it as the difference of the sets around it, and Java and RE2 as the "
                                + "character - or a range that starts or ends with it, like [a-z--c] with the range "
                                + "--c. Escape it as \\-."));
            }
        }
    }

    /**
     * @return whether the class around a {@code -} at an offset only has dashes, like {@code [--]} or {@code [^---]},
     *   which every engine reads as the character {@code -}.
     */
    private static boolean onlyDashes(String source, int offset) {
        int start = offset;
        while (start > 0 && source.charAt(start - 1) == '-') {
            start--;
        }
        if (start > 0 && source.charAt(start - 1) == '^') {
            start--;
        }
        if (start == 0 || source.charAt(start - 1) != '[' || (start > 1 && source.charAt(start - 2) == '\\')) {
            return false;
        }
        int end = offset;
        while (end < source.length() && source.charAt(end) == '-') {
            end++;
        }
        return end < source.length() && source.charAt(end) == ']';
    }

    /**
     * The number of ranges of UTF-8 byte sequences of each general category, measured on Java 21 (Unicode 15), so the
     * estimates do not depend on the version of Java that runs the validator.
     */
    private static final Map<String, Integer> CATEGORY_SIZES = new HashMap<>();

    static {
        String[] sizes = {"L",
                "802",
                "Lu",
                "659",
                "Ll",
                "679",
                "Lt",
                "10",
                "Lm",
                "74",
                "Lo",
                "615",
                "M",
                "343",
                "Mn",
                "361",
                "Mc",
                "193",
                "Me",
                "5",
                "N",
                "142",
                "Nd",
                "64",
                "Nl",
                "14",
                "No",
                "75",
                "P",
                "196",
                "Pc",
                "7",
                "Pd",
                "19",
                "Ps",
                "79",
                "Pe",
                "76",
                "Pi",
                "11",
                "Pf",
                "10",
                "Po",
                "189",
                "S",
                "278",
                "Sm",
                "69",
                "Sc",
                "22",
                "Sk",
                "33",
                "So",
                "227",
                "Z",
                "8",
                "Zs",
                "7",
                "Zl",
                "1",
                "Zp",
                "1",
                "C",
                "798",
                "Cc",
                "3",
                "Cf",
                "22",
                "Cs",
                "1",
                "Co",
                "8",
                "Cn",
                "786"};
        for (int i = 0; i < sizes.length; i += 2) {
            CATEGORY_SIZES.put(sizes[i], Integer.valueOf(sizes[i + 1]));
        }
    }

    /**
     * Estimates the size of the program that the {@code regex} crate compiles for a pattern: the number of UTF-8 byte
     * ranges of each set of code points, with Unicode {@code \\w}, {@code \\d} and {@code \\s} like the crate, for each
     * copy of a counted part, and a few states for each copy. The sizes of classes do not depend on the version of
     * Java. The estimate is too big for some classes, about 25% for {@code \\p{L}} and 60% for {@code \\p{Lu}}, and
     * too small for {@code .} and large ranges, about 25%, but those need counts above 1000, which are reported for
     * RE2. RE2 also runs out of memory for some big patterns, like {@code ^\\p{L}{1,80}$}, but its use of memory does
     * not follow this estimate, so it is not estimated.
     */
    static double size(PatternNode node) {
        if (node instanceof PatternNode.Literal) {
            return 1;
        } else if (node instanceof PatternNode.Dot) {
            // All but \n, or all.
            return 8;
        } else if (node instanceof PatternNode.PredefinedClass) {
            return predefinedSize(((PatternNode.PredefinedClass) node).getKind());
        } else if (node instanceof PatternNode.Property) {
            return propertySize((PatternNode.Property) node);
        } else if (node instanceof PatternNode.ClassRange) {
            PatternNode.ClassRange range = (PatternNode.ClassRange) node;
            return utf8Ranges(range.getLow(), range.getHigh());
        } else if (node instanceof PatternNode.CharClass) {
            PatternNode.CharClass charClass = (PatternNode.CharClass) node;
            double result = Double.MAX_VALUE;
            for (PatternNode.ClassOperand operand : charClass.getOperands()) {
                result = Math.min(result, operandSize(operand));
            }
            // The complement of a small set has a few ranges, and of a big one about as many.
            return charClass.isNegated() ? Math.max(result, 8) : result;
        } else if (node instanceof PatternNode.Repeat) {
            PatternNode.Repeat repeat = (PatternNode.Repeat) node;
            int copies = repeat.getMax() == PatternNode.Repeat.UNBOUNDED
                    ? Math.max(1, repeat.getMin())
                    : repeat.getMax();
            return (size(repeat.getBody()) + COPY_SIZE) * copies;
        } else if (node instanceof PatternNode.Group && isLookaround((PatternNode.Group) node)) {
            return 0;
        }
        double size = 0;
        for (PatternNode child : node.getChildren()) {
            size += size(child);
        }
        return size;
    }

    /**
     * The size of a union of items of a class. ASCII code points are one range of bytes however many there are, and a
     * property with its complement is every code point.
     */
    private static double operandSize(PatternNode.ClassOperand operand) {
        boolean ascii = false;
        double other = 0;
        Set<String> properties = new HashSet<>();
        for (PatternNode item : operand.getItems()) {
            if (item instanceof PatternNode.Literal) {
                if (((PatternNode.Literal) item).getCodePoint() < 0x80) {
                    ascii = true;
                } else {
                    other++;
                }
            } else if (item instanceof PatternNode.ClassRange) {
                PatternNode.ClassRange range = (PatternNode.ClassRange) item;
                if (range.getLow() < 0x80) {
                    ascii = true;
                }
                if (range.getHigh() >= 0x80) {
                    other += utf8Ranges(Math.max(0x80, range.getLow()), range.getHigh());
                }
            } else {
                if (item instanceof PatternNode.Property) {
                    PatternNode.Property property = (PatternNode.Property) item;
                    String name = property.getName();
                    if (properties.contains((property.isNegated() ? "" : "^") + name)) {
                        return 8;
                    }
                    properties.add((property.isNegated() ? "^" : "") + name);
                }
                other += size(item);
            }
        }
        return other + (ascii ? 1 : 0);
    }

    /**
     * The sizes of the Unicode {@code \\w}, {@code \\d} and {@code \\s} of the crate, measured on Java 21, except
     * {@code \\w} and {@code \\W}, whose number of byte ranges made the estimate about 25% too big. Their sizes are
     * fitted on the largest count of {@code ^(?:\\w){1,n}$} that the crate 1.13 compiles (209, and 225 for
     * {@code \\W}), so the estimate for them is about right. With these, the public AWS models still have no pattern
     * that the crate rejects for its size and that is estimated below {@link #RUST_MAX_SIZE}.
     */
    private static int predefinedSize(PatternNode.PredefinedClass.Kind kind) {
        switch (kind) {
            case WORD:
                return 761;
            case NOT_WORD:
                return 707;
            case DIGIT:
                return 64;
            case NOT_DIGIT:
                return 184;
            case SPACE:
                return 10;
            case NOT_SPACE:
                return 23;
            default:
                return 8;
        }
    }

    private static double propertySize(PatternNode.Property property) {
        String name = property.getName();
        if (name.startsWith("Is")) {
            name = name.substring(2);
        }
        Integer size = CATEGORY_SIZES.get(name);
        if (size != null) {
            return size;
        }
        // Scripts and other properties are rare: measure them with the running version of Java.
        try {
            return utf8Ranges(PatternCharSets.charSet(PatternNode.Property.of(property.getName(),
                    false,
                    EnumSet.noneOf(PatternFlag.class))));
        } catch (PatternAnalysisException e) {
            return 8;
        }
    }

    private static boolean isLookaround(PatternNode.Group group) {
        switch (group.getKind()) {
            case LOOKAHEAD:
            case NEGATIVE_LOOKAHEAD:
            case LOOKBEHIND:
            case NEGATIVE_LOOKBEHIND:
                return true;
            default:
                return false;
        }
    }

    /**
     * @return the number of ranges of UTF-8 byte sequences that match the set, which is what the engines compile.
     */
    static long utf8Ranges(PatternCharSet set) {
        long count = 0;
        for (int i = 0; i < set.getRangeCount(); i++) {
            count += utf8Ranges(set.getRangeLow(i), set.getRangeHigh(i));
        }
        return count;
    }

    private static final int[] UTF8_MAX = {0x7F, 0x7FF, 0xFFFF, 0x10FFFF};

    private static long utf8Ranges(int low, int high) {
        // Split where the number of bytes changes.
        for (int max : UTF8_MAX) {
            if (low <= max && high > max) {
                return utf8Ranges(low, max) + utf8Ranges(max + 1, high);
            }
        }
        if (high <= 0x7F) {
            return 1;
        }
        // Split where a continuation byte does not cover all of its values.
        for (int bytes = 1; bytes < 4; bytes++) {
            int mask = (1 << (6 * bytes)) - 1;
            if ((low & ~mask) != (high & ~mask)) {
                if ((low & mask) != 0) {
                    return utf8Ranges(low, low | mask) + utf8Ranges((low | mask) + 1, high);
                }
                if ((high & mask) != mask) {
                    return utf8Ranges(low, (high & ~mask) - 1) + utf8Ranges(high & ~mask, high);
                }
            }
        }
        return 1;
    }

    /**
     * A character of the source of a pattern, or an escape, for the checks that read the source. Quoted text
     * ({@code \\Q...\\E}), and whitespace and comments in the mode of the flag {@code x}, are left out, like Java
     * does.
     */
    static final class SourceToken {
        /** Offset of the character, or of the backslash of an escape. */
        final int start;
        /** The character, or the one after the backslash of an escape. */
        final char c;
        final boolean escape;
        /** Number of classes around the token, without the one that it opens or closes. */
        final int depth;
        final boolean opensClass;

        private SourceToken(int start, char c, boolean escape, int depth, boolean opensClass) {
            this.start = start;
            this.c = c;
            this.escape = escape;
            this.depth = depth;
            this.opensClass = opensClass;
        }

        static List<SourceToken> tokenize(String source) {
            List<SourceToken> tokens = new ArrayList<>();
            int depth = 0;
            // Offset after which a ] is a character, since it comes first in a class, like in []a] or [^]a].
            int classStart = -1;
            boolean comments = false;
            // Whether the flag x is on, for each group around the current offset.
            Deque<Boolean> groups = new ArrayDeque<>();
            int i = 0;
            while (i < source.length()) {
                char c = source.charAt(i);
                if (c == '\\' && i + 1 < source.length()) {
                    char next = source.charAt(i + 1);
                    if (next == 'Q') {
                        int end = source.indexOf("\\E", i + 2);
                        i = end < 0 ? source.length() : end + 2;
                        continue;
                    }
                    tokens.add(new SourceToken(i, next, true, depth, false));
                    // \cX controls the next character, which can be [ or ].
                    i += next == 'c' ? 3 : 2;
                    continue;
                }
                if (comments && (c == ' ' || (c >= 0x09 && c <= 0x0D))) {
                    i++;
                    continue;
                }
                if (comments && c == '#') {
                    while (i < source.length() && !isLineTerminator(source.charAt(i))) {
                        i++;
                    }
                    continue;
                }
                if (c == '[') {
                    tokens.add(new SourceToken(i, c, false, depth, true));
                    depth++;
                    classStart = i + 1;
                    if (classStart < source.length() && source.charAt(classStart) == '^') {
                        classStart++;
                    }
                    i++;
                    continue;
                } else if (c == ']' && depth > 0 && i != classStart) {
                    depth--;
                    tokens.add(new SourceToken(i, c, false, depth, false));
                    i++;
                    continue;
                } else if (depth == 0 && c == '(') {
                    groups.push(comments);
                    if (i + 1 < source.length() && source.charAt(i + 1) == '?') {
                        int j = i + 2;
                        boolean on = true;
                        boolean x = comments;
                        while (j < source.length() && "idmsuxU-".indexOf(source.charAt(j)) >= 0) {
                            if (source.charAt(j) == '-') {
                                on = false;
                            } else if (source.charAt(j) == 'x') {
                                x = on;
                            }
                            j++;
                        }
                        if (j < source.length() && source.charAt(j) == ')') {
                            // Flags for the rest of the enclosing group.
                            groups.pop();
                            comments = x;
                        } else if (j < source.length() && source.charAt(j) == ':') {
                            comments = x;
                        }
                    }
                } else if (depth == 0 && c == ')' && !groups.isEmpty()) {
                    comments = groups.pop();
                }
                tokens.add(new SourceToken(i, c, false, depth, false));
                i++;
            }
            return tokens;
        }

        private static boolean isLineTerminator(char c) {
            return c == '\n' || c == '\r' || c == 0x85 || c == 0x2028 || c == 0x2029;
        }
    }

    /**
     * Finds the constructs that are only apparent in the nodes of the tree.
     */
    private static final class Finder extends PatternNode.Visitor.Default<Void> {
        private final String source;
        private final List<PatternDifference> result;
        private final Set<PatternFlag> flagsSeen = EnumSet.noneOf(PatternFlag.class);
        private final Map<PatternNode, Long> products = new IdentityHashMap<>();

        Finder(String source, List<PatternDifference> result) {
            this.source = source;
            this.result = result;
        }

        @Override
        protected Void getDefault(PatternNode node) {
            checkFlags(node);
            return null;
        }

        /**
         * @return the product of the counts of the counted quantifiers around a node and of the node, like RE2
         *   computes it: the most of a count, or the least if there is no most, and nothing for *, + and ?.
         */
        private long countProduct(PatternNode.Repeat node) {
            Long outer = products.get(node);
            return Math.min(Long.MAX_VALUE / 2, (outer == null ? 1 : outer) * count(node));
        }

        /**
         * Records the product of the counts around the children of a node, before they are visited.
         */
        void enter(PatternNode node) {
            Long outer = products.get(node);
            long product = outer == null ? 1 : outer;
            if (node instanceof PatternNode.Repeat) {
                product = Math.min(Long.MAX_VALUE / 2, product * count((PatternNode.Repeat) node));
            }
            for (PatternNode child : node.getChildren()) {
                products.put(child, product);
            }
        }

        private static long count(PatternNode.Repeat repeat) {
            int min = repeat.getMin();
            int max = repeat.getMax();
            if (max == PatternNode.Repeat.UNBOUNDED) {
                return min <= 1 ? 1 : min;
            }
            return max <= 1 ? 1 : max;
        }

        private void add(PatternNode node, Severity severity, String id, String description, String explanation) {
            result.add(new PatternDifference(id, severity, Math.max(0, node.getStart()), description, explanation));
        }

        private void checkFlags(PatternNode node) {
            for (PatternFlag flag : node.getFlags()) {
                // The flag i is only reported without u, which a later node can have.
                if (flagsSeen.contains(flag)
                        || (flag == PatternFlag.CASE_INSENSITIVE
                                && node.getFlags().contains(PatternFlag.UNICODE_CASE))) {
                    continue;
                }
                flagsSeen.add(flag);
                switch (flag) {
                    case CASE_INSENSITIVE:
                        add(node,
                                Severity.NOTE,
                                "CaseInsensitive",
                                "the flag i",
                                "Java only folds the case of ASCII letters without the flag u, and "
                                        + BOTH + " fold Unicode letters: (?i)k matches the Kelvin sign K in "
                                        + "them and not in Java.");
                        break;
                    case MULTILINE:
                        add(node,
                                Severity.NOTE,
                                "MultilineFlag",
                                "the flag m",
                                "In Java ^ and $ match at every line terminator, like \\r and \\u2028, and in "
                                        + BOTH + " only at \\n.");
                        break;
                    case UNICODE_CHARACTER_CLASS:
                        add(node,
                                Severity.WARNING,
                                "UnicodeCharacterClassFlag",
                                "the flag U",
                                "In Java it makes \\w, \\d, \\s and \\b Unicode. " + BOTH + " read it as the flag "
                                        + "for lazy quantifiers, and RE2 keeps \\w, \\d, \\s and \\b ASCII, so they "
                                        + "match different strings.");
                        break;
                    default:
                        break;
                }
            }
        }

        @Override
        public Void visitDot(PatternNode.Dot node) {
            checkFlags(node);
            Set<PatternFlag> flags = node.getFlags();
            if (!flags.contains(PatternFlag.DOTALL) && !flags.contains(PatternFlag.UNIX_LINES)) {
                add(node,
                        Severity.NOTE,
                        "Dot",
                        "the dot",
                        "In Java it does not match \\n, \\r, \\u0085, \\u2028 and \\u2029, and in " + BOTH
                                + " it only does not match \\n.");
            }
            return null;
        }

        @Override
        public Void visitPredefinedClass(PatternNode.PredefinedClass node) {
            checkFlags(node);
            boolean unicode = node.getFlags().contains(PatternFlag.UNICODE_CHARACTER_CLASS);
            String escape = "\\" + node.getKind().getEscape();
            switch (node.getKind()) {
                case DIGIT:
                case NOT_DIGIT:
                case WORD:
                case NOT_WORD:
                    if (!unicode) {
                        add(node,
                                Severity.NOTE,
                                "UnicodeClass",
                                escape,
                                "In Java and " + RE2 + " it is ASCII, and in " + RUST + " it is Unicode: \\d "
                                        + "matches digits like \\u0660 and \\w letters like é, or a Cyrillic "
                                        + "а that looks like a. Use [0-9] or [A-Za-z0-9_] if the pattern is meant "
                                        + "to only allow ASCII.");
                    }
                    break;
                case SPACE:
                case NOT_SPACE:
                    add(node,
                            Severity.NOTE,
                            "WhitespaceClass",
                            escape,
                            "In Java it is [ \\t\\n\\x0B\\f\\r], in " + RE2 + " it does not match \\x0B, and in "
                                    + RUST + " it also matches Unicode spaces like \\u00a0 and \\u2028.");
                    break;
                case VERTICAL_SPACE:
                    add(node,
                            Severity.WARNING,
                            "VerticalSpaceClass",
                            escape,
                            "In Java it matches line terminators like \\n, and in " + BOTH + " it only matches "
                                    + "the vertical tab \\x0B.");
                    break;
                default:
                    add(node,
                            Severity.WARNING,
                            "JavaSpaceClass",
                            escape,
                            BOTH + " reject the pattern.");
                    break;
            }
            return null;
        }

        @Override
        public Void visitAnchor(PatternNode.Anchor node) {
            checkFlags(node);
            if (node.getKind() == PatternNode.Anchor.Kind.WORD_BOUNDARY
                    || node.getKind() == PatternNode.Anchor.Kind.NOT_WORD_BOUNDARY) {
                add(node,
                        Severity.NOTE,
                        "WordBoundary",
                        "\\" + (node.getKind() == PatternNode.Anchor.Kind.WORD_BOUNDARY ? "b" : "B"),
                        "Java 8 to 18 and " + RUST + " count letters like é as word characters, and Java 19 and "
                                + "later and " + RE2 + " do not.");
            }
            return null;
        }

        @Override
        public Void visitProperty(PatternNode.Property node) {
            checkFlags(node);
            String name = node.getName();
            if (name.equals("C") || name.equals("IsC")) {
                add(node,
                        Severity.NOTE,
                        "OtherCategory",
                        "the property \\p{C}",
                        "Java 9 and later and " + RUST + " count the unassigned code points as C, and Java 8 and "
                                + RE2 + " do not, so \\P{C} matches them in some servers.");
            }
            if (!GENERAL_CATEGORY.matcher(name).matches()) {
                add(node,
                        Severity.WARNING,
                        "PropertyName",
                        "the property \\p{" + name + "}",
                        "Only the names of the general categories, like L, Lu or Nd without Is, mean the same in "
                                + "every engine. " + RE2 + " reject the other ones, and " + RUST + " reject "
                                + "the Java ones or read them as Unicode properties with other code points, like "
                                + "Alpha, which is ASCII in Java.");
            }
            return null;
        }

        @Override
        public Void visitLiteral(PatternNode.Literal node) {
            checkFlags(node);
            int start = node.getStart();
            if (start >= 0 && start + 2 < source.length()
                    && source.charAt(start) == '\\'
                    && source.charAt(start + 1) == 'c') {
                add(node,
                        Severity.WARNING,
                        "ControlEscape",
                        "a control escape like \\cJ",
                        RUST + " reject the "
                                + "pattern. Use a hexadecimal escape like \\x0a instead.");
            }
            checkSurrogate(node, node.getCodePoint());
            return null;
        }

        @Override
        public Void visitClassRange(PatternNode.ClassRange node) {
            checkFlags(node);
            checkSurrogate(node, node.getLow());
            checkSurrogate(node, node.getHigh());
            return null;
        }

        private void checkSurrogate(PatternNode node, int codePoint) {
            int start = node.getStart();
            boolean escaped = start >= 0 && start + 1 < source.length()
                    && source.charAt(start) == '\\'
                    && source.charAt(start + 1) == 'u';
            // An escape like \\uD800 is reported as SurrogateEscape.
            if (codePoint >= 0xD800 && codePoint <= 0xDFFF && !escaped) {
                add(node,
                        Severity.WARNING,
                        "SurrogateCodePoint",
                        "a code point between U+D800 and U+DFFF",
                        RUST + " reject the pattern and " + RE2 + " never match it. They are halves of UTF-16 "
                                + "pairs, which are not in valid strings.");
            }
        }

        @Override
        public Void visitClassOperand(PatternNode.ClassOperand node) {
            checkFlags(node);
            List<PatternNode> items = node.getItems();
            for (int i = 0; i + 2 < items.size(); i++) {
                PatternNode first = items.get(i);
                PatternNode dash = items.get(i + 1);
                if ((first instanceof PatternNode.PredefinedClass || first instanceof PatternNode.Property)
                        && dash instanceof PatternNode.Literal
                        && ((PatternNode.Literal) dash).getCodePoint() == '-'
                        && dash.getStart() >= 0
                        && dash.getStart() < source.length()
                        && source.charAt(dash.getStart()) == '-') {
                    add(dash,
                            Severity.WARNING,
                            "DashAfterClass",
                            "a - after a class like \\w in a class",
                            RUST + " read it as a range from the class and reject the pattern. Java and RE2 "
                                    + "read it as -. Escape it as \\- or put it at the end of the class.");
                    return null;
                }
            }
            return null;
        }

        @Override
        public Void visitRepeat(PatternNode.Repeat node) {
            checkFlags(node);
            int largest = Math.max(node.getMin(), node.getMax());
            if (largest <= RE2_MAX_COUNT && countProduct(node) > RE2_MAX_COUNT) {
                add(node,
                        Severity.WARNING,
                        "LargeNestedCount",
                        "counts whose product is above " + RE2_MAX_COUNT + ", like (?:a{500}){3}",
                        RE2 + " reject the pattern. Use a @length trait for the length, and a loop like * in the "
                                + "pattern.");
            }
            if (largest > RE2_MAX_COUNT) {
                add(node,
                        Severity.WARNING,
                        "LargeCount",
                        "a count above " + RE2_MAX_COUNT,
                        RE2 + " reject the pattern. Use a @length trait for the length, and a loop like * "
                                + "in the pattern.");
            }
            return null;
        }
    }
}
