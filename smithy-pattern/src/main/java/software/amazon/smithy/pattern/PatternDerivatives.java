/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import software.amazon.smithy.pattern.PatternRegexBuilder.Re;

/**
 * Removes the lookaheads at the start of a pattern and the lookbehinds at its end without building an automaton, by
 * taking derivatives of the pattern by its first (or last) code points until the lookarounds are decided.
 *
 * <p>A pattern like {@code ^(?!-)[a-z-]{1,62}[a-z]$} has an automaton with a state for each count of its repeated
 * part, and the pattern that state elimination writes for it repeats the classes for each count. The derivative by
 * the code points that are not {@code -} is {@code [a-z-]{0,61}[a-z]}, so the pattern is
 * {@code ^[a-z][a-z-]{0,61}[a-z]$}, which keeps the counts. This works when the lookarounds are decided after a few
 * code points, like {@code (?!aws:)}, and gives up for the others, like {@code (?!.*--)}, which are left to the
 * automaton.
 *
 * <p>The patterns it accepts are a sequence of an optional start anchor, lookaheads, a part without lookarounds,
 * anchors or backreferences, lookbehinds and an optional end anchor. Lookaheads need the start anchor and lookbehinds
 * need the end anchor. The bodies of the lookarounds have no anchors, lookarounds or backreferences.
 */
final class PatternDerivatives {

    /** The most code points that are taken off before giving up. */
    private static final int MAX_DEPTH = 16;

    /** The most nodes of an expression while taking derivatives. */
    private static final int MAX_SIZE = 20_000;

    private static final Re ANY = Re.repeat(Re.chars(PatternCharSet.FULL), 0, Re.UNBOUNDED);

    private PatternDerivatives() {}

    /**
     * The result: the expression of the strings the pattern matches as a whole, and if the anchors are needed.
     */
    static final class Result {
        final Re re;
        final boolean anchorStart;
        final boolean anchorEnd;

        Result(Re re, boolean anchorStart, boolean anchorEnd) {
            this.re = re;
            this.anchorStart = anchorStart;
            this.anchorEnd = anchorEnd;
        }
    }

    private static final class Look {
        final Re body;
        final boolean negative;

        Look(Re body, boolean negative) {
            this.body = body;
            this.negative = negative;
        }
    }

    /**
     * @param root Root of a pattern.
     * @return the expression without lookarounds, or null if the pattern does not have the form that is supported.
     */
    static Result removeLookarounds(PatternNode root) {
        List<PatternNode> elements = root instanceof PatternNode.Sequence
                ? ((PatternNode.Sequence) root).getElements()
                : Collections.singletonList(root);
        int start = 0;
        int end = elements.size();
        boolean startAnchored = false;
        boolean endAnchored = false;
        if (start < end && isStartAnchor(elements.get(start))) {
            startAnchored = true;
            start++;
        }
        if (start < end && isEndAnchor(elements.get(end - 1))) {
            endAnchored = true;
            end--;
        }
        List<Look> lookaheads = new ArrayList<>();
        while (start < end && isLookaround(elements.get(start), true)) {
            Look look = look((PatternNode.Group) elements.get(start), false);
            if (look == null) {
                return null;
            }
            lookaheads.add(look);
            start++;
        }
        List<Look> lookbehinds = new ArrayList<>();
        while (end > start && isLookaround(elements.get(end - 1), false)) {
            Look look = look((PatternNode.Group) elements.get(end - 1), true);
            if (look == null) {
                return null;
            }
            lookbehinds.add(look);
            end--;
        }
        if ((lookaheads.isEmpty() && lookbehinds.isEmpty())
                || (!lookaheads.isEmpty() && !startAnchored)
                || (!lookbehinds.isEmpty() && !endAnchored)) {
            return null;
        }
        List<Re> body = new ArrayList<>();
        if (!startAnchored) {
            body.add(ANY);
        }
        Re middle = toRe(elements.subList(start, end));
        if (middle == null) {
            return null;
        }
        body.add(middle);
        if (!endAnchored) {
            body.add(ANY);
        }
        Re re = Re.concat(body);
        try {
            if (!lookaheads.isEmpty()) {
                re = derive(re, lookaheads, 0);
            }
            if (re != null && !lookbehinds.isEmpty()) {
                Re reversed = derive(reverse(re), lookbehinds, 0);
                re = reversed == null ? null : reverse(reversed);
            }
        } catch (TooBig e) {
            return null;
        }
        if (re == null) {
            return null;
        }
        // Strings that can be followed or preceded by anything do not need the anchors.
        boolean anchorStart = true;
        boolean anchorEnd = true;
        List<Re> sequence = re.kind() == Re.Kind.CONCAT ? re.parts() : Collections.singletonList(re);
        if (sequence.size() > 1 && sequence.get(0).equals(ANY)) {
            anchorStart = false;
            sequence = sequence.subList(1, sequence.size());
        }
        if (sequence.size() > 1 && sequence.get(sequence.size() - 1).equals(ANY)) {
            anchorEnd = false;
            sequence = sequence.subList(0, sequence.size() - 1);
        }
        return new Result(Re.concat(sequence), anchorStart, anchorEnd);
    }

