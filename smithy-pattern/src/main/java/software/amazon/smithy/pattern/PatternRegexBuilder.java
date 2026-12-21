/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;

/**
 * Builds a pattern for the strings that a DFA accepts as a whole, by state elimination.
 *
 * <p>The edges of the automaton are labeled with expressions of a small algebra, whose constructors simplify as they
 * build: they merge sets of code points of alternatives, factor the common prefix and suffix of alternatives, add up
 * the counts of a repeated part next to itself ({@code x x{1,3}} is {@code x{2,4}}), and merge nested quantifiers when
 * that does not change the strings ({@code (x{1,2})?} is {@code x{0,2}}). The states are eliminated one at a time,
 * the one with the smallest expressions around it first.
 *
 * <p>The result is a pattern without lookarounds, with explicit classes of code points.
 */
final class PatternRegexBuilder {

    private static final Set<PatternFlag> NO_FLAGS = EnumSet.noneOf(PatternFlag.class);

    private PatternRegexBuilder() {}

    /**
     * @param dfa Automaton.
     * @param maxSize Most nodes of the expression of an edge while eliminating states.
     * @return the expression of the strings that the automaton accepts, or null if it gets too big.
     */
    static Re build(PatternDfa dfa, int maxSize) {
        PatternDfa minimal = dfa.minimize();
        int n = minimal.getStateCount();
        boolean[] live = liveStates(minimal);
        if (!live[0]) {
            return Re.EMPTY;
        }

        // States 0..n-1 of the automaton, n is the new start and n + 1 the new end.
        int newStart = n;
        int newEnd = n + 1;
        List<Map<Integer, Re>> out = new ArrayList<>();
        List<Map<Integer, Re>> in = new ArrayList<>();
        for (int i = 0; i < n + 2; i++) {
            out.add(new LinkedHashMap<Integer, Re>());
            in.add(new LinkedHashMap<Integer, Re>());
        }
        addEdge(out, in, newStart, 0, Re.EPS);
        for (int s = 0; s < n; s++) {
            if (!live[s]) {
                continue;
            }
            if (minimal.isAccepting(s)) {
                addEdge(out, in, s, newEnd, Re.EPS);
            }
            // The classes that go to the same state are one set.
            Map<Integer, PatternCharSet.Builder> byTarget = new LinkedHashMap<>();
            for (int c = 0; c < minimal.getClassCount(); c++) {
                int target = minimal.getTarget(s, c);
                if (!live[target]) {
                    continue;
                }
                PatternCharSet.Builder builder = byTarget.get(target);
                if (builder == null) {
                    builder = PatternCharSet.builder();
                    byTarget.put(target, builder);
                }
                builder.add(minimal.getClassSet(c));
            }
            for (Map.Entry<Integer, PatternCharSet.Builder> entry : byTarget.entrySet()) {
                addEdge(out, in, s, entry.getKey(), Re.chars(entry.getValue().build()));
            }
        }

        boolean[] eliminated = new boolean[n];
        for (int s = 0; s < n; s++) {
            eliminated[s] = !live[s];
        }
        for (;;) {
            int best = -1;
            long bestWeight = Long.MAX_VALUE;
            for (int s = 0; s < n; s++) {
                if (eliminated[s]) {
                    continue;
                }
                long weight = weight(out, in, s);
                if (weight < bestWeight) {
                    bestWeight = weight;
                    best = s;
                }
            }
            if (best < 0) {
                break;
            }
            Re loop = out.get(best).get(best);
            Re star = loop == null ? Re.EPS : Re.repeat(loop, 0, Re.UNBOUNDED);
            List<Integer> predecessors = new ArrayList<>(in.get(best).keySet());
            List<Integer> successors = new ArrayList<>(out.get(best).keySet());
            for (int p : predecessors) {
                if (p == best) {
                    continue;
                }
                Re first = out.get(p).get(best);
                for (int r : successors) {
                    if (r == best) {
                        continue;
                    }
                    Re path = Re.concat(Arrays.asList(first, star, out.get(best).get(r)));
                    Re existing = out.get(p).get(r);
                    Re combined = existing == null ? path : Re.alt(Arrays.asList(existing, path));
                    if (combined.size() > maxSize) {
                        return null;
                    }
                    out.get(p).put(r, combined);
                    in.get(r).put(p, combined);
                }
            }
            for (int p : predecessors) {
                out.get(p).remove(best);
            }
            for (int r : successors) {
                in.get(r).remove(best);
            }
            out.get(best).clear();
            in.get(best).clear();
            eliminated[best] = true;
        }
        Re result = out.get(newStart).get(newEnd);
        return result == null ? Re.EMPTY : result;
    }

