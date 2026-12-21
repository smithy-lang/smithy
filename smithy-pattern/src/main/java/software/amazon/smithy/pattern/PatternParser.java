/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.EnumSet;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Parses patterns written with the syntax accepted by {@link java.util.regex.Pattern#compile(String)} on Java 8.
 *
 * <p>The parser follows the structure of the JDK's own parser so that it accepts the same patterns, including
 * its quirks (for example a quantifier at the start of a sequence like {@code {2}}, or {@code ]} as the first char
 * of a class). It does not validate things that only matter when matching, like the names of {@code \p{...}}
 * classes or whether look-behinds have a bounded length. Patterns used in the {@code @pattern} trait are already
 * compiled by the JDK, so those errors are reported elsewhere.
 *
 * <p>Before parsing, {@code \Q...\E} quoting is removed like the JDK does, by escaping the quoted chars:
 *
 * <pre>{@code
 * Quoted = %x5C "Q" *CHAR (%x5C "E" / EOF)
 * }</pre>
 *
 * <p>The grammar of each production is documented on the method that parses it. It is written in ABNF, like the
 * Smithy IDL grammar, with the JDK specific quirks described in prose.
 *
 * <p>This is a parser for analysis. It does not provide a matching engine.
 */
@SmithyUnstableApi
public final class PatternParser {

    // The most groups and classes that a pattern can nest in one another.
    static final int MAX_NESTING = 200;

    private final String source;
    private final int[] codePoints;
    private final int[] offsets;
    private final int length;
    private final EnumSet<PatternFlag> flags = EnumSet.noneOf(PatternFlag.class);
    private final Set<String> groupNames = new HashSet<>();
    private final Map<PatternFeature, Integer> features = new LinkedHashMap<>();
    private int cursor;
    private int nesting;
    private int groupCount = 1;

    private PatternParser(String source) {
        this.source = source;
        int[] rawCodePoints = new int[source.length()];
        int[] rawOffsets = new int[source.length() + 1];
        int count = 0;
        for (int i = 0; i < source.length();) {
            int cp = source.codePointAt(i);
            rawCodePoints[count] = cp;
            rawOffsets[count] = i;
            count++;
            i += Character.charCount(cp);
        }
        rawOffsets[count] = source.length();

        // Like the JDK, remove \Q...\E quoting before parsing so a quantifier after a quote applies to the last char.
        int quote = findQuote(rawCodePoints, count);
        if (quote < 0) {
            this.codePoints = rawCodePoints;
            this.offsets = rawOffsets;
            this.length = count;
        } else {
            features.put(PatternFeature.QUOTING, rawOffsets[quote]);
            int[] outCodePoints = new int[quote + 3 * (count - quote) + 2];
            int[] outOffsets = new int[outCodePoints.length + 1];
            int out = 0;
            for (int i = 0; i < quote; i++) {
                outCodePoints[out] = rawCodePoints[i];
                outOffsets[out++] = rawOffsets[i];
            }
            boolean inQuote = true;
            boolean beginQuote = true;
            int i = quote + 2;
            while (i < count) {
                int c = rawCodePoints[i];
                int co = rawOffsets[i];
                i++;
                if (c >= 128 || isAlpha(c)) {
                    outCodePoints[out] = c;
                    outOffsets[out++] = co;
                } else if (isDigit(c)) {
                    if (beginQuote) {
                        // Do not let the digit combine with a preceding escape.
                        outCodePoints[out] = '\\';
                        outOffsets[out++] = co;
                        outCodePoints[out] = 'x';
                        outOffsets[out++] = co;
                        outCodePoints[out] = '3';
                        outOffsets[out++] = co;
                    }
                    outCodePoints[out] = c;
                    outOffsets[out++] = co;
                } else if (c != '\\') {
                    if (inQuote) {
                        outCodePoints[out] = '\\';
                        outOffsets[out++] = co;
                    }
                    outCodePoints[out] = c;
                    outOffsets[out++] = co;
                } else if (inQuote) {
                    if (i < count && rawCodePoints[i] == 'E') {
                        i++;
                        inQuote = false;
                    } else {
                        outCodePoints[out] = '\\';
                        outOffsets[out++] = co;
                        outCodePoints[out] = '\\';
                        outOffsets[out++] = co;
                    }
                } else {
                    if (i < count && rawCodePoints[i] == 'Q') {
                        i++;
                        inQuote = true;
                        beginQuote = true;
                        continue;
                    } else {
                        outCodePoints[out] = c;
                        outOffsets[out++] = co;
                        if (i != count) {
                            outCodePoints[out] = rawCodePoints[i];
                            outOffsets[out++] = rawOffsets[i];
                            i++;
                        }
                    }
                }
                beginQuote = false;
            }
            outOffsets[out] = source.length();
            this.codePoints = outCodePoints;
            this.offsets = outOffsets;
            this.length = out;
        }
    }

    private static int findQuote(int[] cps, int count) {
        int i = 0;
        while (i < count - 1) {
            if (cps[i] != '\\') {
                i += 1;
            } else if (cps[i + 1] != 'Q') {
                i += 2;
            } else {
                return i;
            }
        }
        return -1;
    }

    /**
     * Parses a pattern.
     *
     * <p>Groups and classes can be nested at most 200 deep, so that the code that walks the tree
     * recursively, like {@link PatternWriter}, {@code equals} and {@code hashCode}, does not run out of stack. The JDK
     * accepts deeper patterns.
     *
     * @param pattern Pattern to parse.
     * @return the parsed pattern.
     * @throws PatternParseException if the pattern is not valid, or is nested too deeply.
     */
    public static ParsedPattern parse(String pattern) {
        try {
            return new PatternParser(pattern).parseRoot();
        } catch (StackOverflowError e) {
            throw new PatternParseException("Pattern is nested too deeply", pattern, -1);
        }
    }

    /**
     * Counts one more group or class nested in the current ones.
     */
    private void enter(int start) {
        if (++nesting > MAX_NESTING) {
            throw new PatternParseException("Pattern is nested too deeply: more than " + MAX_NESTING
                    + " groups and classes are nested", source, offset(start));
        }
    }