    private static final class TooBig extends RuntimeException {
        TooBig() {
            super(null, null, false, false);
        }
    }

    /**
     * Takes derivatives of the body until the lookaheads are decided.
     *
     * @return the expression of the strings that match the body and the lookaheads, or null if it takes too long.
     */
    private static Re derive(Re body, List<Look> looks, int depth) {
        List<Look> pending = new ArrayList<>();
        for (Look look : looks) {
            boolean matched = look.body.isNullable();
            boolean failed = look.body.kind() == Re.Kind.EMPTY;
            if (matched || failed) {
                if (matched == look.negative) {
                    // A negative lookahead that matched or a positive one that cannot.
                    return Re.EMPTY;
                }
            } else {
                pending.add(look);
            }
        }
        if (pending.isEmpty() || body.kind() == Re.Kind.EMPTY) {
            return body;
        }
        if (depth >= MAX_DEPTH) {
            return null;
        }
        List<PatternCharSet> heads = new ArrayList<>();
        first(body, heads);
        for (Look look : pending) {
            first(look.body, heads);
        }
        List<Re> alternatives = new ArrayList<>();
        boolean positive = false;
        for (Look look : pending) {
            positive |= !look.negative;
        }
        if (body.isNullable() && !positive) {
            // The input can end here, and a negative lookahead that is not decided did not match.
            alternatives.add(Re.EPS);
        }
        int size = 0;
        for (PatternCharSet characters : PatternDfa.refine(heads)) {
            int codePoint = characters.getFirst();
            Re next = derivative(body, codePoint);
            if (next.kind() == Re.Kind.EMPTY) {
                continue;
            }
            List<Look> nextLooks = new ArrayList<>(pending.size());
            for (Look look : pending) {
                nextLooks.add(new Look(derivative(look.body, codePoint), look.negative));
            }
            Re rest = derive(next, nextLooks, depth + 1);
            if (rest == null) {
                return null;
            }
            Re alternative = Re.concat(Arrays.asList(Re.chars(characters), rest));
            size += alternative.size();
            if (size > MAX_SIZE) {
                throw new TooBig();
            }
            alternatives.add(alternative);
        }
        return Re.alt(alternatives);
    }

    /**
     * Adds the sets of code points that can be the first of a string of the expression.
     */
    private static void first(Re re, List<PatternCharSet> result) {
        switch (re.kind()) {
            case CHARS:
                result.add(re.chars());
                break;
            case CONCAT:
                for (Re part : re.parts()) {
                    first(part, result);
                    if (!part.isNullable()) {
                        break;
                    }
                }
                break;
            case ALT:
                for (Re part : re.parts()) {
                    first(part, result);
                }
                break;
            case REPEAT:
                first(re.parts().get(0), result);
                break;
            default:
                break;
        }
    }