    private static void addEdge(List<Map<Integer, Re>> out, List<Map<Integer, Re>> in, int from, int to, Re re) {
        Re existing = out.get(from).get(to);
        Re combined = existing == null ? re : Re.alt(Arrays.asList(existing, re));
        out.get(from).put(to, combined);
        in.get(to).put(from, combined);
    }

    private static long weight(List<Map<Integer, Re>> out, List<Map<Integer, Re>> in, int s) {
        Re loop = out.get(s).get(s);
        int loopSize = loop == null ? 0 : loop.size();
        int inCount = 0;
        long inSize = 0;
        for (Map.Entry<Integer, Re> entry : in.get(s).entrySet()) {
            if (entry.getKey() != s) {
                inCount++;
                inSize += entry.getValue().size();
            }
        }
        int outCount = 0;
        long outSize = 0;
        for (Map.Entry<Integer, Re> entry : out.get(s).entrySet()) {
            if (entry.getKey() != s) {
                outCount++;
                outSize += entry.getValue().size();
            }
        }
        return inSize * outCount + outSize * inCount + (long) loopSize * inCount * outCount;
    }

    /**
     * @return the states that can be reached from the start and can reach an accepting state.
     */
    private static boolean[] liveStates(PatternDfa dfa) {
        int n = dfa.getStateCount();
        boolean[] reached = new boolean[n];
        List<Integer> pending = new ArrayList<>();
        reached[0] = true;
        pending.add(0);
        List<List<Integer>> predecessors = new ArrayList<>();
        for (int s = 0; s < n; s++) {
            predecessors.add(new ArrayList<Integer>());
        }
        while (!pending.isEmpty()) {
            int s = pending.remove(pending.size() - 1);
            for (int c = 0; c < dfa.getClassCount(); c++) {
                int t = dfa.getTarget(s, c);
                predecessors.get(t).add(s);
                if (!reached[t]) {
                    reached[t] = true;
                    pending.add(t);
                }
            }
        }
        boolean[] reaches = new boolean[n];
        for (int s = 0; s < n; s++) {
            if (reached[s] && dfa.isAccepting(s)) {
                reaches[s] = true;
                pending.add(s);
            }
        }
        while (!pending.isEmpty()) {
            int s = pending.remove(pending.size() - 1);
            for (int p : predecessors.get(s)) {
                if (!reaches[p]) {
                    reaches[p] = true;
                    pending.add(p);
                }
            }
        }
        boolean[] result = new boolean[n];
        for (int s = 0; s < n; s++) {
            result[s] = reached[s] && reaches[s];
        }
        return result;
    }

    /**
     * Converts an expression to the nodes of a pattern without flags.
     */
    static PatternNode toNode(Re re) {
        return toNode(re, PropertyNames.NONE);
    }

    /**
     * Converts an expression to the nodes of a pattern without flags, writing sets with the names of the Unicode
     * properties that are given when that is shorter.
     */
    static PatternNode toNode(Re re, PropertyNames names) {
        switch (re.kind) {
            case EMPTY:
                // A class that matches nothing.
                return charClass(PatternCharSet.EMPTY);
            case EPS:
                return PatternNode.Sequence.of(Collections.<PatternNode>emptyList(), NO_FLAGS);
            case CHARS:
                return names.write(re.chars);
            case CONCAT:
                List<PatternNode> elements = new ArrayList<>();
                for (Re part : re.parts) {
                    elements.add(toNode(part, names));
                }
                return PatternNode.Sequence.of(elements, NO_FLAGS);
            case ALT:
                List<PatternNode> alternatives = new ArrayList<>();
                for (Re part : re.parts) {
                    alternatives.add(toNode(part, names));
                }
                return PatternNode.Alternation.of(alternatives, NO_FLAGS);
            case REPEAT:
                Re part = re.parts.get(0);
                if (re.min == re.max && re.min <= 3
                        && part.kind == Re.Kind.CHARS
                        && part.chars.getRangeCount() == 1
                        && part.chars.getRangeLow(0) == part.chars.getRangeHigh(0)) {
                    // tt reads better than t{2}.
                    List<PatternNode> copies = new ArrayList<>();
                    for (int i = 0; i < re.min; i++) {
                        copies.add(PatternNode.Literal.of(part.chars.getFirst(), NO_FLAGS));
                    }
                    return PatternNode.Sequence.of(copies, NO_FLAGS);
                }
                PatternNode body = toNode(part, names);
                if (body instanceof PatternNode.Sequence && ((PatternNode.Sequence) body).getElements().isEmpty()) {
                    return body;
                }
                return PatternNode.Repeat.of(body,
                        re.min,
                        re.max == Re.UNBOUNDED ? PatternNode.Repeat.UNBOUNDED : re.max,
                        PatternNode.Repeat.Mode.GREEDY,
                        NO_FLAGS);
            default:
                throw new IllegalStateException("Unknown expression " + re.kind);
        }
    }