    /**
     * Parses the whole pattern.
     *
     * <p>Grammar (ABNF, RFC 5234 and RFC 7405). Productions are listed on the method that parses them. Any
     * code point that is not specified otherwise stands for itself. In {@code COMMENTS} mode, whitespace and
     * {@code #} comments are skipped between any two tokens, including inside character classes.
     *
     * <pre>{@code
     * Pattern = Disjunction
     * }</pre>
     */
    private ParsedPattern parseRoot() {
        PatternNode root = expr();
        if (cursor != length) {
            if (peek() == ')') {
                throw error("Unmatched closing ')'");
            } else {
                throw error("Unexpected character '" + new String(Character.toChars(Math.max(peek(), 0))) + "'");
            }
        }
        return new ParsedPattern(source, root, new PatternFeatures(features));
    }

    // ---- Cursor handling. These mirror the JDK so that comments mode skips whitespace in the same places. ----

    private int at(int index) {
        return index >= 0 && index < length ? codePoints[index] : -1;
    }

    private int offset(int index) {
        if (index <= 0) {
            return 0;
        }
        return index >= length ? source.length() : offsets[index];
    }

    private boolean has(PatternFlag flag) {
        return flags.contains(flag);
    }

    private PatternParseException error(String message) {
        return new PatternParseException(message, source, offset(cursor - 1));
    }

    private void feature(PatternFeature feature, int cursorIndex) {
        if (!features.containsKey(feature)) {
            features.put(feature, offset(cursorIndex));
        }
    }

    private static boolean isSpace(int ch) {
        return ch == ' ' || (ch >= 9 && ch <= 13);
    }

    private static boolean isDigit(int ch) {
        return ch >= '0' && ch <= '9';
    }

