/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.BitSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.regex.PatternSyntaxException;

/**
 * Finds the code points that the nodes of a pattern that match one character match.
 *
 * <p>The sets of classes like {@code \w}, {@code \p{L}} and {@code .} come from the JDK that is running, by asking it
 * about every code point, so they are the same as the ones used when the pattern matches. This means they depend on the
 * Unicode data of that JDK.
 */
final class PatternCharSets {

    private static final ConcurrentMap<String, PatternCharSet> PROBED = new ConcurrentHashMap<>();
    private static volatile int[] cased;

    private PatternCharSets() {}

    /**
     * Gets the code points matched by a pattern that matches one code point.
     */
    static PatternCharSet probe(String regex, int javaFlags) {
        String key = javaFlags + ":" + regex;
        PatternCharSet result = PROBED.get(key);
        if (result == null) {
            result = doProbe(regex, javaFlags);
            PROBED.put(key, result);
        }
        return result;
    }

    private static PatternCharSet doProbe(String regex, int javaFlags) {
        Matcher matcher = Pattern.compile(regex, javaFlags).matcher("");
        PatternCharSet.Builder builder = PatternCharSet.builder();
        int rangeStart = -1;
        char[] buffer = new char[2];
        for (int cp = PatternCharSet.MIN; cp <= PatternCharSet.MAX; cp++) {
            int length = Character.toChars(cp, buffer, 0);
            boolean matches = matcher.reset(new String(buffer, 0, length)).matches();
            if (matches && rangeStart < 0) {
                rangeStart = cp;
            } else if (!matches && rangeStart >= 0) {
                builder.add(rangeStart, cp - 1);
                rangeStart = -1;
            }
        }
        if (rangeStart >= 0) {
            builder.add(rangeStart, PatternCharSet.MAX);
        }
        return builder.build();
    }

    /**
     * Converts embedded flags to the flags of {@link Pattern}.
     */
    static int toJavaFlags(Set<PatternFlag> flags) {
        int result = 0;
        for (PatternFlag flag : flags) {
            switch (flag) {
                case CASE_INSENSITIVE:
                    result |= Pattern.CASE_INSENSITIVE;
                    break;
                case UNIX_LINES:
                    result |= Pattern.UNIX_LINES;
                    break;
                case MULTILINE:
                    result |= Pattern.MULTILINE;
                    break;
                case DOTALL:
                    result |= Pattern.DOTALL;
                    break;
                case UNICODE_CASE:
                    result |= Pattern.UNICODE_CASE;
                    break;
                case UNICODE_CHARACTER_CLASS:
                    result |= Pattern.UNICODE_CHARACTER_CLASS;
                    break;
                case CANON_EQ:
                    throw new PatternAnalysisException("The CANON_EQ flag is not supported");
                default:
                    break;
            }
        }
        return result;
    }

    /**
     * Folds the case of a set if the flags ask for it.
     */
    static PatternCharSet foldCaseIfNeeded(PatternCharSet set, Set<PatternFlag> flags) {
        return foldCaseIfNeeded(set, flags, false);
    }

    /**
     * Folds the case of a set if the flags ask for it.
     *
     * @param asRange True if the set is a range of a class, like {@code [k-k]}, which the JDK folds differently from a
     *   single code point.
     */
    static PatternCharSet foldCaseIfNeeded(PatternCharSet set, Set<PatternFlag> flags, boolean asRange) {
        if (!flags.contains(PatternFlag.CASE_INSENSITIVE)) {
            return set;
        }
        return foldCase(set, flags.contains(PatternFlag.UNICODE_CASE), asRange);
    }

    /**
     * Adds the code points that match the ones in the set when the case is ignored.
     *
     * <p>The JDK is asked, like for the other classes, since it folds a single code point and a range differently and
     * its rules changed between versions. Each range of the set is checked as a range (or a single code point) against
     * the code points that have a case mapping, which are the only ones that a different code point can match.
     */
    static PatternCharSet foldCase(PatternCharSet set, boolean unicode, boolean asRange) {
        int flags = Pattern.CASE_INSENSITIVE | (unicode ? Pattern.UNICODE_CASE : 0);
        PatternCharSet.Builder builder = PatternCharSet.builder();
        builder.add(set);
        for (int r = 0; r < set.getRangeCount(); r++) {
            builder.add(foldRange(set.getRangeLow(r), set.getRangeHigh(r), flags, asRange));
        }
        return builder.build();
    }