    /**
     * Writes a set as a literal, or a class with ranges, negated if that is shorter. All the code points is
     * {@code [\s\S]} and none is {@code [^\s\S]}, which mean the same in every engine. The negated class is not used
     * if it would write a surrogate code point, which Rust does not accept, and the other one does not.
     */
    static PatternNode charClass(PatternCharSet set) {
        if (set.getRangeCount() == 1 && set.getRangeLow(0) == set.getRangeHigh(0)) {
            return PatternNode.Literal.of(set.getFirst(), NO_FLAGS);
        }
        if (set.isFull() || set.isEmpty()) {
            List<PatternNode> items = Arrays.<PatternNode>asList(
                    PatternNode.PredefinedClass.of(PatternNode.PredefinedClass.Kind.SPACE, NO_FLAGS),
                    PatternNode.PredefinedClass.of(PatternNode.PredefinedClass.Kind.NOT_SPACE, NO_FLAGS));
            return PatternNode.CharClass.of(set.isEmpty(),
                    Collections.singletonList(PatternNode.ClassOperand.of(items, NO_FLAGS)),
                    NO_FLAGS);
        }
        PatternCharSet complement = set.complement();
        boolean setIsPortable = !hasSurrogateEndpoint(set);
        boolean complementIsPortable = !hasSurrogateEndpoint(complement);
        boolean negated = setIsPortable == complementIsPortable
                ? complement.getRangeCount() < set.getRangeCount()
                : complementIsPortable;
        PatternCharSet written = negated ? complement : set;
        List<PatternNode> items = new ArrayList<>();
        for (int i = 0; i < written.getRangeCount(); i++) {
            int low = written.getRangeLow(i);
            int high = written.getRangeHigh(i);
            if (low == high) {
                items.add(PatternNode.Literal.of(low, NO_FLAGS));
            } else if (high == low + 1) {
                items.add(PatternNode.Literal.of(low, NO_FLAGS));
                items.add(PatternNode.Literal.of(high, NO_FLAGS));
            } else {
                items.add(PatternNode.ClassRange.of(low, high, NO_FLAGS));
            }
        }
        return PatternNode.CharClass.of(negated,
                Collections.singletonList(PatternNode.ClassOperand.of(items, NO_FLAGS)),
                NO_FLAGS);
    }

    /**
     * @return true if writing the ranges of the set needs a surrogate code point, like {@code \x{d800}}, which the
     *   {@code regex} crate of Rust does not accept even in a range.
     */
    static boolean hasSurrogateEndpoint(PatternCharSet set) {
        for (int i = 0; i < set.getRangeCount(); i++) {
            if (isSurrogate(set.getRangeLow(i)) || isSurrogate(set.getRangeHigh(i))) {
                return true;
            }
        }
        return false;
    }

    private static boolean isSurrogate(int codePoint) {
        return codePoint >= Character.MIN_SURROGATE && codePoint <= Character.MAX_SURROGATE;
    }

    /**
     * An expression of the algebra. Instances are made by the constructors that simplify, and are immutable.
     */
    static final class Re {
        enum Kind {
            EMPTY, EPS, CHARS, CONCAT, ALT, REPEAT
        }

        static final int UNBOUNDED = -1;

        /** The largest count that RE2 and Go accept, so counts are not merged past it. */
        static final int MAX_MERGED_COUNT = 1000;
        static final Re EMPTY = new Re(Kind.EMPTY, null, Collections.<Re>emptyList(), 0, 0);
        static final Re EPS = new Re(Kind.EPS, null, Collections.<Re>emptyList(), 0, 0);

        private final Kind kind;
        private final PatternCharSet chars;
        private final List<Re> parts;
        private final int min;
        private final int max;
        private final int size;
        private final int hash;

        private Re(Kind kind, PatternCharSet chars, List<Re> parts, int min, int max) {
            this.kind = kind;
            this.chars = chars;
            this.parts = parts;
            this.min = min;
            this.max = max;
            int total = 1;
            for (Re part : parts) {
                total += part.size;
            }
            this.size = total;
            this.hash = Objects.hash(kind, chars, parts, min, max);
        }