    private static boolean isAlpha(int ch) {
        return (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z');
    }

    private static boolean isHex(int ch) {
        return isDigit(ch) || (ch >= 'a' && ch <= 'f') || (ch >= 'A' && ch <= 'F');
    }

    private static int hexValue(int ch) {
        return Character.digit(ch, 16);
    }

    private boolean isLineSeparator(int ch) {
        if (has(PatternFlag.UNIX_LINES)) {
            return ch == '\n';
        }
        return ch == '\n' || ch == '\r' || (ch | 1) == '\u2029' || ch == '\u0085';
    }

    private int peekPastLine() {
        int ch = at(++cursor);
        while (ch != -1 && ch != 0 && !isLineSeparator(ch)) {
            ch = at(++cursor);
        }
        return ch;
    }

    private int peekPastWhitespace(int initial) {
        int ch = initial;
        while (isSpace(ch) || ch == '#') {
            while (isSpace(ch)) {
                ch = at(++cursor);
            }
            if (ch == '#') {
                ch = peekPastLine();
            }
        }
        return ch;
    }

    private int parsePastLine() {
        int ch = at(cursor++);
        while (ch != -1 && ch != 0 && !isLineSeparator(ch)) {
            ch = at(cursor++);
        }
        return ch;
    }

    private int parsePastWhitespace(int initial) {
        int ch = initial;
        while (isSpace(ch) || ch == '#') {
            while (isSpace(ch)) {
                ch = at(cursor++);
            }
            if (ch == '#') {
                ch = parsePastLine();
            }
        }
        return ch;
    }

    private int peek() {
        int ch = at(cursor);
        return has(PatternFlag.COMMENTS) ? peekPastWhitespace(ch) : ch;
    }

    private int read() {
        int ch = at(cursor++);
        return has(PatternFlag.COMMENTS) ? parsePastWhitespace(ch) : ch;
    }

    private int next() {
        int ch = at(++cursor);
        return has(PatternFlag.COMMENTS) ? peekPastWhitespace(ch) : ch;
    }

    private int skip() {
        int i = cursor;
        int ch = at(i + 1);
        cursor = i + 2;
        return ch;
    }

    private void unread() {
        cursor--;
    }

    private void accept(int expected, String message) {
        int actual = at(cursor++);
        if (has(PatternFlag.COMMENTS)) {
            actual = parsePastWhitespace(actual);
        }
        if (expected != actual) {
            throw error(message);
        }
    }

    // ---- Grammar ----

    /**
     * Parses alternatives separated by {@code |}.
     *
     * <pre>{@code
     * Disjunction = Alternative *("|" Alternative)
     * }</pre>
     */
    private PatternNode expr() {
        int startCursor = cursor;
        Set<PatternFlag> startFlags = EnumSet.copyOf(flagsOrNone());
        List<PatternNode> alternatives = new ArrayList<>();
        for (;;) {
            alternatives.add(sequence());
            if (peek() != '|') {
                break;
            }
            next();
        }
        if (alternatives.size() == 1) {
            return alternatives.get(0);
        }
        return new PatternNode.Alternation(alternatives, startFlags, offset(startCursor), offset(cursor));
    }

    private Set<PatternFlag> flagsOrNone() {
        return flags.isEmpty() ? EnumSet.noneOf(PatternFlag.class) : flags;
    }

    /**
     * Parses a (possibly empty) sequence of terms, stopping at {@code |}, {@code )} or the end of the input.
     *
     * <pre>{@code
     * Alternative = *Term
     * Term        = Atom [Quantifier]
     * Atom        = Group
     *             / CharClass
     *             / Escape
     *             / "^" / "$" / "."
     *             / PatternCharacter
     *             / ""                   ; before a counted quantifier at the start of a sequence, see below
     * }</pre>
     *
     * <p>A quantifier cannot follow a {@code FlagGroup}, which is not a node: it changes the flags of the nodes
     * that follow it. A counted quantifier ({@code {n}}) with nothing before it is accepted by the JDK and
     * quantifies the empty string, which is why {@code ""} is an atom. A bare {@code ?}, {@code *} or {@code +}
     * with nothing before it is an error.
     */
    private PatternNode sequence() {
        int startCursor = cursor;
        Set<PatternFlag> startFlags = EnumSet.copyOf(flagsOrNone());
        List<PatternNode> elements = new ArrayList<>();
        // For each flag group between two elements: the index of the element after it, and its offsets.
        List<int[]> flagGroups = null;

        for (;;) {
            int ch = peek();
            if (ch == '|' || ch == ')' || ch == -1) {
                break;
            }
            if (ch == '(') {
                // Groups apply their own quantifier. A flag group is not a node.
                int groupStart = cursor;
                PatternNode group = group();
                if (group != null) {
                    elements.add(group);
                } else if (!elements.isEmpty()) {
                    if (flagGroups == null) {
                        flagGroups = new ArrayList<>();
                    }
                    flagGroups.add(new int[] {elements.size(), groupStart, cursor});
                }
                continue;
            }
            if (ch == '?' || ch == '*' || ch == '+') {
                next();
                throw error("Dangling meta character '" + (char) ch + "'");
            }
            int nodeStart = cursor;
            elements.add(closure(atom(ch, nodeStart), nodeStart));
        }
        if (flagGroups != null) {
            separateLiteralRuns(elements, flagGroups);
        }

        if (elements.size() == 1) {
            return elements.get(0);
        }
        return new PatternNode.Sequence(elements, startFlags, offset(startCursor), offset(cursor));
    }

    /**
     * The JDK compiles a run of literals to one node that folds case differently from a single literal (see
     * {@link PatternCharSets#literalRuns(List)}), and a flag group ends the run. Flag groups are not nodes, so an
     * empty non-capturing group takes the place of one that leaves on its own a literal that folds differently in a
     * run, which is only U+00DF under {@code (?iu)} in the JDKs checked (8 to 25).
     * For example {@code (?iu)a(?iu)\xdf} becomes {@code (?iu)a(?:)\xdf}, where U+00DF does not match U+1E9E.
     */
    private void separateLiteralRuns(List<PatternNode> elements, List<int[]> flagGroups) {
        Set<Integer> boundaries = new HashSet<>();
        for (int[] flagGroup : flagGroups) {
            boundaries.add(flagGroup[0]);
        }
        for (int g = flagGroups.size() - 1; g >= 0; g--) {
            int[] flagGroup = flagGroups.get(g);
            int right = flagGroup[0];
            int left = right - 1;
            if (right >= elements.size()
                    || !(elements.get(left) instanceof PatternNode.Literal)
                    || !(elements.get(right) instanceof PatternNode.Literal)) {
                continue;
            }
            boolean leftAlone = left == 0
                    || boundaries.contains(left)
                    || !(elements.get(left - 1) instanceof PatternNode.Literal);
            boolean rightAlone = right + 1 == elements.size()
                    || boundaries.contains(right + 1)
                    || !(elements.get(right + 1) instanceof PatternNode.Literal);
            if ((leftAlone && foldsDifferentlyInARun(elements.get(left)))
                    || (rightAlone && foldsDifferentlyInARun(elements.get(right)))) {
                Set<PatternFlag> groupFlags = elements.get(right).getFlags();
                PatternNode empty = new PatternNode.Sequence(new ArrayList<PatternNode>(),
                        groupFlags,
                        offset(flagGroup[2]),
                        offset(flagGroup[2]));
                elements.add(right,
                        new PatternNode.Group(PatternNode.Group.Kind.NON_CAPTURING,
                                null,
                                empty,
                                groupFlags,
                                offset(flagGroup[1]),
                                offset(flagGroup[2])));
            }
        }
    }

    private static boolean foldsDifferentlyInARun(PatternNode node) {
        PatternNode.Literal literal = (PatternNode.Literal) node;
        Set<PatternFlag> literalFlags = literal.getFlags();
        if (!literalFlags.contains(PatternFlag.CASE_INSENSITIVE)) {
            return false;
        }
        int cp = literal.getCodePoint();
        return !PatternCharSets.foldInRunIfNeeded(cp, literalFlags)
                .equals(PatternCharSets.foldCaseIfNeeded(PatternCharSet.of(cp), literalFlags));
    }

    /**
     * Parses an atom other than a group. The caller dispatches {@code (} to {@link #group()}.
     *
     * <pre>{@code
     * PatternCharacter = %x00-10FFFF       ; except %x5C "|" ")" "?" "*" "+" "(" "[" "^" "$" "." and %x7B
     * }</pre>
     *
     * <p>The closing brackets ({@code ]} and the closing curly brace) are ordinary characters outside of a
     * class. An opening curly brace is parsed as the empty atom of a counted quantifier, so an opening curly brace
     * that does not start a valid quantifier is rejected by {@link #closure(PatternNode, int)}.
     */
    private PatternNode atom(int ch, int nodeStart) {
        switch (ch) {
            case '[':
                return charClass(false, false);
            case '\\':
                return escape(false, false);
            case '^':
                next();
                return new PatternNode.Anchor(PatternNode.Anchor.Kind.LINE_START,
                        flags,
                        offset(nodeStart),
                        offset(cursor));
            case '$':
                next();
                return new PatternNode.Anchor(PatternNode.Anchor.Kind.LINE_END,
                        flags,
                        offset(nodeStart),
                        offset(cursor));
            case '.':
                next();
                return new PatternNode.Dot(flags, offset(nodeStart), offset(cursor));
            case '{':
                // The JDK parses a quantifier at the start of a sequence as a quantifier of nothing.
                return new PatternNode.Sequence(new ArrayList<PatternNode>(),
                        flags,
                        offset(nodeStart),
                        offset(nodeStart));
            default:
                return literal();
        }
    }

    private PatternNode.Literal literal() {
        int start = cursor;
        int cp = at(cursor);
        next();
        return new PatternNode.Literal(cp, flags, offset(start), offset(start + 1));
    }

    /**
     * Parses an optional quantifier and applies it to {@code node}.
     *
     * <pre>{@code
     * Quantifier     = QuantifierBase [Mode]
     * Mode           = "?"                 ; lazy
     *                / "+"                 ; possessive
     * QuantifierBase = "?" / "*" / "+"
     *                / "{" 1*DIGIT ["," *DIGIT] "}"
     * DIGIT          = %x30-39
     * }</pre>
     *
     * <p>The counts are {@code int}s and the minimum cannot be greater than the maximum. {@code {n,}} has no
     * maximum. A quantifier that is immediately followed by another quantifier character is an error, except
     * for the {@code Mode} suffix.
     */
    private PatternNode closure(PatternNode node, int nodeStart) {
        int ch = peek();
        int min;
        int max;
        PatternNode.Repeat.Mode mode;
        switch (ch) {
            case '?':
            case '*':
            case '+':
                min = ch == '+' ? 1 : 0;
                max = ch == '?' ? 1 : PatternNode.Repeat.UNBOUNDED;
                ch = next();
                if (ch == '?') {
                    next();
                    mode = PatternNode.Repeat.Mode.LAZY;
                } else if (ch == '+') {
                    next();
                    mode = PatternNode.Repeat.Mode.POSSESSIVE;
                } else {
                    mode = PatternNode.Repeat.Mode.GREEDY;
                }
                break;
            case '{':
                ch = at(cursor + 1);
                if (!isDigit(ch)) {
                    throw error("Illegal repetition");
                }
                skip();
                int cmin = 0;
                do {
                    cmin = cmin * 10 + (ch - '0');
                } while (isDigit(ch = read()));
                int cmax = cmin;
                if (ch == ',') {
                    ch = read();
                    cmax = Integer.MAX_VALUE;
                    if (ch != '}') {
                        cmax = 0;
                        while (isDigit(ch)) {
                            cmax = cmax * 10 + (ch - '0');
                            ch = read();
                        }
                    }
                }
                if (ch != '}') {
                    throw error("Unclosed counted closure");
                }
                if (((cmin) | (cmax) | (cmax - cmin)) < 0) {
                    throw error("Illegal repetition range");
                }
                min = cmin;
                max = cmax == Integer.MAX_VALUE ? PatternNode.Repeat.UNBOUNDED : cmax;
                ch = peek();
                if (ch == '?') {
                    next();
                    mode = PatternNode.Repeat.Mode.LAZY;
                } else if (ch == '+') {
                    next();
                    mode = PatternNode.Repeat.Mode.POSSESSIVE;
                } else {
                    mode = PatternNode.Repeat.Mode.GREEDY;
                }
                break;
            default:
                return node;
        }
        if (mode == PatternNode.Repeat.Mode.LAZY) {} else if (mode == PatternNode.Repeat.Mode.POSSESSIVE) {
            feature(PatternFeature.POSSESSIVE_QUANTIFIER, nodeStart);
        }
        if (node instanceof PatternNode.Sequence && ((PatternNode.Sequence) node).getElements().isEmpty()) {
            feature(PatternFeature.QUANTIFIED_EMPTY, nodeStart);
        }
        return new PatternNode.Repeat(node, min, max, mode, flags, offset(nodeStart), offset(cursor));
    }

    /**
     * Parses a group, including its quantifier. Flags changed inside of a group are restored when the
     * group ends. Returns null for a flag group, which has no node.
     *
     * <pre>{@code
     * Group      = "(" Disjunction ")"                   ; capturing
     *            / "(?:" Disjunction ")"                 ; non-capturing
     *            / "(?" Flags ":" Disjunction ")"        ; non-capturing with flags
     *            / "(?<" GroupName ">" Disjunction ")"   ; named capturing
     *            / "(?>" Disjunction ")"                 ; atomic
     *            / "(?=" Disjunction ")"                 ; lookahead
     *            / "(?!" Disjunction ")"                 ; negative lookahead
     *            / "(?<=" Disjunction ")"                ; lookbehind
     *            / "(?<!" Disjunction ")"                ; negative lookbehind
     * FlagGroup  = "(?" Flags ")"                        ; flags change until the end of the enclosing group
     * }</pre>
     *
     * <p>Group names must be unique. The JDK also requires a lookbehind to have a bounded length. That is not
     * checked here.
     */
    private PatternNode group() {
        int groupStart = cursor;
        EnumSet<PatternFlag> saved = EnumSet.copyOf(flagsOrNone());
        Set<PatternFlag> openFlags = saved;
        PatternNode.Group.Kind kind;
        String name = null;

        int ch = next();
        if (ch == '?') {
            ch = skip();
            switch (ch) {
                case ':':
                    kind = PatternNode.Group.Kind.NON_CAPTURING;
                    break;
                case '=':
                    kind = PatternNode.Group.Kind.LOOKAHEAD;
                    feature(PatternFeature.LOOKAHEAD, groupStart);
                    break;
                case '!':
                    kind = PatternNode.Group.Kind.NEGATIVE_LOOKAHEAD;
                    feature(PatternFeature.NEGATIVE_LOOKAHEAD, groupStart);
                    break;
                case '>':
                    kind = PatternNode.Group.Kind.ATOMIC;
                    feature(PatternFeature.ATOMIC_GROUP, groupStart);
                    break;
                case '<':
                    ch = read();
                    if (ch != '=' && ch != '!') {
                        name = groupName(ch);
                        if (!groupNames.add(name)) {
                            throw error("Named capturing group <" + name + "> is already defined");
                        }
                        groupCount++;
                        kind = PatternNode.Group.Kind.NAMED_CAPTURING;
                    } else if (ch == '=') {
                        kind = PatternNode.Group.Kind.LOOKBEHIND;
                        feature(PatternFeature.LOOKBEHIND, groupStart);
                    } else {
                        kind = PatternNode.Group.Kind.NEGATIVE_LOOKBEHIND;
                        feature(PatternFeature.NEGATIVE_LOOKBEHIND, groupStart);
                    }
                    break;
                case '$':
                case '@':
                    throw error("Unknown group type");
                default:
                    unread();
                    flagExpression();
                    ch = read();
                    feature(PatternFeature.INLINE_FLAGS, groupStart);
                    if (ch == ')') {
                        // Flags changed for the rest of the enclosing group. No quantifier is allowed.
                        return null;
                    }
                    if (ch != ':') {
                        throw error("Unknown inline modifier");
                    }
                    kind = PatternNode.Group.Kind.NON_CAPTURING;
                    break;
            }
        } else {
            kind = PatternNode.Group.Kind.CAPTURING;
            groupCount++;
        }

        enter(groupStart);
        PatternNode body = expr();
        nesting--;
        accept(')', "Unclosed group");
        flags.clear();
        flags.addAll(saved);
        PatternNode.Group group = new PatternNode.Group(kind,
                name,
                body,
                openFlags,
                offset(groupStart),
                offset(cursor));
        return closure(group, groupStart);
    }

    /**
     * Parses a group name. The cursor is after the first char, which is {@code first}, and the
     * closing {@code >} is consumed.
     *
     * <pre>{@code
     * GroupName = ALPHA *(ALPHA / DIGIT)
     * ALPHA     = %x41-5A / %x61-7A           ; ASCII letters only
     * }</pre>
     */
    private String groupName(int first) {
        int ch = first;
        if (!isAlpha(ch)) {
            throw error("capturing group name does not start with a Latin letter");
        }
        StringBuilder name = new StringBuilder();
        do {
            name.append((char) ch);
            ch = read();
        } while (isAlpha(ch) || isDigit(ch));
        if (ch != '>') {
            throw error("named capturing group is missing trailing '>'");
        }
        return name.toString();
    }

    /**
     * Parses the flags of an inline flag expression, applying them to the current flags.
     *
     * <pre>{@code
     * Flags    = *FlagChar ["-" *FlagChar]
     * FlagChar = %s"i"      ; CASE_INSENSITIVE
     *          / %s"d"      ; UNIX_LINES
     *          / %s"m"      ; MULTILINE
     *          / %s"s"      ; DOTALL
     *          / %s"u"      ; UNICODE_CASE
     *          / %s"c"      ; CANON_EQ
     *          / %s"x"      ; COMMENTS
     *          / %s"U"      ; UNICODE_CHARACTER_CLASS, also turns on UNICODE_CASE
     * }</pre>
     *
     * <p>The JDK 8 cannot turn {@code U} off, so it is not accepted after the {@code -}.
     */
    private void flagExpression() {
        int ch = peek();
        for (;;) {
            PatternFlag flag = PatternFlag.fromChar(ch);
            if (flag != null) {
                flags.add(flag);
                if (flag == PatternFlag.UNICODE_CHARACTER_CLASS) {
                    flags.add(PatternFlag.UNICODE_CASE);
                }
                ch = next();
            } else if (ch == '-') {
                ch = next();
                for (;;) {
                    flag = PatternFlag.fromChar(ch);
                    // The JDK 8 cannot turn off UNICODE_CHARACTER_CLASS, it leaves it unconsumed and the caller
                    // reports an unknown modifier.
                    if (flag == null || flag == PatternFlag.UNICODE_CHARACTER_CLASS) {
                        return;
                    }
                    flags.remove(flag);
                    ch = next();
                }
            } else {
                return;
            }
        }
    }

    // ---- Escapes ----

    private PatternNode.Literal literalAt(int cp, int start) {
        return new PatternNode.Literal(cp, flags, offset(start), offset(cursor));
    }

    private PatternNode.Anchor anchor(PatternNode.Anchor.Kind kind, int start) {
        return new PatternNode.Anchor(kind, flags, offset(start), offset(cursor));
    }

    private PatternNode.PredefinedClass predefined(PatternNode.PredefinedClass.Kind kind, int start) {
        return new PatternNode.PredefinedClass(kind, flags, offset(start), offset(cursor));
    }

    /**
     * Parses an escape. The cursor is at the backslash.
     *
     * <pre>{@code
     * Escape          = %x5C (PredefinedClass / Property / Anchor / LineBreak / Backreference
     *                       / NamedBackreference / CharacterEscape / IdentityEscape)
     * PredefinedClass = "d" / "D" / "s" / "S" / "w" / "W"
     *                 / "h" / "H" / "v" / "V"
     * Anchor          = "b" / "B" / "A" / "G" / "Z" / "z"
     * LineBreak       = "R"
     * CharacterEscape = "t" / "n" / "r" / "f" / "a" / "e"
     *                 / "c" CHAR                        ; value is CHAR XOR 64
     *                 / "0" Octal
     *                 / "x" 2HEXDIG
     *                 / "x{" 1*HEXDIG "}"               ; at most 10FFFF
     *                 / "u" 4HEXDIG
     * IdentityEscape  = %x00-10FFFF                    ; except ALPHA and DIGIT, stands for itself
     * }</pre>
     *
     * <p>The JDK 8 treats {@code \v} as a vertical tab character instead of a class when it is in a character
     * class and is followed by {@code -} or is the end of a range.
     *
     * <p>Backreferences and properties are described in {@link #numberedReference(int, int)},
     * {@link #namedReference(int)} and {@link #property(boolean, int)}. Inside of a character class
     * {@code Anchor}, {@code LineBreak} and {@code Backreference} are errors. Any other ASCII letter after the
     * backslash is an error.
     */
    private PatternNode escape(boolean inClass, boolean isRange) {
        int start = cursor;
        int ch = skip();
        switch (ch) {
            case '0':
                feature(PatternFeature.OCTAL_ESCAPE, start);
                return literalAt(octal(), start);
            case '1':
            case '2':
            case '3':
            case '4':
            case '5':
            case '6':
            case '7':
            case '8':
            case '9':
                if (inClass) {
                    break;
                }
                return numberedReference(ch, start);
            case 'A':
                if (inClass) {
                    break;
                }
                return anchor(PatternNode.Anchor.Kind.INPUT_START, start);
            case 'B':
                if (inClass) {
                    break;
                }
                return anchor(PatternNode.Anchor.Kind.NOT_WORD_BOUNDARY, start);
            case 'D':
                return predefined(PatternNode.PredefinedClass.Kind.NOT_DIGIT, start);
            case 'G':
                if (inClass) {
                    break;
                }
                feature(PatternFeature.LAST_MATCH_ANCHOR, start);
                return anchor(PatternNode.Anchor.Kind.LAST_MATCH_END, start);
            case 'H':
                return predefined(PatternNode.PredefinedClass.Kind.NOT_HORIZONTAL_SPACE, start);
            case 'P':
            case 'p':
                return property(ch == 'P', start);
            case 'R':
                if (inClass) {
                    break;
                }
                feature(PatternFeature.LINE_BREAK, start);
                return new PatternNode.LineBreak(flags, offset(start), offset(cursor));
            case 'S':
                return predefined(PatternNode.PredefinedClass.Kind.NOT_SPACE, start);
            case 'V':
                return predefined(PatternNode.PredefinedClass.Kind.NOT_VERTICAL_SPACE, start);
            case 'W':
                return predefined(PatternNode.PredefinedClass.Kind.NOT_WORD, start);
            case 'Z':
                if (inClass) {
                    break;
                }
                feature(PatternFeature.INPUT_END_BEFORE_TERMINATOR_ANCHOR, start);
                return anchor(PatternNode.Anchor.Kind.INPUT_END_BEFORE_TERMINATOR, start);
            case 'a':
                return literalAt(0x07, start);
            case 'b':
                if (inClass) {
                    break;
                }
                return anchor(PatternNode.Anchor.Kind.WORD_BOUNDARY, start);
            case 'c':
                return literalAt(control(), start);
            case 'd':
                return predefined(PatternNode.PredefinedClass.Kind.DIGIT, start);
            case 'e':
                feature(PatternFeature.ESCAPE_ESCAPE, start);
                return literalAt(0x1B, start);
            case 'f':
                return literalAt('\f', start);
            case 'h':
                return predefined(PatternNode.PredefinedClass.Kind.HORIZONTAL_SPACE, start);
            case 'k':
                if (inClass) {
                    break;
                }
                return namedReference(start);
            case 'n':
                return literalAt('\n', start);
            case 'r':
                return literalAt('\r', start);
            case 's':
                return predefined(PatternNode.PredefinedClass.Kind.SPACE, start);
            case 't':
                return literalAt('\t', start);
            case 'u':
                return literalAt(unicode(), start);
            case 'v':
                if (isRange) {
                    // The JDK 8 reads \v as the vertical tab when it is the end of a range or is followed by a "-".
                    return literalAt(0x0B, start);
                }
                return predefined(PatternNode.PredefinedClass.Kind.VERTICAL_SPACE, start);
            case 'w':
                return predefined(PatternNode.PredefinedClass.Kind.WORD, start);
            case 'x':
                return literalAt(hex(start), start);
            case 'z':
                if (inClass) {
                    break;
                }
                return anchor(PatternNode.Anchor.Kind.INPUT_END, start);
            case -1:
                throw error("Unexpected internal error");
            default:
                if (isAlpha(ch)) {
                    break;
                }
                return literalAt(ch, start);
        }
        throw error("Illegal/unsupported escape sequence");
    }

    /**
     * Parses the digits of an octal escape. The cursor is after {@code \0}.
     *
     * <pre>{@code
     * Octal      = OCTALDIGIT
     *            / OCTALDIGIT OCTALDIGIT
     *            / %x30-33 OCTALDIGIT OCTALDIGIT   ; at most 377 octal
     * OCTALDIGIT = %x30-37
     * }</pre>
     */
    private int octal() {
        int n = read();
        if (n >= '0' && n <= '7') {
            int m = read();
            if (m >= '0' && m <= '7') {
                int o = read();
                if ((o >= '0' && o <= '7') && n <= '3') {
                    return (n - '0') * 64 + (m - '0') * 8 + (o - '0');
                }
                unread();
                return (n - '0') * 8 + (m - '0');
            }
            unread();
            return n - '0';
        }
        throw error("Illegal octal escape sequence");
    }

    /**
     * Parses the char of a control escape. The cursor is after {@code \c}.
     *
     * <pre>{@code
     * Control = CHAR                    ; any code point, the value is CHAR XOR 64
     * }</pre>
     */
    private int control() {
        if (cursor < length) {
            int ch = read();
            if (ch == -1) {
                // In comments mode only whitespace and comments were left, and the JDK fails too.
                throw error("Illegal control escape sequence");
            }
            return ch ^ 64;
        }
        throw error("Illegal control escape sequence");
    }

    /**
     * Parses a hexadecimal escape. The cursor is after {@code \x}.
     *
     * <pre>{@code
     * Hex    = 2HEXDIG
     *        / "{" 1*HEXDIG "}"         ; at most 10FFFF
     * HEXDIG = %x30-39 / %x41-46 / %x61-66
     * }</pre>
     */
    private int hex(int start) {
        int n = read();
        if (isHex(n)) {
            int m = read();
            if (isHex(m)) {
                return hexValue(n) * 16 + hexValue(m);
            }
        } else if (n == '{' && isHex(peek())) {
            int ch = 0;
            while (isHex(n = read())) {
                ch = (ch << 4) + hexValue(n);
                if (ch > Character.MAX_CODE_POINT) {
                    throw error("Hexadecimal codepoint is too big");
                }
            }
            if (n != '}') {
                throw error("Unclosed hexadecimal escape sequence");
            }
            return ch;
        }
        throw error("Illegal hexadecimal escape sequence");
    }

    /**
     * Parses four hexadecimal digits.
     *
     * <pre>{@code
     * UnicodeDigits = 4HEXDIG
     * }</pre>
     */
    private int unicodeDigits() {
        int n = 0;
        for (int i = 0; i < 4; i++) {
            int ch = read();
            if (!isHex(ch)) {
                throw error("Illegal Unicode escape sequence");
            }
            n = n * 16 + hexValue(ch);
        }
        return n;
    }

    /**
     * Parses a unicode escape. The cursor is after the {@code u} of a unicode escape. A high surrogate followed
     * by an escaped low surrogate is combined into one code point.
     *
     * <pre>{@code
     * Unicode = UnicodeDigits
     *         / UnicodeDigits %x5C "u" UnicodeDigits   ; high surrogate, then low surrogate
     * }</pre>
     */
    private int unicode() {
        int n = unicodeDigits();
        if (Character.isHighSurrogate((char) n)) {
            int saved = cursor;
            if (read() == '\\' && read() == 'u') {
                int n2 = unicodeDigits();
                if (Character.isLowSurrogate((char) n2)) {
                    return Character.toCodePoint((char) n, (char) n2);
                }
            }
            cursor = saved;
        }
        return n;
    }

    /**
     * Parses a numbered backreference. The cursor is after the first digit. Additional digits are only
     * part of the number while the result is the number of an existing group.
     *
     * <pre>{@code
     * Backreference = %x5C NONZERODIGIT *DIGIT
     * NONZERODIGIT  = %x31-39
     * }</pre>
     */
    private PatternNode numberedReference(int firstDigit, int start) {
        int number = firstDigit - '0';
        for (;;) {
            int ch = peek();
            if (!isDigit(ch)) {
                break;
            }
            int candidate = number * 10 + (ch - '0');
            if (groupCount - 1 < candidate) {
                break;
            }
            number = candidate;
            read();
        }
        feature(PatternFeature.BACKREFERENCE, start);
        return PatternNode.Backreference.ofNumber(number, flags, offset(start), offset(cursor));
    }

    /**
     * Parses a named backreference. The cursor is after {@code \k}. The group must already be defined.
     *
     * <pre>{@code
     * NamedBackreference = %x5C "k<" GroupName ">"
     * }</pre>
     */
    private PatternNode namedReference(int start) {
        if (read() != '<') {
            throw error("\\k is not followed by '<' for named capturing group");
        }
        String name = groupName(read());
        if (!groupNames.contains(name)) {
            throw error("named capturing group <" + name + "> does not exit");
        }
        feature(PatternFeature.BACKREFERENCE, start);
        return PatternNode.Backreference.ofName(name, flags, offset(start), offset(cursor));
    }

    /**
     * Parses a property. The cursor is just after the {@code p} or {@code P}. The name is not validated.
     *
     * <pre>{@code
     * Property     = %x5C ("p" / "P") (PropertyName / "{" 1*PropertyChar "}")
     * PropertyName = CHAR                  ; a single code point, like \pL
     * PropertyChar = %x00-10FFFF           ; except %x7D
     * }</pre>
     */
    private PatternNode property(boolean negated, int start) {
        feature(PatternFeature.PROPERTY_CLASS, start);
        int ch = at(cursor);
        if (has(PatternFlag.COMMENTS)) {
            ch = peekPastWhitespace(ch);
        }
        String name;
        if (ch != '{') {
            if (ch == -1) {
                throw error("Unknown character property name {}");
            }
            name = new String(Character.toChars(ch));
            cursor++;
        } else {
            int nameStart = cursor + 1;
            if (has(PatternFlag.COMMENTS)) {
                // The JDK skips whitespace and comments after the brace, and takes the rest of the name as is.
                cursor = nameStart;
                peekPastWhitespace(at(cursor));
                nameStart = cursor;
            }
            int close = nameStart;
            while (close < length && codePoints[close] != '}') {
                close++;
            }
            if (close >= length) {
                cursor = length + 1;
                throw error("Unclosed character family");
            }
            if (close == nameStart) {
                cursor = close + 1;
                throw error("Empty character family");
            }
            StringBuilder builder = new StringBuilder();
            for (int i = nameStart; i < close; i++) {
                builder.appendCodePoint(codePoints[i]);
            }
            name = builder.toString();
            cursor = close + 1;
        }
        return new PatternNode.Property(name, negated, flags, offset(start), offset(cursor));
    }

    // ---- Character classes ----

    /**
     * Parses a character class. The cursor is at the opening bracket.
     *
     * <pre>{@code
     * CharClass     = "[" ["^"] ClassOperands "]"
     * ClassOperands = ClassUnion *("&&" ClassUnion)       ; intersection
     * ClassUnion    = *ClassItem
     * ClassItem     = CharClass                           ; nested class, a union
     *               / ClassRange
     *               / ClassAtom
     * }</pre>
     *
     * <p>An operand can be empty, as in {@code [a&&]}. A single {@code &} that follows the nested classes that
     * start the right operand of an {@code &&} ends the operand, like in the JDK, and is a member of the union that
     * contains the whole intersection, together with the chars of the left operand that the JDK keeps in its bit set
     * of single chars (see {@link PatternNode.CharClass}). After the first item of a right operand that is not a
     * nested class, the rest of the class is parsed as a class of its own, like in the JDK.
     *
     * <p>A {@code ^} only negates when it directly follows the opening bracket, otherwise it is a literal.
     * A {@code ]} is a literal when the class has no items yet, so {@code []a]} and {@code [^]a]} are valid.
     * {@code &} alone is a literal, and a class needs at least one item. Whether a negation applies to the whole
     * class or only to some operands depends on the JDK version when the class has nested classes or
     * intersections. That is left to the consumers of the AST.
     */
    private PatternNode charClass(boolean nested, boolean inner) {
        enter(cursor);
        PatternNode result = classBody(nested, inner);
        nesting--;
        return result;
    }

    private PatternNode classBody(boolean nested, boolean inner) {
        int start = cursor;
        Set<PatternFlag> startFlags = EnumSet.copyOf(flagsOrNone());
        if (nested) {
            feature(PatternFeature.NESTED_CLASS, start);
        }
        boolean negated = false;
        boolean first = true;
        boolean haveItems = false;
        List<PatternNode.ClassOperand> operands = new ArrayList<>();
        List<PatternNode> items = new ArrayList<>();
        // Copies of the single chars of the left operand of an intersection that a bare "&" ended, see below.
        List<PatternNode> bitSetCopies = new ArrayList<>();

        int ch = inner ? peek() : next();
        if (inner) {
            start = cursor;
        }
        int bodyStart = cursor;
        int operandStart = cursor;
        for (;;) {
            if (ch == '^') {
                // Negates when it is the first char of the class, otherwise it is a literal.
                if (first && at(cursor - 1) == '[') {
                    ch = next();
                    bodyStart = cursor;
                    operandStart = cursor;
                    negated = !negated;
                    continue;
                }
            } else {
                first = false;
                if (ch == '[') {
                    items.add(charClass(true, false));
                    haveItems = true;
                    ch = peek();
                    continue;
                } else if (ch == '&') {
                    int ampersand = cursor;
                    ch = next();
                    if (ch == '&') {
                        feature(PatternFeature.CLASS_INTERSECTION, ampersand);
                        ch = next();
                        if (!haveItems && (ch == ']' || ch == '&')) {
                            throw error("Bad class syntax");
                        }
                        operands.add(classOperand(items, operandStart, ampersand));
                        items = new ArrayList<>();
                        operandStart = cursor;
                        continue;
                    }
                    unread();
                    if (!operands.isEmpty() && onlyNestedClasses(items)) {
                        // The JDK ends the right operand of && at a single "&" that follows nested classes. The
                        // "&" is then part of the union that contains the whole intersection.
                        operands.add(classOperand(items, operandStart, ampersand));
                        PatternNode intersection = new PatternNode.CharClass(false,
                                operands,
                                startFlags,
                                offset(bodyStart),
                                offset(ampersand));
                        items = new ArrayList<>();
                        items.add(intersection);
                        // The JDK keeps the single chars of a class in one bit set that it reads when the class is
                        // complete, and it adds that bit set to the union again with the next single char, usually
                        // the "&" (in comments mode, the JDK drops an "&" that whitespace follows). So the chars of
                        // the left operand that are in the bit set are also members of the union from then on. The
                        // copies have no offsets, so they are not reported twice.
                        for (PatternNode item : operands.get(0).getItems()) {
                            if (PatternCharSets.isBitSetLiteral(item)) {
                                bitSetCopies.add(new PatternNode.Literal(((PatternNode.Literal) item).getCodePoint(),
                                        item.getFlags(),
                                        PatternNode.NO_OFFSET,
                                        PatternNode.NO_OFFSET));
                            }
                        }
                        operands = new ArrayList<>();
                        operandStart = bodyStart;
                    }
                } else if (ch == -1) {
                    throw error("Unclosed character class");
                } else if (ch == ']' && haveItems) {
                    operands.add(classOperand(items, operandStart, cursor));
                    if (inner) {
                        return new PatternNode.CharClass(false, operands, startFlags, offset(start), offset(cursor));
                    }
                    next();
                    return new PatternNode.CharClass(negated, operands, startFlags, offset(start), offset(cursor));
                }
            }
            if (!operands.isEmpty()) {
                // Like the JDK, the rest of the class after the first item of a right operand that is not a nested
                // class is a class of its own, in the union with the nested classes before it. The JDK ends it at
                // the closing bracket, so this class is complete too.
                PatternNode.CharClass rest = (PatternNode.CharClass) charClass(false, true);
                if (items.isEmpty()) {
                    operands.addAll(rest.getOperands());
                } else {
                    if (rest.getOperands().size() == 1) {
                        items.addAll(rest.getOperands().get(0).getItems());
                    } else {
                        items.add(rest);
                    }
                    operands.add(classOperand(items, operandStart, cursor));
                }
                if (inner) {
                    return new PatternNode.CharClass(false, operands, startFlags, offset(start), offset(cursor));
                }
                next();
                return new PatternNode.CharClass(negated, operands, startFlags, offset(start), offset(cursor));
            }
            PatternNode item = classItem();
            if (!bitSetCopies.isEmpty() && PatternCharSets.isBitSetLiteral(item)) {
                items.addAll(bitSetCopies);
                bitSetCopies.clear();
            }
            items.add(item);
            haveItems = true;
            ch = peek();
        }
    }

    private PatternNode.ClassOperand classOperand(List<PatternNode> items, int startCursor, int endCursor) {
        return new PatternNode.ClassOperand(items, flags, offset(startCursor), offset(endCursor));
    }

    private static boolean onlyNestedClasses(List<PatternNode> items) {
        for (PatternNode item : items) {
            if (!(item instanceof PatternNode.CharClass)) {
                return false;
            }
        }
        return true;
    }

    /**
     * Parses a range, a literal, or an escape inside of a class. The cursor is at the first char.
     *
     * <pre>{@code
     * ClassRange = ClassAtom "-" ClassAtom                ; low must not be greater than high
     * ClassAtom  = %x5C (CharacterEscape / IdentityEscape)
     *            / ClassChar
     * ClassChar  = %x00-10FFFF                            ; except %x5C, stands for itself
     * }</pre>
     *
     * <p>A {@code -} is a literal at the start or the end of the class, and when it is followed by {@code [}
     * or {@code ]}. Predefined classes and properties are returned as they are, and cannot start a range.
     */
    private PatternNode classItem() {
        int start = cursor;
        int low;
        PatternNode.Literal lowNode;
        if (peek() == '\\') {
            start = cursor;
            PatternNode escape = escape(true, at(cursor + 2) == '-');
            if (!(escape instanceof PatternNode.Literal)) {
                return escape;
            }
            lowNode = (PatternNode.Literal) escape;
            low = lowNode.getCodePoint();
        } else {
            start = cursor;
            low = at(cursor);
            next();
            lowNode = new PatternNode.Literal(low, flags, offset(start), offset(start + 1));
        }
        if (peek() == '-') {
            int endRange = at(cursor + 1);
            if (endRange == '[') {
                return lowNode;
            }
            if (endRange != ']') {
                next();
                int high = peek();
                if (high == '\\') {
                    PatternNode escape = escape(true, true);
                    high = escape instanceof PatternNode.Literal ? ((PatternNode.Literal) escape).getCodePoint() : -1;
                } else {
                    next();
                }
                if (high < low) {
                    throw error("Illegal character range");
                }
                return new PatternNode.ClassRange(low, high, flags, offset(start), offset(cursor));
            }
        }
        return lowNode;
    }
}