    /**
     * The derivative of an expression by a code point: the strings that follow it in the strings of the expression.
     */
    static Re derivative(Re re, int codePoint) {
        switch (re.kind()) {
            case CHARS:
                return re.chars().contains(codePoint) ? Re.EPS : Re.EMPTY;
            case CONCAT: {
                List<Re> parts = re.parts();
                Re head = parts.get(0);
                Re tail = Re.concat(parts.subList(1, parts.size()));
                Re result = Re.concat(Arrays.asList(derivative(head, codePoint), tail));
                if (head.isNullable()) {
                    result = Re.alt(Arrays.asList(result, derivative(tail, codePoint)));
                }
                check(result);
                return result;
            }
            case ALT: {
                List<Re> parts = new ArrayList<>(re.parts().size());
                for (Re part : re.parts()) {
                    parts.add(derivative(part, codePoint));
                }
                Re result = Re.alt(parts);
                check(result);
                return result;
            }
            case REPEAT: {
                Re body = re.parts().get(0);
                int min = Math.max(re.min() - 1, 0);
                int max = re.max() == Re.UNBOUNDED ? Re.UNBOUNDED : re.max() - 1;
                Re result = Re.concat(Arrays.asList(derivative(body, codePoint), Re.repeat(body, min, max)));
                check(result);
                return result;
            }
            default:
                return Re.EMPTY;
        }
    }

    private static void check(Re re) {
        if (re.size() > MAX_SIZE) {
            throw new TooBig();
        }
    }

    /**
     * The expression with each set of code points intersected with another set.
     */
    static Re restrict(Re re, PatternCharSet allowed) {
        switch (re.kind()) {
            case CHARS:
                return Re.chars(re.chars().intersection(allowed));
            case CONCAT:
            case ALT: {
                List<Re> parts = new ArrayList<>(re.parts().size());
                for (Re part : re.parts()) {
                    parts.add(restrict(part, allowed));
                }
                return re.kind() == Re.Kind.CONCAT ? Re.concat(parts) : Re.alt(parts);
            }
            case REPEAT:
                return Re.repeat(restrict(re.parts().get(0), allowed), re.min(), re.max());
            default:
                return re;
        }
    }

    /**
     * The expression of the strings of an expression read backwards.
     */
    static Re reverse(Re re) {
        switch (re.kind()) {
            case CONCAT: {
                List<Re> parts = new ArrayList<>(re.parts().size());
                for (int i = re.parts().size() - 1; i >= 0; i--) {
                    parts.add(reverse(re.parts().get(i)));
                }
                return Re.concat(parts);
            }
            case ALT: {
                List<Re> parts = new ArrayList<>(re.parts().size());
                for (Re part : re.parts()) {
                    parts.add(reverse(part));
                }
                return Re.alt(parts);
            }
            case REPEAT:
                return Re.repeat(reverse(re.parts().get(0)), re.min(), re.max());
            default:
                return re;
        }
    }

    private static boolean isStartAnchor(PatternNode node) {
        if (!(node instanceof PatternNode.Anchor) || node.getFlags().contains(PatternFlag.MULTILINE)) {
            return false;
        }
        PatternNode.Anchor.Kind kind = ((PatternNode.Anchor) node).getKind();
        return kind == PatternNode.Anchor.Kind.LINE_START || kind == PatternNode.Anchor.Kind.INPUT_START;
    }

    private static boolean isEndAnchor(PatternNode node) {
        if (!(node instanceof PatternNode.Anchor) || node.getFlags().contains(PatternFlag.MULTILINE)) {
            return false;
        }
        PatternNode.Anchor.Kind kind = ((PatternNode.Anchor) node).getKind();
        return kind == PatternNode.Anchor.Kind.LINE_END || kind == PatternNode.Anchor.Kind.INPUT_END;
    }