        int size() {
            return size;
        }

        Kind kind() {
            return kind;
        }

        PatternCharSet chars() {
            return chars;
        }

        List<Re> parts() {
            return parts;
        }

        int min() {
            return min;
        }

        int max() {
            return max;
        }

        boolean isNullable() {
            switch (kind) {
                case EPS:
                    return true;
                case CONCAT:
                    for (Re part : parts) {
                        if (!part.isNullable()) {
                            return false;
                        }
                    }
                    return true;
                case ALT:
                    for (Re part : parts) {
                        if (part.isNullable()) {
                            return true;
                        }
                    }
                    return false;
                case REPEAT:
                    return min == 0 || parts.get(0).isNullable();
                default:
                    return false;
            }
        }

        static Re chars(PatternCharSet set) {
            return set.isEmpty() ? EMPTY : new Re(Kind.CHARS, set, Collections.<Re>emptyList(), 0, 0);
        }

        /** The base of a repeated part and its counts, for plain parts the part and 1. */
        private Re base() {
            return kind == Kind.REPEAT ? parts.get(0) : this;
        }

        private int baseMin() {
            return kind == Kind.REPEAT ? min : 1;
        }

        private int baseMax() {
            return kind == Kind.REPEAT ? max : 1;
        }

        private List<Re> asSequence() {
            return kind == Kind.CONCAT ? parts : Collections.singletonList(this);
        }

        static Re concat(List<Re> items) {
            List<Re> flat = new ArrayList<>();
            for (Re item : items) {
                if (item.kind == Kind.EMPTY) {
                    return EMPTY;
                } else if (item.kind == Kind.EPS) {
                    continue;
                } else if (item.kind == Kind.CONCAT) {
                    for (Re part : item.parts) {
                        appendMerging(flat, part);
                    }
                } else {
                    appendMerging(flat, item);
                }
            }
            if (flat.isEmpty()) {
                return EPS;
            } else if (flat.size() == 1) {
                return flat.get(0);
            }
            return new Re(Kind.CONCAT, null, Collections.unmodifiableList(flat), 0, 0);
        }

        /**
         * Appends a part, adding up its counts with the previous part if they repeat the same thing.
         */
        private static void appendMerging(List<Re> flat, Re part) {
            if (!flat.isEmpty()) {
                Re last = flat.get(flat.size() - 1);
                if (last.base().equals(part.base())) {
                    int newMin = last.baseMin() + part.baseMin();
                    int newMax = last.baseMax() == UNBOUNDED || part.baseMax() == UNBOUNDED
                            ? UNBOUNDED
                            : last.baseMax() + part.baseMax();
                    if (newMin <= MAX_MERGED_COUNT && newMax <= MAX_MERGED_COUNT) {
                        flat.set(flat.size() - 1, repeat(part.base(), newMin, newMax));
                        return;
                    }
                }
            }
            flat.add(part);
        }

        static Re alt(List<Re> items) {
            List<Re> others = new ArrayList<>();
            PatternCharSet chars = PatternCharSet.EMPTY;
            boolean epsilon = false;
            List<Re> flat = new ArrayList<>();
            for (Re item : items) {
                if (item.kind == Kind.ALT) {
                    flat.addAll(item.parts);
                } else {
                    flat.add(item);
                }
            }
            for (Re item : flat) {
                switch (item.kind) {
                    case EMPTY:
                        break;
                    case EPS:
                        epsilon = true;
                        break;
                    case CHARS:
                        chars = chars.union(item.chars);
                        break;
                    case REPEAT:
                        // x? is x or nothing.
                        if (item.min == 0 && item.max == 1) {
                            epsilon = true;
                            addUnique(others, item.parts.get(0));
                        } else {
                            addUnique(others, item);
                        }
                        break;
                    default:
                        addUnique(others, item);
                        break;
                }
            }
            if (!chars.isEmpty()) {
                // Keep sets of code points in the place of the first one.
                others.add(0, chars(chars));
            }
            others = factor(others);
            Re result;
            if (others.isEmpty()) {
                result = epsilon ? EPS : EMPTY;
            } else {
                result = others.size() == 1 ? others.get(0) : new Re(Kind.ALT, null, others, 0, 0);
                if (epsilon && !result.isNullable()) {
                    result = repeat(result, 0, 1);
                }
            }
            return result;
        }

