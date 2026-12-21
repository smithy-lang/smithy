/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Finds lookaheads at the start of a pattern that only limit the length of the string, like
 * {@code ^(?=.{1,64}$)[a-z].*$}, so the limit can be moved to a {@code @length} trait.
 *
 * <p>A pattern cannot keep such a limit without a state for each length, so a pattern without the lookahead would be
 * as big as the limit. The lookahead also limits the code points to the ones of its class, like {@code .}, which
 * does not match line terminators, so it is only moved when the rest of the pattern cannot match a string with other
 * code points.
 */
final class PatternLengthLookaheads {

    private PatternLengthLookaheads() {}

    /**
     * The pattern without the lookaheads that limit the length, and the limits.
     */
    static final class Extracted {
        final PatternNode remainder;
        final long min;
        final Long max;

        Extracted(PatternNode remainder, long min, Long max) {
            this.remainder = remainder;
            this.min = min;
            this.max = max;
        }
    }

    /**
     * @param root Root of a pattern.
     * @param maxStates Most states of the automaton that checks the code points.
     * @return the pattern without its length lookaheads, or null if it has none that can be moved.
     */
    static Extracted extract(PatternNode root, int maxStates) {
        if (!(root instanceof PatternNode.Sequence)) {
            return null;
        }
        List<PatternNode> elements = ((PatternNode.Sequence) root).getElements();
        int index = 0;
        boolean anchored = false;
        if (index < elements.size() && isStartAnchor(elements.get(index))) {
            anchored = true;
            index++;
        }
        long min = 0;
        Long max = null;
        PatternCharSet allowed = PatternCharSet.FULL;
        List<PatternNode> rest = new ArrayList<>();
        boolean found = false;
        for (; index < elements.size(); index++) {
            PatternNode element = elements.get(index);
            Limit limit = limit(element);
            if (limit == null) {
                break;
            }
            if (limit.anchored) {
                // A lookahead with ^ only matches at the start, so the pattern does too.
                anchored = true;
            }
            found = true;
            min = Math.max(min, limit.min);
            if (limit.max != null) {
                max = max == null ? limit.max : Math.min(max, limit.max);
            }
            allowed = allowed.intersection(limit.chars);
        }
        if (!found || !anchored) {
            return null;
        }
        rest.add(PatternNode.Anchor.of(PatternNode.Anchor.Kind.LINE_START, root.getFlags()));
        rest.addAll(elements.subList(index, elements.size()));
        PatternNode remainder = PatternNode.Sequence.of(rest, root.getFlags());
        if (allowed.isFull() || onlyUses(remainder, allowed, maxStates)) {
            return new Extracted(remainder, min, max);
        }
        // The rest can match code points that the lookahead does not allow. If it matches the whole string and has
        // no lookarounds, its sets of code points can leave them out, which is what the lookahead did.
        List<PatternNode> body = elements.subList(index, elements.size());
        if (body.isEmpty() || !isEndAnchor(body.get(body.size() - 1))) {
            return null;
        }
        PatternRegexBuilder.Re re = PatternDerivatives.toRe(body.subList(0, body.size() - 1));
        if (re == null) {
            return null;
        }
        PatternRegexBuilder.Re restricted = PatternDerivatives.restrict(re, allowed);
        return new Extracted(PatternRegexBuilder.anchored(restricted, true, true, PropertyNames.of(root)), min, max);
    }

    /**
     * @return true if every string that satisfies the pattern only has code points of the set.
     */
    private static boolean onlyUses(PatternNode pattern, PatternCharSet allowed, int maxStates) {
        try {
            PatternDfa strings = PatternDfa.ofPattern(pattern, maxStates);
            // The strings with a code point that is not allowed.
            PatternNode other = PatternRegexBuilder.toNode(PatternRegexBuilder.Re.chars(allowed.complement()));
            PatternDfa others = PatternDfa.ofPattern(other, maxStates);
            return strings.intersect(others, maxStates).isEmpty();
        } catch (PatternAnalysisException e) {
            return false;
        }
    }

    private static final class Limit {
        final boolean anchored;
        final long min;
        final Long max;
        final PatternCharSet chars;

        Limit(boolean anchored, long min, Long max, PatternCharSet chars) {
            this.anchored = anchored;
            this.min = min;
            this.max = max;
            this.chars = chars;
        }
    }

    /**
     * @return the limit of a lookahead like {@code (?=.{1,64}$)} or {@code (?=^[\s\S]{3,}$)}, or null.
     */
    private static Limit limit(PatternNode node) {
        if (!(node instanceof PatternNode.Group)
                || ((PatternNode.Group) node).getKind() != PatternNode.Group.Kind.LOOKAHEAD) {
            return null;
        }
        PatternNode body = ((PatternNode.Group) node).getBody();
        List<PatternNode> parts = body instanceof PatternNode.Sequence
                ? ((PatternNode.Sequence) body).getElements()
                : Collections.singletonList(body);
        int start = 0;
        boolean anchored = false;
        if (!parts.isEmpty() && isStartAnchor(parts.get(0))) {
            anchored = true;
            start = 1;
        }
        if (parts.size() - start != 2 || !isEndAnchor(parts.get(parts.size() - 1))) {
            return null;
        }
        PatternNode repeated = parts.get(start);
        if (!(repeated instanceof PatternNode.Repeat)
                || ((PatternNode.Repeat) repeated).getMode() == PatternNode.Repeat.Mode.POSSESSIVE) {
            return null;
        }
        PatternNode.Repeat repeat = (PatternNode.Repeat) repeated;
        PatternNode unit = repeat.getBody();
        if (!(unit instanceof PatternNode.Dot
                || unit instanceof PatternNode.CharClass
                || unit instanceof PatternNode.PredefinedClass
                || unit instanceof PatternNode.Property)) {
            return null;
        }
        PatternCharSet chars;
        try {
            chars = PatternCharSets.charSet(unit);
        } catch (PatternAnalysisException e) {
            return null;
        }
        Long max = repeat.getMax() == PatternNode.Repeat.UNBOUNDED ? null : (long) repeat.getMax();
        return new Limit(anchored, repeat.getMin(), max, chars);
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
}