    /**
     * Gets the code points that a literal matches when it is in a run of two or more literals, like {@code ab}, which
     * the JDK compiles to a slice that folds case differently from a single literal: {@code (?iu)\u00df} does not
     * match U+1E9E, and {@code (?iu)\u00df\u00df} matches U+00DF U+1E9E. Each code point of a slice is compared on its
     * own, so the JDK is asked with a slice of the code point twice and a candidate in the first place.
     */
    static PatternCharSet foldInRunIfNeeded(int codePoint, Set<PatternFlag> flags) {
        if (!flags.contains(PatternFlag.CASE_INSENSITIVE)) {
            return PatternCharSet.of(codePoint);
        }
        int javaFlags = Pattern.CASE_INSENSITIVE
                | (flags.contains(PatternFlag.UNICODE_CASE) ? Pattern.UNICODE_CASE : 0);
        String key = "slice:" + javaFlags + ":" + codePoint;
        PatternCharSet result = PROBED.get(key);
        if (result == null) {
            String literal = "\\x{" + Integer.toHexString(codePoint) + "}";
            Matcher matcher = Pattern.compile(literal + literal, javaFlags).matcher("");
            String second = new String(Character.toChars(codePoint));
            PatternCharSet.Builder builder = PatternCharSet.builder();
            builder.add(codePoint);
            for (int cp : cased()) {
                if (cp != codePoint && matcher.reset(new String(Character.toChars(cp)) + second).matches()) {
                    builder.add(cp);
                }
            }
            result = builder.build();
            PROBED.put(key, result);
        }
        return result;
    }

    /**
     * @return for each element of a sequence, true if it is a literal in a run of two or more literals.
     */
    static boolean[] literalRuns(List<PatternNode> elements) {
        boolean[] result = new boolean[elements.size()];
        for (int i = 0; i < result.length; i++) {
            result[i] = elements.get(i) instanceof PatternNode.Literal
                    && ((i > 0 && elements.get(i - 1) instanceof PatternNode.Literal)
                            || (i + 1 < result.length && elements.get(i + 1) instanceof PatternNode.Literal));
        }
        return result;
    }

    private static PatternCharSet foldRange(int low, int high, int flags, boolean asRange) {
        String regex = low == high && !asRange
                ? "\\x{" + Integer.toHexString(low) + "}"
                : "[\\x{" + Integer.toHexString(low) + "}-\\x{" + Integer.toHexString(high) + "}]";
        String key = "fold:" + flags + ":" + regex;
        PatternCharSet result = PROBED.get(key);
        if (result == null) {
            Matcher matcher = Pattern.compile(regex, flags).matcher("");
            PatternCharSet.Builder builder = PatternCharSet.builder();
            for (int cp : cased()) {
                if ((cp < low || cp > high) && matcher.reset(new String(Character.toChars(cp))).matches()) {
                    builder.add(cp);
                }
            }
            result = builder.build();
            PROBED.put(key, result);
        }
        return result;
    }

    /**
     * @return the code points that have a case mapping, and the code points they map to, which are the only ones that
     *   can match a different code point when case is ignored. For example U+00DF has no mapping of its own, but it is
     *   the lowercase of U+1E9E.
     */
    private static int[] cased() {
        int[] result = cased;
        if (result == null) {
            BitSet all = new BitSet();
            for (int cp = PatternCharSet.MIN; cp <= PatternCharSet.MAX; cp++) {
                int upper = Character.toUpperCase(cp);
                int lower = Character.toLowerCase(cp);
                if (upper != cp || lower != cp) {
                    all.set(cp);
                    all.set(upper);
                    all.set(lower);
                    all.set(Character.toLowerCase(upper));
                    all.set(Character.toUpperCase(lower));
                }
            }
            result = all.stream().toArray();
            cased = result;
        }
        return result;
    }

    /**
     * Gets the code points matched by a literal that is in a run of literals, see
     * {@link PatternCharSets#literalRuns(List)}.
     */
    static PatternCharSet literalInRun(PatternNode.Literal literal) {
        toJavaFlags(literal.getFlags());
        return foldInRunIfNeeded(literal.getCodePoint(), literal.getFlags());
    }

    /**
     * Gets the code points matched by a node that matches one code point.
     */
    static PatternCharSet charSet(PatternNode node) {
        Set<PatternFlag> flags = node.getFlags();
        // Fails for the flags that are not supported.
        toJavaFlags(flags);
        if (node instanceof PatternNode.Literal) {
            return foldCaseIfNeeded(PatternCharSet.of(((PatternNode.Literal) node).getCodePoint()),
                    flags);
        } else if (node instanceof PatternNode.ClassRange) {
            PatternNode.ClassRange range = (PatternNode.ClassRange) node;
            return foldCaseIfNeeded(PatternCharSet.of(range.getLow(), range.getHigh()), flags, true);
        } else if (node instanceof PatternNode.Dot) {
            return probe(".", node);
        } else if (node instanceof PatternNode.PredefinedClass) {
            PatternNode.PredefinedClass predefined = (PatternNode.PredefinedClass) node;
            return probe("\\" + predefined.getKind().getEscape(), node);
        } else if (node instanceof PatternNode.Property) {
            PatternNode.Property property = (PatternNode.Property) node;
            return probe((property.isNegated() ? "\\P{" : "\\p{") + property.getName() + "}", node);
        } else if (node instanceof PatternNode.CharClass) {
            return charClass((PatternNode.CharClass) node);
        }
        throw new PatternAnalysisException("This node does not match one code point: " + node, node);
    }