        private static void addUnique(List<Re> list, Re item) {
            if (!list.contains(item)) {
                list.add(item);
            }
        }

        /**
         * Factors the common prefixes and suffixes of alternatives: {@code ab|ac} is {@code a(?:b|c)}.
         */
        private static List<Re> factor(List<Re> alternatives) {
            if (alternatives.size() < 2) {
                return alternatives;
            }
            List<Re> byPrefix = groupBy(alternatives, true);
            return groupBy(byPrefix, false);
        }

        private static List<Re> groupBy(List<Re> alternatives, boolean prefix) {
            Map<Re, List<List<Re>>> groups = new LinkedHashMap<>();
            for (Re alternative : alternatives) {
                List<Re> sequence = alternative.asSequence();
                Re key = prefix ? sequence.get(0) : sequence.get(sequence.size() - 1);
                List<List<Re>> group = groups.get(key);
                if (group == null) {
                    group = new ArrayList<>();
                    groups.put(key, group);
                }
                group.add(sequence);
            }
            if (groups.size() == alternatives.size()) {
                return alternatives;
            }
            List<Re> result = new ArrayList<>();
            for (Map.Entry<Re, List<List<Re>>> entry : groups.entrySet()) {
                List<List<Re>> group = entry.getValue();
                if (group.size() == 1) {
                    addUnique(result, concat(group.get(0)));
                    continue;
                }
                List<Re> rests = new ArrayList<>();
                for (List<Re> sequence : group) {
                    rests.add(concat(prefix ? sequence.subList(1, sequence.size())
                            : sequence.subList(0, sequence.size() - 1)));
                }
                Re rest = alt(rests);
                addUnique(result,
                        prefix ? concat(Arrays.asList(entry.getKey(), rest))
                                : concat(Arrays.asList(rest, entry.getKey())));
            }
            return result;
        }

        static Re repeat(Re body, int min, int max) {
            if (max != UNBOUNDED && max < min) {
                throw new IllegalArgumentException("Invalid counts " + min + ", " + max);
            }
            if (body.kind == Kind.EMPTY) {
                return min == 0 ? EPS : EMPTY;
            } else if (body.kind == Kind.EPS || max == 0) {
                return EPS;
            } else if (min == 1 && max == 1) {
                return body;
            } else if (min == 0 && max == 1 && body.isNullable()) {
                return body;
            }
            if (body.kind == Kind.REPEAT && body.min <= 1) {
                // (x{a,b}){c,d} is x{ac,bd} when a is 0 or 1, since the counts have no gaps.
                long newMin = (long) body.min * min;
                long newMax = body.max == UNBOUNDED || max == UNBOUNDED ? UNBOUNDED : (long) body.max * max;
                if (newMin <= MAX_MERGED_COUNT && newMax <= MAX_MERGED_COUNT) {
                    return repeat(body.parts.get(0), (int) newMin, (int) newMax);
                }
            }
            if (body.isNullable() && min > 0) {
                // A part that matches nothing does not need to be there.
                min = 0;
            }
            return new Re(Kind.REPEAT, null, Collections.singletonList(body), min, max);
        }

        @Override
        public boolean equals(Object o) {
            if (this == o) {
                return true;
            }
            if (!(o instanceof Re)) {
                return false;
            }
            Re other = (Re) o;
            return other.hash == hash
                    && other.kind == kind
                    && other.min == min
                    && other.max == max
                    && Objects.equals(other.chars, chars)
                    && other.parts.equals(parts);
        }

        @Override
        public int hashCode() {
            return hash;
        }

        @Override
        public String toString() {
            return PatternWriter.write(toNode(this));
        }
    }

    /**
     * Writes the expression of a DFA as a pattern, with the anchors that are asked for and the names of the Unicode
     * properties that are given.
     */
    static PatternNode anchored(Re re, boolean start, boolean end, PropertyNames names) {
        List<PatternNode> elements = new ArrayList<>();
        if (start) {
            elements.add(PatternNode.Anchor.of(PatternNode.Anchor.Kind.LINE_START, NO_FLAGS));
        }
        PatternNode body = toNode(re, names);
        if (body instanceof PatternNode.Sequence) {
            elements.addAll(((PatternNode.Sequence) body).getElements());
        } else {
            elements.add(body);
        }
        if (end) {
            elements.add(PatternNode.Anchor.of(PatternNode.Anchor.Kind.LINE_END, NO_FLAGS));
        }
        return elements.size() == 1 ? elements.get(0) : PatternNode.Sequence.of(elements, NO_FLAGS);
    }
}
