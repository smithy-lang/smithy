/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.BitSet;
import java.util.Collections;
import java.util.Comparator;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * A deterministic finite automaton for a set of strings, where a string is a sequence of code points.
 *
 * <p>The automaton is complete: every state has a transition for every code point, and the strings that are not
 * accepted end in a state that is not accepting, so complementing it is flipping the accepting states. To not
 * have a transition for each of the 1,114,112 code points, the code points are split into classes that all behave
 * the same in every state, and the transitions are by class.
 *
 * <p>State 0 is the start state. Automata are immutable. Operations that combine two automata make a new one with
 * the classes of both, and {@link #minimize()} merges the classes that behave the same.
 *
 * <p>This is for analysis. The matching method is for testing and small inputs, and is not optimized.
 */
@SmithyUnstableApi
public final class PatternDfa {

    private final PatternCharSet[] classes;
    private final int[][] next;
    private final boolean[] accepting;

    // Ranges of all the classes in order, for finding the class of a code point.
    private final int[] lookupLow;
    private final int[] lookupHigh;
    private final int[] lookupClass;

    private PatternDfa(PatternCharSet[] classes, int[][] next, boolean[] accepting) {
        this.classes = classes;
        this.next = next;
        this.accepting = accepting;

        int count = 0;
        for (PatternCharSet set : classes) {
            count += set.getRangeCount();
        }
        Integer[] order = new Integer[count];
        int[] low = new int[count];
        int[] high = new int[count];
        int[] owner = new int[count];
        int index = 0;
        for (int c = 0; c < classes.length; c++) {
            for (int r = 0; r < classes[c].getRangeCount(); r++) {
                low[index] = classes[c].getRangeLow(r);
                high[index] = classes[c].getRangeHigh(r);
                owner[index] = c;
                order[index] = index;
                index++;
            }
        }
        Arrays.sort(order, new Comparator<Integer>() {
            @Override
            public int compare(Integer a, Integer b) {
                return Integer.compare(low[a], low[b]);
            }
        });
        this.lookupLow = new int[count];
        this.lookupHigh = new int[count];
        this.lookupClass = new int[count];
        for (int i = 0; i < count; i++) {
            lookupLow[i] = low[order[i]];
            lookupHigh[i] = high[order[i]];
            lookupClass[i] = owner[order[i]];
        }
    }

    /**
     * Builds an automaton with the same strings as an NFA with the subset construction.
     *
     * @param nfa Automaton to convert.
     * @param maxStates Maximum number of states.
     * @return the automaton.
     * @throws PatternAnalysisException if the automaton needs more states than the maximum.
     */
    static PatternDfa of(PatternNfa nfa, int maxStates) {
        PatternCharSet[] classes = refine(labels(nfa));
        int[] representatives = new int[classes.length];
        for (int c = 0; c < classes.length; c++) {
            representatives[c] = classes[c].getFirst();
        }

        Map<BitSet, Integer> ids = new HashMap<>();
        List<BitSet> states = new ArrayList<>();
        List<int[]> rows = new ArrayList<>();
        BitSet startSet = new BitSet();
        startSet.set(nfa.getStart());
        BitSet start = nfa.closure(startSet);
        ids.put(start, 0);
        states.add(start);
        for (int s = 0; s < states.size(); s++) {
            BitSet current = states.get(s);
            int[] row = new int[classes.length];
            for (int c = 0; c < classes.length; c++) {
                BitSet target = new BitSet();
                for (int n = current.nextSetBit(0); n >= 0; n = current.nextSetBit(n + 1)) {
                    for (PatternNfa.Edge edge : nfa.getEdges(n)) {
                        if (!edge.isEpsilon() && edge.getLabel().contains(representatives[c])) {
                            target.set(edge.getTarget());
                        }
                    }
                }
                target = nfa.closure(target);
                Integer id = ids.get(target);
                if (id == null) {
                    if (states.size() >= maxStates) {
                        throw new PatternAnalysisException(
                                "The pattern needs more than " + maxStates + " states to be analyzed",
                                null,
                                true);
                    }
                    id = states.size();
                    ids.put(target, id);
                    states.add(target);
                }
                row[c] = id;
            }
            rows.add(row);
        }

        boolean[] accepting = new boolean[states.size()];
        for (int s = 0; s < accepting.length; s++) {
            accepting[s] = states.get(s).get(nfa.getAccept());
        }
        return new PatternDfa(classes, rows.toArray(new int[0][]), accepting);
    }

    /**
     * Checks if an NFA accepts every string, like {@code of(nfa, maxStates).complement().isEmpty()}, but stops at the
     * first set of states that does not accept, which most automata reach after a few steps, instead of building the
     * whole automaton.
     *
     * @param nfa Automaton to check.
     * @param maxStates Maximum number of sets of states to visit.
     * @return true if every string is accepted.
     * @throws PatternAnalysisException if every set visited accepts and there are more than the maximum.
     */
    static boolean acceptsEverything(PatternNfa nfa, int maxStates) {
        PatternCharSet[] classes = refine(labels(nfa));
        int[] representatives = new int[classes.length];
        for (int c = 0; c < classes.length; c++) {
            representatives[c] = classes[c].getFirst();
        }
        Set<BitSet> seen = new HashSet<>();
        List<BitSet> pending = new ArrayList<>();
        BitSet startSet = new BitSet();
        startSet.set(nfa.getStart());
        BitSet start = nfa.closure(startSet);
        seen.add(start);
        pending.add(start);
        for (int s = 0; s < pending.size(); s++) {
            BitSet current = pending.get(s);
            if (!current.get(nfa.getAccept())) {
                return false;
            }
            for (int c = 0; c < classes.length; c++) {
                BitSet target = new BitSet();
                for (int n = current.nextSetBit(0); n >= 0; n = current.nextSetBit(n + 1)) {
                    for (PatternNfa.Edge edge : nfa.getEdges(n)) {
                        if (!edge.isEpsilon() && edge.getLabel().contains(representatives[c])) {
                            target.set(edge.getTarget());
                        }
                    }
                }
                target = nfa.closure(target);
                if (!target.get(nfa.getAccept())) {
                    return false;
                }
                if (seen.add(target)) {
                    if (pending.size() >= maxStates) {
                        throw new PatternAnalysisException(
                                "The pattern needs more than " + maxStates + " states to be analyzed",
                                null,
                                true);
                    }
                    pending.add(target);
                }
            }
        }
        return true;
    }

    /**
     * Builds an automaton for the strings that satisfy a {@code @pattern} trait with the pattern, which are the strings
     * where the pattern matches somewhere.
     *
     * <p>This supports anchors and lookarounds, so the result is an automaton without lookarounds for a pattern that
     * has them. The strings are the ones for which {@link java.util.regex.Matcher#find()} finds a match, except that {@code $}
     * matches only at the end of the input (like {@code \z} and like ECMA 262, and not also before a final line
     * terminator like in Java), and {@code \b} and {@code \B} use the ASCII word characters {@code [A-Za-z0-9_]}, like
     * ECMA 262 and Java 21 and later (with {@code UNICODE_CHARACTER_CLASS}, the word characters of {@code \w} with
     * that flag, like Java). Code points are read as code points everywhere, while Java reads lookbehinds over
     * supplementary code points by chars, and can start {@code find()} inside of a surrogate pair. Without
     * {@code UNICODE_CHARACTER_CLASS}, Java also counts a non-spacing mark after a letter or a digit as a word
     * character for {@code \b}, and in Java 8 {@code \R} is atomic.
     *
     * <p>Backreferences, atomic groups, possessive quantifiers, the {@code MULTILINE} and {@code CANON_EQ} flags, a
     * lookbehind inside of a lookahead, and a lookahead inside of a lookbehind are not supported, and neither is a group
     * repeated more than once that can match the empty string only with an anchor or a lookaround, like
     * {@code (\s|\B){2}}, since Java ends such a loop after an empty iteration, even below the minimum.
     *
     * @param root Root of the pattern.
     * @param maxStates Maximum number of states of the automaton and of the automata of the lookarounds. It
     *   also limits the work, to 50,000 edges of the NFA followed for each state of the limit, and 500 million at
     *   most, about 7 s in Java 8.
     * @return the automaton.
     * @throws PatternAnalysisException if the pattern has a construct that is not supported or needs too many
     *   states, or too much work.
     */
    public static PatternDfa ofPattern(PatternNode root, int maxStates) {
        try {
            return PatternMatchDfaBuilder.build(root, maxStates);
        } catch (StackOverflowError e) {
            throw new PatternAnalysisException("The pattern is nested too deeply to be analyzed", root);
        }
    }

    static PatternDfa create(PatternCharSet[] classes, int[][] next, boolean[] accepting) {
        return new PatternDfa(classes, next, accepting);
    }

    /**
     * @return true if adding any string to the end of an accepted string gives an accepted string.
     */
    boolean acceptsAllExtensions() {
        for (int state = 0; state < accepting.length; state++) {
            if (accepting[state]) {
                for (int target : next[state]) {
                    if (!accepting[target]) {
                        return false;
                    }
                }
            }
        }
        return true;
    }

    /**
     * @return an automaton for the accepted strings that have no shorter accepted string at their start.
     */
    PatternDfa withoutLongerMatches() {
        // A new state that rejects everything.
        int dead = accepting.length;
        int[][] rows = new int[accepting.length + 1][];
        for (int state = 0; state < accepting.length; state++) {
            rows[state] = accepting[state] ? filled(classes.length, dead) : next[state].clone();
        }
        rows[dead] = filled(classes.length, dead);
        boolean[] accepts = Arrays.copyOf(accepting, accepting.length + 1);
        return new PatternDfa(classes, rows, accepts);
    }

    private static int[] filled(int length, int value) {
        int[] result = new int[length];
        Arrays.fill(result, value);
        return result;
    }

    /**
     * @param maxStates Maximum number of states.
     * @return an automaton for the accepted strings written backwards.
     * @throws PatternAnalysisException if the result needs more states than the maximum.
     */
    PatternDfa reverse(int maxStates) {
        int n = accepting.length;
        List<List<PatternNfa.Edge>> edges = new ArrayList<>(n + 1);
        for (int state = 0; state <= n; state++) {
            edges.add(new ArrayList<PatternNfa.Edge>());
        }
        for (int state = 0; state < n; state++) {
            Map<Integer, PatternCharSet.Builder> byTarget = new HashMap<>();
            for (int c = 0; c < classes.length; c++) {
                PatternCharSet.Builder builder = byTarget.get(next[state][c]);
                if (builder == null) {
                    builder = PatternCharSet.builder();
                    byTarget.put(next[state][c], builder);
                }
                builder.add(classes[c]);
            }
            for (Map.Entry<Integer, PatternCharSet.Builder> entry : byTarget.entrySet()) {
                edges.get(entry.getKey()).add(new PatternNfa.Edge(entry.getValue().build(), state));
            }
            if (accepting[state]) {
                edges.get(n).add(new PatternNfa.Edge(null, state));
            }
        }
        return of(new PatternNfa(edges, n, 0), maxStates);
    }

    private static List<PatternCharSet> labels(PatternNfa nfa) {
        Set<PatternCharSet> labels = new HashSet<>();
        for (int s = 0; s < nfa.getStateCount(); s++) {
            for (PatternNfa.Edge edge : nfa.getEdges(s)) {
                if (!edge.isEpsilon()) {
                    labels.add(edge.getLabel());
                }
            }
        }
        return new ArrayList<>(labels);
    }

    /**
     * Splits all the code points into classes so that each of the sets is a union of classes.
     */
    static PatternCharSet[] refine(List<PatternCharSet> sets) {
        List<PatternCharSet> partition = new ArrayList<>();
        partition.add(PatternCharSet.FULL);
        for (PatternCharSet set : sets) {
            List<PatternCharSet> refined = new ArrayList<>(partition.size() + 1);
            for (PatternCharSet part : partition) {
                PatternCharSet inside = part.intersection(set);
                if (inside.isEmpty()) {
                    refined.add(part);
                } else {
                    refined.add(inside);
                    PatternCharSet outside = part.subtract(set);
                    if (!outside.isEmpty()) {
                        refined.add(outside);
                    }
                }
            }
            partition = refined;
        }
        return partition.toArray(new PatternCharSet[0]);
    }

    /**
     * @return the number of states, which are numbered from 0. State 0 is the start state.
     */
    public int getStateCount() {
        return accepting.length;
    }

    public boolean isAccepting(int state) {
        return accepting[state];
    }

    /**
     * @return the number of classes of code points. The classes are disjoint and have all the code points.
     */
    public int getClassCount() {
        return classes.length;
    }

    /**
     * @param index Index of the class.
     * @return the code points of the class, which behave the same in all the states.
     */
    public PatternCharSet getClassSet(int index) {
        return classes[index];
    }

    /**
     * @param state Source state.
     * @param classIndex Index of the class of code points.
     * @return the state the automaton goes to when it is in the state and sees a code point of the class.
     */
    public int getTarget(int state, int classIndex) {
        return next[state][classIndex];
    }

    /**
     * Checks if the automaton accepts a string, as a sequence of code points.
     *
     * @param input String to check.
     * @return true if the automaton accepts it.
     */
    boolean accepts(CharSequence input) {
        int state = 0;
        for (int i = 0; i < input.length();) {
            int codePoint = Character.codePointAt(input, i);
            i += Character.charCount(codePoint);
            state = next[state][classOf(codePoint)];
        }
        return accepting[state];
    }

    private int classOf(int codePoint) {
        int low = 0;
        int high = lookupLow.length - 1;
        while (low <= high) {
            int mid = (low + high) >>> 1;
            if (codePoint < lookupLow[mid]) {
                high = mid - 1;
            } else if (codePoint > lookupHigh[mid]) {
                low = mid + 1;
            } else {
                return lookupClass[mid];
            }
        }
        throw new IllegalStateException("The classes do not have the code point " + codePoint);
    }

    /**
     * @return true if the automaton accepts no string.
     */
    public boolean isEmpty() {
        boolean[] seen = new boolean[accepting.length];
        Deque<Integer> pending = new ArrayDeque<>();
        pending.push(0);
        seen[0] = true;
        while (!pending.isEmpty()) {
            int state = pending.pop();
            if (accepting[state]) {
                return false;
            }
            for (int target : next[state]) {
                if (!seen[target]) {
                    seen[target] = true;
                    pending.push(target);
                }
            }
        }
        return true;
    }

    /**
     * @return an automaton that accepts the strings this one does not accept.
     */
    public PatternDfa complement() {
        boolean[] flipped = new boolean[accepting.length];
        for (int i = 0; i < flipped.length; i++) {
            flipped[i] = !accepting[i];
        }
        return new PatternDfa(classes, next, flipped);
    }

    /**
     * Makes an automaton for the strings that both automata accept.
     *
     * @param other Other automaton.
     * @param maxStates Maximum number of states.
     * @return the automaton.
     * @throws PatternAnalysisException if the result needs more states than the maximum.
     */
    public PatternDfa intersect(PatternDfa other, int maxStates) {
        return combine(other, Operation.AND, maxStates);
    }

    /**
     * Checks if both automata accept the same strings.
     *
     * @param other Other automaton.
     * @param maxStates Maximum number of states of the automata that are built to compare them.
     * @return true if both automata accept the same strings.
     * @throws PatternAnalysisException if the comparison needs more states than the maximum.
     */
    public boolean isEquivalentTo(PatternDfa other, int maxStates) {
        return combine(other, Operation.AND_NOT, maxStates).isEmpty()
                && other.combine(this, Operation.AND_NOT, maxStates).isEmpty();
    }

    private enum Operation {
        AND {
            @Override
            boolean apply(boolean a, boolean b) {
                return a && b;
            }
        },
        AND_NOT {
            @Override
            boolean apply(boolean a, boolean b) {
                return a && !b;
            }
        };

        abstract boolean apply(boolean a, boolean b);
    }

    private PatternDfa combine(PatternDfa other, Operation operation, int maxStates) {
        // The classes of the result are the non-empty intersections of a class of each one.
        List<PatternCharSet> newClasses = new ArrayList<>();
        List<int[]> origins = new ArrayList<>();
        for (int i = 0; i < classes.length; i++) {
            for (int j = 0; j < other.classes.length; j++) {
                PatternCharSet common = classes[i].intersection(other.classes[j]);
                if (!common.isEmpty()) {
                    newClasses.add(common);
                    origins.add(new int[] {i, j});
                }
            }
        }

        Map<Long, Integer> ids = new HashMap<>();
        List<int[]> pairs = new ArrayList<>();
        List<int[]> rows = new ArrayList<>();
        ids.put(0L, 0);
        pairs.add(new int[] {0, 0});
        for (int s = 0; s < pairs.size(); s++) {
            int[] pair = pairs.get(s);
            int[] row = new int[newClasses.size()];
            for (int c = 0; c < row.length; c++) {
                int[] origin = origins.get(c);
                int a = next[pair[0]][origin[0]];
                int b = other.next[pair[1]][origin[1]];
                long key = ((long) a << 32) | b;
                Integer id = ids.get(key);
                if (id == null) {
                    if (pairs.size() >= maxStates) {
                        throw new PatternAnalysisException(
                                "The pattern needs more than " + maxStates + " states to be analyzed",
                                null,
                                true);
                    }
                    id = pairs.size();
                    ids.put(key, id);
                    pairs.add(new int[] {a, b});
                }
                row[c] = id;
            }
            rows.add(row);
        }

        boolean[] accepting = new boolean[pairs.size()];
        for (int s = 0; s < accepting.length; s++) {
            int[] pair = pairs.get(s);
            accepting[s] = operation.apply(this.accepting[pair[0]], other.accepting[pair[1]]);
        }
        return new PatternDfa(newClasses.toArray(new PatternCharSet[0]), rows.toArray(new int[0][]), accepting);
    }

    /**
     * Makes the smallest automaton that accepts the same strings. The result has the fewest states, the classes of
     * code points that behave the same are merged, and states and classes are in a canonical order, so two
     * automata for the same strings have the same states and transitions.
     *
     * @return the minimal automaton.
     */
    public PatternDfa minimize() {
        int stateCount = accepting.length;
        int[] block = new int[stateCount];
        int blocks = equivalentStates(block);

        // One state for each block, with the transitions of any of its states.
        int[] blockRepresentative = new int[blocks];
        Arrays.fill(blockRepresentative, -1);
        for (int s = 0; s < stateCount; s++) {
            if (blockRepresentative[block[s]] < 0) {
                blockRepresentative[block[s]] = s;
            }
        }
        int[][] blockNext = new int[blocks][classes.length];
        boolean[] blockAccepting = new boolean[blocks];
        for (int b = 0; b < blocks; b++) {
            int representative = blockRepresentative[b];
            blockAccepting[b] = accepting[representative];
            for (int c = 0; c < classes.length; c++) {
                blockNext[b][c] = block[next[representative][c]];
            }
        }

        // Merge the classes that go to the same state from every state. Order the merged classes by their first code
        // point.
        Map<List<Integer>, List<Integer>> columns = new HashMap<>();
        for (int c = 0; c < classes.length; c++) {
            List<Integer> column = new ArrayList<>(blocks);
            for (int b = 0; b < blocks; b++) {
                column.add(blockNext[b][c]);
            }
            List<Integer> members = columns.get(column);
            if (members == null) {
                members = new ArrayList<>();
                columns.put(column, members);
            }
            members.add(c);
        }
        List<PatternCharSet> mergedClasses = new ArrayList<>();
        final Map<PatternCharSet, List<Integer>> membersByClass = new HashMap<>();
        for (List<Integer> members : columns.values()) {
            PatternCharSet.Builder builder = PatternCharSet.builder();
            for (int member : members) {
                builder.add(classes[member]);
            }
            PatternCharSet merged = builder.build();
            mergedClasses.add(merged);
            membersByClass.put(merged, members);
        }
        Collections.sort(mergedClasses, new Comparator<PatternCharSet>() {
            @Override
            public int compare(PatternCharSet a, PatternCharSet b) {
                return Integer.compare(a.getFirst(), b.getFirst());
            }
        });

        // Number the states in the order a walk from the start finds them, trying the classes in order.
        int[] newId = new int[blocks];
        Arrays.fill(newId, -1);
        List<Integer> order = new ArrayList<>();
        newId[block[0]] = 0;
        order.add(block[0]);
        for (int i = 0; i < order.size(); i++) {
            int b = order.get(i);
            for (PatternCharSet merged : mergedClasses) {
                int target = blockNext[b][membersByClass.get(merged).get(0)];
                if (newId[target] < 0) {
                    newId[target] = order.size();
                    order.add(target);
                }
            }
        }

        int[][] resultNext = new int[order.size()][mergedClasses.size()];
        boolean[] resultAccepting = new boolean[order.size()];
        for (int i = 0; i < order.size(); i++) {
            int b = order.get(i);
            resultAccepting[i] = blockAccepting[b];
            for (int c = 0; c < mergedClasses.size(); c++) {
                resultNext[i][c] = newId[blockNext[b][membersByClass.get(mergedClasses.get(c)).get(0)]];
            }
        }
        return new PatternDfa(mergedClasses.toArray(new PatternCharSet[0]), resultNext, resultAccepting);
    }

    /**
     * Finds the blocks of states that accept the same strings, by Hopcroft's algorithm, which takes
     * O(classes x states x log(states)). Refining all the blocks until nothing changes takes a round for each state
     * of a chain like {@code a{4000}}, which is quadratic.
     *
     * @param block Filled with the block of each state.
     * @return the number of blocks.
     */
    private int equivalentStates(int[] block) {
        int stateCount = accepting.length;
        int classCount = classes.length;

        // The states that go to each state with each class, in the slice of sources from offsets[c][t] to
        // offsets[c][t + 1].
        int[][] offsets = new int[classCount][stateCount + 1];
        int[][] sources = new int[classCount][stateCount];
        for (int c = 0; c < classCount; c++) {
            int[] offset = offsets[c];
            for (int s = 0; s < stateCount; s++) {
                offset[next[s][c] + 1]++;
            }
            for (int t = 0; t < stateCount; t++) {
                offset[t + 1] += offset[t];
            }
            int[] fill = Arrays.copyOf(offset, stateCount);
            for (int s = 0; s < stateCount; s++) {
                sources[c][fill[next[s][c]]++] = s;
            }
        }

        // The states of a block are elements[start[b]] to elements[end[b] - 1], and the ones that were marked are
        // at the start of the block.
        int[] elements = new int[stateCount];
        int[] position = new int[stateCount];
        int[] start = new int[stateCount];
        int[] end = new int[stateCount];
        int[] marked = new int[stateCount];
        int blocks = 0;
        int index = 0;
        for (int pass = 0; pass < 2; pass++) {
            int first = index;
            for (int s = 0; s < stateCount; s++) {
                if (accepting[s] == (pass == 1)) {
                    elements[index] = s;
                    position[s] = index;
                    block[s] = blocks;
                    index++;
                }
            }
            if (index > first) {
                start[blocks] = first;
                end[blocks] = index;
                blocks++;
            }
        }

        // The splitters that are pending, as block * classCount + class.
        boolean[] pending = new boolean[stateCount * classCount];
        int[] work = new int[Math.max(16, classCount)];
        int workSize = 0;
        if (blocks == 2) {
            int smaller = end[0] - start[0] <= end[1] - start[1] ? 0 : 1;
            for (int c = 0; c < classCount; c++) {
                pending[smaller * classCount + c] = true;
                work[workSize++] = smaller * classCount + c;
            }
        }

        int[] predecessors = new int[stateCount];
        int[] touched = new int[stateCount];
        while (workSize > 0) {
            int splitter = work[--workSize];
            pending[splitter] = false;
            int splitterBlock = splitter / classCount;
            int c = splitter % classCount;
            int count = 0;
            for (int i = start[splitterBlock]; i < end[splitterBlock]; i++) {
                int target = elements[i];
                for (int j = offsets[c][target]; j < offsets[c][target + 1]; j++) {
                    predecessors[count++] = sources[c][j];
                }
            }
            int touchedCount = 0;
            for (int i = 0; i < count; i++) {
                int s = predecessors[i];
                int b = block[s];
                if (marked[b] == 0) {
                    touched[touchedCount++] = b;
                }
                // Swap the state with the first one that is not marked in its block.
                int to = start[b] + marked[b];
                int other = elements[to];
                elements[position[s]] = other;
                position[other] = position[s];
                elements[to] = s;
                position[s] = to;
                marked[b]++;
            }
            for (int i = 0; i < touchedCount; i++) {
                int b = touched[i];
                int split = start[b] + marked[b];
                marked[b] = 0;
                if (split == end[b]) {
                    continue;
                }
                // The marked states are a new block.
                int added = blocks++;
                start[added] = start[b];
                end[added] = split;
                start[b] = split;
                for (int j = start[added]; j < end[added]; j++) {
                    block[elements[j]] = added;
                }
                boolean addedIsSmaller = end[added] - start[added] <= end[b] - start[b];
                for (int d = 0; d < classCount; d++) {
                    int key;
                    if (pending[b * classCount + d]) {
                        key = added * classCount + d;
                    } else {
                        key = (addedIsSmaller ? added : b) * classCount + d;
                    }
                    if (!pending[key]) {
                        pending[key] = true;
                        if (workSize == work.length) {
                            work = Arrays.copyOf(work, work.length * 2);
                        }
                        work[workSize++] = key;
                    }
                }
            }
        }
        return blocks;
    }

    @Override
    public String toString() {
        StringBuilder result = new StringBuilder("Dfa(");
        result.append(accepting.length).append(" states, ").append(classes.length).append(" classes");
        for (int s = 0; s < accepting.length; s++) {
            result.append("\n  ").append(s).append(accepting[s] ? " (accepting)" : "");
            for (int c = 0; c < classes.length; c++) {
                result.append("\n    ").append(classes[c]).append(" -> ").append(next[s][c]);
            }
        }
        return result.append(')').toString();
    }
}
