/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.BitSet;
import java.util.Collections;
import java.util.List;
import software.amazon.smithy.utils.ListUtils;

/**
 * A nondeterministic finite automaton for the strings that a pattern matches as a whole.
 *
 * <p>The automaton has one start state and one accepting state. Its edges are labeled with the set of code points
 * that take the automaton from one state to another, or are epsilon edges that consume nothing. It is built by the
 * analyses that need the subset construction, and then {@link PatternDfa#of(PatternNfa)} builds a {@link PatternDfa}
 * from it.
 *
 * <p>This is for analysis. The matching methods are for testing and for small inputs, and are not optimized.
 */
final class PatternNfa {

    private final List<List<Edge>> edges;
    private final int start;
    private final int accept;

    PatternNfa(List<List<Edge>> edges, int start, int accept) {
        List<List<Edge>> copy = new ArrayList<>(edges.size());
        for (List<Edge> list : edges) {
            copy.add(ListUtils.copyOf(list));
        }
        this.edges = Collections.unmodifiableList(copy);
        this.start = start;
        this.accept = accept;
    }

    /**
     * @return the number of states, which are numbered from 0.
     */
    int getStateCount() {
        return edges.size();
    }

    int getStart() {
        return start;
    }

    int getAccept() {
        return accept;
    }

    /**
     * @param state State to get the edges of.
     * @return the edges that leave the state.
     */
    List<Edge> getEdges(int state) {
        return edges.get(state);
    }

    private static BitSet single(int state) {
        BitSet set = new BitSet();
        set.set(state);
        return set;
    }

    /**
     * Adds to a set of states the states that can be reached without consuming input.
     */
    BitSet closure(BitSet states) {
        BitSet result = (BitSet) states.clone();
        int[] stack = new int[edges.size()];
        int size = 0;
        for (int s = result.nextSetBit(0); s >= 0; s = result.nextSetBit(s + 1)) {
            stack[size++] = s;
        }
        while (size > 0) {
            int state = stack[--size];
            for (Edge edge : edges.get(state)) {
                if (edge.label == null && !result.get(edge.target)) {
                    result.set(edge.target);
                    stack[size++] = edge.target;
                }
            }
        }
        return result;
    }

    @Override
    public String toString() {
        StringBuilder result = new StringBuilder("Nfa(start=").append(start).append(", accept=").append(accept);
        for (int state = 0; state < edges.size(); state++) {
            for (Edge edge : edges.get(state)) {
                result.append("\n  ")
                        .append(state)
                        .append(" -")
                        .append(edge.label == null ? "epsilon" : edge.label.toString())
                        .append("-> ")
                        .append(edge.target);
            }
        }
        return result.append(')').toString();
    }

    /**
     * An edge of the automaton.
     */
    static final class Edge {
        private final PatternCharSet label;
        private final int target;

        Edge(PatternCharSet label, int target) {
            this.label = label;
            this.target = target;
        }

        /**
         * @return the code points that take the automaton along the edge, or null for an epsilon edge.
         */
        PatternCharSet getLabel() {
            return label;
        }

        boolean isEpsilon() {
            return label == null;
        }

        int getTarget() {
            return target;
        }
    }
}