    private static PatternCharSet probe(String regex, PatternNode node) {
        Set<PatternFlag> flags = node.getFlags();
        // The UNICODE_CHARACTER_CLASS flag of Pattern.compile turns UNICODE_CASE on too, as (?U) does, so a node
        // under (?U)(?-u) needs the (?-u).
        boolean noUnicodeCase = flags.contains(PatternFlag.UNICODE_CHARACTER_CLASS)
                && !flags.contains(PatternFlag.UNICODE_CASE);
        try {
            return probe(noUnicodeCase ? "(?-u)" + regex : regex, toJavaFlags(flags));
        } catch (PatternSyntaxException e) {
            // The parser does not validate property names.
            throw new PatternAnalysisException("The JDK rejects " + regex + ": " + e.getDescription(), node);
        }
    }

    /**
     * Computes the set of a class like the JDK does, including for empty operands of {@code &&}.
     *
     * <p>An empty left operand, as in {@code [&&a]}, is ignored. An empty right operand, as in {@code [a-c\d&&]},
     * intersects with the last item that the JDK parsed before the {@code &&}: the last item of the previous operand,
     * or the whole previous operand when it is a right operand made of nested classes, as in {@code [a&&[b]&&]}.
     * When that last item is a char that the JDK keeps in its shared bit set (see {@link #isBitSetLiteral}), Java 8
     * intersects with every such char of the class, while Java 9 and later fail. So {@code [ab&&]} is {@code [ab]},
     * and {@code [\da&&]} is not analyzed.
     */
    private static PatternCharSet charClass(PatternNode.CharClass node) {
        PatternCharSet result = null;
        PatternCharSet last = null;
        List<PatternNode.ClassOperand> operands = node.getOperands();
        for (int i = 0; i < operands.size(); i++) {
            List<PatternNode> items = operands.get(i).getItems();
            if (items.isEmpty()) {
                if (result != null) {
                    if (last == null) {
                        throw new PatternAnalysisException("Java versions disagree on the meaning of this class",
                                node);
                    }
                    result = result.intersection(last);
                }
                continue;
            }
            // One builder sorts the ranges once, which unions one item at a time did for each item.
            PatternCharSet.Builder builder = PatternCharSet.builder();
            // Kept for an empty operand that follows, so nested classes are not computed again (which took time
            // exponential in the nesting depth).
            PatternCharSet itemSet = null;
            for (PatternNode item : items) {
                itemSet = charSet(item);
                builder.add(itemSet);
            }
            PatternCharSet union = builder.build();
            result = result == null ? union : result.intersection(union);
            last = lastItem(items, i > 0, union, itemSet);
        }
        if (result == null) {
            throw new PatternAnalysisException("A character class needs at least one item", node);
        }
        // The negation applies to the whole class, like Java 9 and later and unlike Java 8 when a class has nested
        // classes or intersections.
        return node.isNegated() ? result.complement() : result;
    }

    /**
     * @return the set that an empty right operand after these items intersects with, or null if the JDK versions
     *   disagree.
     */
    private static PatternCharSet lastItem(
            List<PatternNode> items,
            boolean rightOperand,
            PatternCharSet union,
            PatternCharSet lastSet
    ) {
        boolean allBitSet = true;
        boolean allNested = true;
        for (PatternNode item : items) {
            allBitSet = allBitSet && isBitSetLiteral(item);
            allNested = allNested && item instanceof PatternNode.CharClass;
        }
        if ((rightOperand && allNested) || allBitSet) {
            return union;
        }
        PatternNode item = items.get(items.size() - 1);
        return isBitSetLiteral(item) ? null : lastSet;
    }

    /**
     * Tells if the JDK keeps a class item in the bit set that it shares between the single chars of a class: a
     * literal below U+0100, except the chars that have case mappings outside of that range under {@code (?iu)}
     * (see {@code Pattern.bitsOrSingle}). The JDK reads that bit set when the class is complete, so a reference to
     * one of these chars also covers the ones that come after it in the class.
     */
    static boolean isBitSetLiteral(PatternNode item) {
        if (!(item instanceof PatternNode.Literal)) {
            return false;
        }
        int cp = ((PatternNode.Literal) item).getCodePoint();
        if (cp >= 256) {
            return false;
        }
        Set<PatternFlag> flags = item.getFlags();
        if (!flags.contains(PatternFlag.CASE_INSENSITIVE) || !flags.contains(PatternFlag.UNICODE_CASE)) {
            return true;
        }
        switch (cp) {
            case 0xff:
            case 0xb5:
            case 'I':
            case 'i':
            case 'S':
            case 's':
            case 'K':
            case 'k':
            case 0xc5:
            case 0xe5:
                return false;
            default:
                return true;
        }
    }
}