    private static boolean isLookaround(PatternNode node, boolean ahead) {
        if (!(node instanceof PatternNode.Group)) {
            return false;
        }
        PatternNode.Group.Kind kind = ((PatternNode.Group) node).getKind();
        return ahead
                ? kind == PatternNode.Group.Kind.LOOKAHEAD || kind == PatternNode.Group.Kind.NEGATIVE_LOOKAHEAD
                : kind == PatternNode.Group.Kind.LOOKBEHIND || kind == PatternNode.Group.Kind.NEGATIVE_LOOKBEHIND;
    }

    private static Look look(PatternNode.Group group, boolean reversed) {
        Re body = toRe(Collections.singletonList(group.getBody()));
        if (body == null) {
            return null;
        }
        PatternNode.Group.Kind kind = group.getKind();
        boolean negative = kind == PatternNode.Group.Kind.NEGATIVE_LOOKAHEAD
                || kind == PatternNode.Group.Kind.NEGATIVE_LOOKBEHIND;
        return new Look(reversed ? reverse(body) : body, negative);
    }

    /**
     * Converts nodes without anchors, lookarounds, backreferences, atomic groups or possessive quantifiers.
     *
     * @return the expression, or null if the nodes have another construct.
     */
    static Re toRe(List<PatternNode> elements) {
        try {
            return sequence(elements);
        } catch (Unsupported | PatternAnalysisException e) {
            return null;
        }
    }

    private static final class Unsupported extends RuntimeException {
        Unsupported() {
            super(null, null, false, false);
        }
    }

    private static Re sequence(List<PatternNode> elements) {
        boolean[] runs = PatternCharSets.literalRuns(elements);
        List<Re> parts = new ArrayList<>(elements.size());
        for (int i = 0; i < elements.size(); i++) {
            parts.add(runs[i]
                    ? Re.chars(PatternCharSets.literalInRun((PatternNode.Literal) elements.get(i)))
                    : node(elements.get(i)));
        }
        return Re.concat(parts);
    }

    private static Re node(PatternNode node) {
        if (node instanceof PatternNode.Literal
                || node instanceof PatternNode.Dot
                || node instanceof PatternNode.PredefinedClass
                || node instanceof PatternNode.Property
                || node instanceof PatternNode.CharClass) {
            return Re.chars(PatternCharSets.charSet(node));
        } else if (node instanceof PatternNode.LineBreak) {
            Re crlf = Re.concat(Arrays.asList(Re.chars(PatternCharSet.of('\r')), Re.chars(PatternCharSet.of('\n'))));
            Re single = Re.chars(PatternCharSet.builder().add(0x0A, 0x0D).add(0x85).add(0x2028, 0x2029).build());
            return Re.alt(Arrays.asList(crlf, single));
        } else if (node instanceof PatternNode.Sequence) {
            return sequence(((PatternNode.Sequence) node).getElements());
        } else if (node instanceof PatternNode.Alternation) {
            List<Re> alternatives = new ArrayList<>();
            for (PatternNode alternative : ((PatternNode.Alternation) node).getAlternatives()) {
                alternatives.add(node(alternative));
            }
            return Re.alt(alternatives);
        } else if (node instanceof PatternNode.Group) {
            PatternNode.Group group = (PatternNode.Group) node;
            Set<PatternNode.Group.Kind> plain = EnumSet.of(PatternNode.Group.Kind.CAPTURING,
                    PatternNode.Group.Kind.NAMED_CAPTURING,
                    PatternNode.Group.Kind.NON_CAPTURING);
            if (!plain.contains(group.getKind())) {
                throw new Unsupported();
            }
            return node(group.getBody());
        } else if (node instanceof PatternNode.Repeat) {
            PatternNode.Repeat repeat = (PatternNode.Repeat) node;
            if (repeat.getMode() == PatternNode.Repeat.Mode.POSSESSIVE) {
                throw new Unsupported();
            }
            int max = repeat.getMax() == PatternNode.Repeat.UNBOUNDED ? Re.UNBOUNDED : repeat.getMax();
            return Re.repeat(node(repeat.getBody()), repeat.getMin(), max);
        }
        throw new Unsupported();
    }
}
