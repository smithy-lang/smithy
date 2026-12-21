/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * An automaton without epsilon edges (a Glushkov automaton) whose parallel edges are kept, built from the nodes of a
 * pattern to count the different ways a backtracking engine can match the same text.
 *
 * <p>State 0 is the start state, and each other state is a position in the pattern that consumes one code point,
 * a literal or a class. An edge into a state consumes the code points of that state. Unlike a set of edges, the
 * edges of a state are a list, and an edge that can be reached in two ways in the pattern is twice in the list. This is
 * what makes {@code (a*)*} ambiguous: the position {@code a} follows itself because of the inner loop and because of the
 * outer loop, and a backtracking engine tries both.
 *
 * <p>Constructs that are not positions are approximated:
 * <ul>
 * <li>Start anchors, word boundaries and lookarounds consume nothing and are epsilon (a lookaround body is analyzed
 * on its own). End anchors like {@code $} are positions without code points that can only be reached at the end of
 * the input, so the ambiguity of what comes before them is kept: the engine does not stop there, it backtracks.
 * A final state after a word boundary, a lookbehind or a backreference, which can fail, is guarded (see
 * {@link #isGuarded(int)}), so the ambiguity before it is kept too.</li>
 * <li>An iteration of a loop that matches nothing is not counted, since the engines stop it.</li>
 * <li>A counted quantifier with a large count is expanded for a small number of copies and then becomes a loop.</li>
 * <li>Backreferences are ignored, as if they matched the empty string. This is a heuristic: a backreference only
 * restricts what can match, so the ambiguity of the rest of the pattern is still there.</li>
 * <li>Atomic groups and possessive quantifiers are built as if they were not atomic, and each one is recorded as a
 * region, so the analysis can find out if an ambiguity inside of it is a risk. This is a heuristic.</li>
 * </ul>
 */
final class PatternAmbiguityGraph {

    /** The most states of a graph. */
    static final int MAX_STATES = 1000;

    /** The most edges of a graph. */
    private static final int MAX_EDGES = 1_000_000;

    /** A counted quantifier with a bigger count is not expanded exactly, by default. */
    static final int DEFAULT_EXPAND_LIMIT = 32;

    private final List<PatternCharSet> labels = new ArrayList<>();
    private final List<Integer> offsets = new ArrayList<>();
    private final List<List<Integer>> successors = new ArrayList<>();
    // For each edge, true if the engine prefers to end the part of the pattern the edge goes into, as for a lazy
    // quantifier, over taking the edge.
    private final List<List<Boolean>> lazyEdges = new ArrayList<>();
    private int edgeCount;
    private boolean approximate;
    private boolean backreferencesIgnored;
    private int expandLimit = DEFAULT_EXPAND_LIMIT;

    // Atomic groups and possessive quantifiers. The region of a state is the innermost one that has it, or -1.
    private final List<Integer> regionOfState = new ArrayList<>();
    private final List<Integer> regionParents = new ArrayList<>();
    private final List<PatternNode> regionBodies = new ArrayList<>();
    private final List<PatternNode> regionKeys = new ArrayList<>();
    private int currentRegion = -1;

    private final List<Integer> finalStates = new ArrayList<>();
    private boolean startIsFinal;
    // The final states that only end a match when an assertion after them holds, see isGuarded.
    private final Set<Integer> guardedStates = new HashSet<>();
    private boolean startIsGuarded;
    // The states with an edge that goes through an assertion after them, as the loop in ^(?:\w+(?<=a))*.
    private final Set<Integer> passGuard = new HashSet<>();
    private final List<Boolean> endPositions = new ArrayList<>();

    /**
     * The first and last positions of a part of the pattern, as lists where a position repeats if it can be reached in
     * more than one way.
     */
    private static final class Info {
        private final List<Integer> first = new ArrayList<>();
        // For each first position, true if the engine prefers to match the part as empty over starting it there.
        // It only means something when the part is nullable.
        private final List<Boolean> firstLazy = new ArrayList<>();
        private final List<Integer> last = new ArrayList<>();
        // For each last position, true if the part only ends there when an assertion after it holds.
        private final List<Boolean> lastGuarded = new ArrayList<>();
        private boolean nullable;
        // True if the part only matches empty when an assertion in it holds.
        private boolean guarded;

        void addLast(int state, boolean guarded) {
            last.add(state);
            lastGuarded.add(guarded);
        }

        void addLasts(Info other, boolean guarded) {
            for (int i = 0; i < other.last.size(); i++) {
                addLast(other.last.get(i), guarded || other.lastGuarded.get(i));
            }
        }

        void addFirst(int state, boolean lazy) {
            first.add(state);
            firstLazy.add(lazy);
        }

        void addFirsts(Info other, boolean lazy) {
            first.addAll(other.first);
            if (lazy) {
                for (int i = 0; i < other.first.size(); i++) {
                    firstLazy.add(true);
                }
            } else {
                firstLazy.addAll(other.firstLazy);
            }
        }
    }

    /**
     * Builds the graph of a node.
     *
     * @param root Node to build the graph for.
     * @param searchFromAnyPosition True if the start of the pattern is not anchored.
     * @param successEndsMatch True if reaching the end of the pattern is a match, false if it must also be at the end
     *   of the input.
     * @param expandLimit The biggest count of a counted quantifier that is expanded to copies, bigger ones are loops.
     */
    static PatternAmbiguityGraph build(
            PatternNode root,
            boolean searchFromAnyPosition,
            boolean successEndsMatch,
            int expandLimit
    ) {
        PatternAmbiguityGraph graph = new PatternAmbiguityGraph();
        graph.expandLimit = expandLimit;
        // State 0.
        graph.newState(PatternCharSet.FULL, -1);
        Visitor visitor = graph.new Visitor();
        Info info = root.accept(visitor);
        if (!successEndsMatch) {
            info = graph.concat(info, graph.endPosition(-1));
        }
        for (int i = 0; i < info.first.size(); i++) {
            graph.addEdge(0, info.first.get(i), info.firstLazy.get(i));
        }
        graph.startIsFinal = info.nullable;
        // Heuristic: an assertion at the start, as in \b[a-z]+\b, limits the positions the engine starts at, which the
        // graph does not model, so the ambiguity before the assertions at the end would be counted from positions
        // that cannot start a match. The final states of such a pattern are not guarded.
        boolean guards = !searchFromAnyPosition || !startsWithAssertion(root);
        graph.startIsGuarded = guards && info.nullable && info.guarded;
        // A pattern that can match the empty string matches at the first position, so it is not tried at others.
        if (searchFromAnyPosition && (!graph.startIsFinal || graph.startIsGuarded)) {
            graph.addEdge(0, 0, false);
        }
        Set<Integer> unguarded = new HashSet<>();
        for (int i = 0; i < info.last.size(); i++) {
            int last = info.last.get(i);
            if (!graph.finalStates.contains(last)) {
                graph.finalStates.add(last);
            }
            if (!guards || !info.lastGuarded.get(i) || graph.passGuard.contains(last)) {
                unguarded.add(last);
            }
        }
        for (int last : graph.finalStates) {
            if (!unguarded.contains(last)) {
                graph.guardedStates.add(last);
            }
        }
        // At a final state the engine can stop with a match. It first takes the edges it prefers to stopping, as for
        // a greedy quantifier, and stops when they fail, so those are kept. It never takes the edges it likes less
        // than stopping, as for a lazy quantifier, so those are dropped. The analysis does not count an ambiguity
        // through a final state, since the engine does not backtrack past one.
        if (graph.startIsFinal && !graph.startIsGuarded) {
            graph.dropLazyEdges(0);
        }
        for (int state : graph.finalStates) {
            if (!graph.guardedStates.contains(state)) {
                graph.dropLazyEdges(state);
            }
        }
        return graph;
    }

    /**
     * @return true if a node starts with an assertion that can fail, see {@link #isGuarded(int)}.
     */
    private static boolean startsWithAssertion(PatternNode node) {
        if (isAssertion(node)) {
            return true;
        } else if (node instanceof PatternNode.Sequence) {
            for (PatternNode element : node.getChildren()) {
                if (isAssertion(element)) {
                    return true;
                } else if (!(element instanceof PatternNode.Anchor) && !(element instanceof PatternNode.Group
                        && isLookahead(((PatternNode.Group) element).getKind()))) {
                    return startsWithAssertion(element);
                }
            }
            return false;
        } else if (node instanceof PatternNode.Alternation) {
            for (PatternNode alternative : node.getChildren()) {
                if (!startsWithAssertion(alternative)) {
                    return false;
                }
            }
            return !node.getChildren().isEmpty();
        } else if (node instanceof PatternNode.Group) {
            PatternNode.Group.Kind kind = ((PatternNode.Group) node).getKind();
            return (kind == PatternNode.Group.Kind.CAPTURING || kind == PatternNode.Group.Kind.NAMED_CAPTURING
                    || kind == PatternNode.Group.Kind.NON_CAPTURING)
                    && startsWithAssertion(((PatternNode.Group) node).getBody());
        }
        return false;
    }

    private static boolean isAssertion(PatternNode node) {
        if (node instanceof PatternNode.Backreference) {
            return true;
        } else if (node instanceof PatternNode.Anchor) {
            PatternNode.Anchor.Kind kind = ((PatternNode.Anchor) node).getKind();
            return kind == PatternNode.Anchor.Kind.WORD_BOUNDARY || kind == PatternNode.Anchor.Kind.NOT_WORD_BOUNDARY;
        } else if (node instanceof PatternNode.Group) {
            PatternNode.Group.Kind kind = ((PatternNode.Group) node).getKind();
            return kind == PatternNode.Group.Kind.LOOKBEHIND || kind == PatternNode.Group.Kind.NEGATIVE_LOOKBEHIND;
        }
        return false;
    }

    private static boolean isLookahead(PatternNode.Group.Kind kind) {
        return kind == PatternNode.Group.Kind.LOOKAHEAD || kind == PatternNode.Group.Kind.NEGATIVE_LOOKAHEAD;
    }

    int getEdgeCount() {
        return edgeCount;
    }

    int getStateCount() {
        return labels.size();
    }

    PatternCharSet getLabel(int state) {
        return labels.get(state);
    }

    /**
     * @return the offset in the pattern of the node a state is for, or -1 for the start state.
     */
    int getOffset(int state) {
        return offsets.get(state);
    }

    /**
     * @return the states that follow a state, with a state repeated for each way it can follow it.
     */
    int[] getSuccessors(int state) {
        List<Integer> list = successors.get(state);
        int[] result = new int[list.size()];
        for (int i = 0; i < result.length; i++) {
            result[i] = list.get(i);
        }
        return result;
    }

    boolean isFinal(int state) {
        return state == 0 ? startIsFinal : finalStates.contains(state);
    }

    /**
     * Checks if a final state only ends a match when a zero-width assertion after it holds, like a lookbehind,
     * {@code \b}, {@code \B} or a backreference, as for {@code a} in {@code ^(?:a|a)*(?<=b)}. The engine
     * backtracks past such a state when the assertion fails, so it is not a place where the engine stops. A state with
     * an edge that goes on past the assertion, as in the loop of {@code ^(?:\w+(?<=a))*}, is not guarded: the ways
     * to reach it again go through the assertion, so where they hold the engine has a match to stop with.
     *
     * @param state A final state.
     * @return true if the state is guarded.
     */
    boolean isGuarded(int state) {
        return state == 0 ? startIsGuarded : guardedStates.contains(state);
    }

    /**
     * @return true if the state is an end anchor, like {@code $}. It consumes nothing and can only be reached at the end
     *   of the input, so it has no code points, and an edge into it is an epsilon edge that is taken at the end.
     */
    boolean isEndPosition(int state) {
        return endPositions.get(state);
    }

    boolean isApproximate() {
        return approximate;
    }

    boolean hasIgnoredBackreferences() {
        return backreferencesIgnored;
    }

    boolean isExpandLimitReduced() {
        return expandLimit < DEFAULT_EXPAND_LIMIT;
    }

    int getRegionCount() {
        return regionBodies.size();
    }

    /**
     * @return the innermost atomic region of a state, or -1.
     */
    int getRegion(int state) {
        return regionOfState.get(state);
    }

    int getRegionParent(int region) {
        return regionParents.get(region);
    }

    /**
     * @return the node to analyze on its own to find out if the ambiguity inside of a region is a risk.
     */
    PatternNode getRegionBody(int region) {
        return regionBodies.get(region);
    }

    /**
     * @return the node of the pattern that a region is for, the same for each copy of it, so the result of the
     *   analysis of its body can be kept.
     */
    PatternNode getRegionKey(int region) {
        return regionKeys.get(region);
    }

    private int newState(PatternCharSet label, int offset) {
        if (labels.size() >= MAX_STATES) {
            throw new PatternAnalysisException(
                    "The pattern has more than " + MAX_STATES + " positions to be analyzed for backtracking",
                    null,
                    true);
        }
        regionOfState.add(currentRegion);
        endPositions.add(false);
        labels.add(label);
        offsets.add(offset);
        successors.add(new ArrayList<>());
        lazyEdges.add(new ArrayList<>());
        return labels.size() - 1;
    }

    private void addEdge(int from, int to, boolean lazy) {
        if (++edgeCount > MAX_EDGES) {
            throw new PatternAnalysisException(
                    "The pattern has too many edges to be analyzed for backtracking",
                    null,
                    true);
        }
        successors.get(from).add(to);
        lazyEdges.get(from).add(lazy);
    }

    private void dropLazyEdges(int state) {
        List<Integer> targets = successors.get(state);
        List<Boolean> lazy = lazyEdges.get(state);
        for (int i = targets.size() - 1; i >= 0; i--) {
            if (lazy.get(i)) {
                targets.remove(i);
                lazy.remove(i);
            }
        }
    }

    private Info epsilon() {
        Info info = new Info();
        info.nullable = true;
        return info;
    }

    /**
     * A zero-width assertion that can fail, see {@link #isGuarded(int)}.
     */
    private Info assertion() {
        Info info = epsilon();
        info.guarded = true;
        return info;
    }

    /**
     * A position for an end anchor, see {@link #isEndPosition(int)}.
     */
    private Info endPosition(int offset) {
        Info info = position(PatternCharSet.EMPTY, offset);
        endPositions.set(info.first.get(0), true);
        return info;
    }

    private Info position(PatternCharSet label, int offset) {
        int state = newState(label, offset);
        Info info = new Info();
        info.addFirst(state, false);
        info.addLast(state, false);
        return info;
    }

    private Info concat(Info a, Info b) {
        if (a == null) {
            return b;
        }
        for (int j = 0; j < a.last.size(); j++) {
            int last = a.last.get(j);
            for (int i = 0; i < b.first.size(); i++) {
                addEdge(last, b.first.get(i), b.firstLazy.get(i));
            }
            if (a.lastGuarded.get(j) && !b.first.isEmpty()) {
                passGuard.add(last);
            }
        }
        Info result = new Info();
        result.addFirsts(a, false);
        if (a.nullable) {
            result.addFirsts(b, false);
        }
        result.addLasts(b, false);
        if (b.nullable) {
            result.addLasts(a, b.guarded);
        }
        result.nullable = a.nullable && b.nullable;
        result.guarded = result.nullable && (a.guarded || b.guarded);
        return result;
    }

    private Info optional(Info e, boolean lazy) {
        Info result = new Info();
        addOptionalFirsts(result, e, lazy);
        result.addLasts(e, false);
        result.nullable = true;
        return result;
    }

    /**
     * Adds the first positions of a part that can be skipped. A lazy one prefers to skip it, and a greedy one prefers
     * to enter it, so only a part that can match empty itself prefers that, for its own reasons.
     */
    private static void addOptionalFirsts(Info result, Info e, boolean lazy) {
        if (lazy || e.nullable) {
            result.addFirsts(e, lazy);
        } else {
            for (int first : e.first) {
                result.addFirst(first, false);
            }
        }
    }

    /**
     * Makes a part repeat.
     *
     * @param e The part.
     * @param skippable True if the loop can be skipped, as for {@code *}, and false if it has to be entered once.
     * @param lazy True if the quantifier is lazy.
     */
    private Info loop(Info e, boolean skippable, boolean lazy) {
        for (int j = 0; j < e.last.size(); j++) {
            int last = e.last.get(j);
            for (int first : e.first) {
                addEdge(last, first, lazy);
            }
            if (e.lastGuarded.get(j) && !e.first.isEmpty()) {
                passGuard.add(last);
            }
        }
        Info result = new Info();
        if (skippable) {
            addOptionalFirsts(result, e, lazy);
        } else {
            result.addFirsts(e, false);
        }
        result.addLasts(e, false);
        result.nullable = skippable || e.nullable;
        result.guarded = !skippable && e.guarded;
        return result;
    }

    private final class Visitor extends PatternNode.Visitor.Default<Info> {

        @Override
        protected Info getDefault(PatternNode node) {
            throw new PatternAnalysisException("This construct cannot be analyzed for backtracking: " + node, node);
        }

        private Info leaf(PatternNode node) {
            return position(PatternCharSets.charSet(node), node.getStart());
        }

        @Override
        public Info visitLiteral(PatternNode.Literal node) {
            return leaf(node);
        }

        @Override
        public Info visitDot(PatternNode.Dot node) {
            return leaf(node);
        }

        @Override
        public Info visitPredefinedClass(PatternNode.PredefinedClass node) {
            return leaf(node);
        }

        @Override
        public Info visitProperty(PatternNode.Property node) {
            return leaf(node);
        }

        @Override
        public Info visitCharClass(PatternNode.CharClass node) {
            return leaf(node);
        }

        @Override
        public Info visitLineBreak(PatternNode.LineBreak node) {
            // (?:\r\n|[\n\x0B\f\r\u0085\u2028\u2029])
            Info cr = position(PatternCharSet.of('\r'), node.getStart());
            Info lf = position(PatternCharSet.of('\n'), node.getStart());
            Info single = position(PatternCharSet.builder().add(0x0A, 0x0D).add(0x85).add(0x2028, 0x2029).build(),
                    node.getStart());
            Info crlf = concat(cr, lf);
            Info result = new Info();
            result.addFirsts(crlf, false);
            result.addFirsts(single, false);
            result.addLasts(crlf, false);
            result.addLasts(single, false);
            return result;
        }

        @Override
        public Info visitAnchor(PatternNode.Anchor node) {
            switch (node.getKind()) {
                case INPUT_END:
                case INPUT_END_BEFORE_TERMINATOR:
                    return endPosition(node.getStart());
                case LINE_END:
                    // With the multiline flag it also matches before a line terminator, which is not modeled: the
                    // ambiguity before it is kept, like for the end of the input.
                    return endPosition(node.getStart());
                case WORD_BOUNDARY:
                case NOT_WORD_BOUNDARY:
                    return assertion();
                default:
                    return epsilon();
            }
        }

        @Override
        public Info visitBackreference(PatternNode.Backreference node) {
            // Heuristic: ignore it, but it can fail.
            backreferencesIgnored = true;
            return assertion();
        }

        @Override
        public Info visitSequence(PatternNode.Sequence node) {
            Info result = null;
            List<PatternNode> elements = node.getElements();
            boolean[] runs = PatternCharSets.literalRuns(elements);
            for (int i = 0; i < elements.size(); i++) {
                PatternNode element = elements.get(i);
                result = concat(result,
                        runs[i]
                                ? position(PatternCharSets.literalInRun((PatternNode.Literal) element),
                                        element.getStart())
                                : element.accept(this));
            }
            return result == null ? epsilon() : result;
        }

        @Override
        public Info visitAlternation(PatternNode.Alternation node) {
            Info result = new Info();
            boolean emptyUnguarded = false;
            for (PatternNode alternative : node.getAlternatives()) {
                Info info = alternative.accept(this);
                // An alternative that comes after one that can match empty is liked less than matching empty.
                if (result.nullable) {
                    result.addFirsts(info, true);
                } else {
                    addOptionalFirsts(result, info, false);
                }
                result.addLasts(info, false);
                result.nullable = result.nullable || info.nullable;
                emptyUnguarded = emptyUnguarded || (info.nullable && !info.guarded);
            }
            result.guarded = result.nullable && !emptyUnguarded;
            return result;
        }

        @Override
        public Info visitGroup(PatternNode.Group node) {
            switch (node.getKind()) {
                case CAPTURING:
                case NAMED_CAPTURING:
                case NON_CAPTURING:
                    return node.getBody().accept(this);
                case ATOMIC:
                    return region(node, node.getBody(), node.getBody());
                case LOOKAHEAD:
                    // (?=$) is the end of the input.
                    return isEndAnchor(node.getBody()) ? endPosition(node.getStart()) : epsilon();
                case NEGATIVE_LOOKAHEAD:
                    // (?![\s\S]) is the end of the input.
                    return matchesAnyCodePoint(node.getBody()) ? endPosition(node.getStart()) : epsilon();
                case LOOKBEHIND:
                case NEGATIVE_LOOKBEHIND:
                    // The body is analyzed on its own.
                    return assertion();
                default:
                    return getDefault(node);
            }
        }

        private boolean isEndAnchor(PatternNode node) {
            if (node instanceof PatternNode.Anchor) {
                PatternNode.Anchor.Kind kind = ((PatternNode.Anchor) node).getKind();
                return kind == PatternNode.Anchor.Kind.LINE_END
                        || kind == PatternNode.Anchor.Kind.INPUT_END
                        || kind == PatternNode.Anchor.Kind.INPUT_END_BEFORE_TERMINATOR;
            } else if (node instanceof PatternNode.Group
                    && ((PatternNode.Group) node).getKind() == PatternNode.Group.Kind.NON_CAPTURING) {
                return isEndAnchor(((PatternNode.Group) node).getBody());
            }
            return false;
        }

        private boolean matchesAnyCodePoint(PatternNode node) {
            if (node instanceof PatternNode.Literal || node instanceof PatternNode.Dot
                    || node instanceof PatternNode.PredefinedClass
                    || node instanceof PatternNode.Property
                    || node instanceof PatternNode.CharClass) {
                return PatternCharSets.charSet(node).isFull();
            }
            return false;
        }

        /**
         * Builds the body of an atomic group or possessive quantifier as if it was not atomic, as a region.
         */
        private Info region(PatternNode key, PatternNode toBuild, PatternNode toAnalyze) {
            int region = regionBodies.size();
            regionBodies.add(toAnalyze);
            regionKeys.add(key);
            regionParents.add(currentRegion);
            int previous = currentRegion;
            currentRegion = region;
            try {
                return toBuild.accept(this);
            } finally {
                currentRegion = previous;
            }
        }

        @Override
        public Info visitRepeat(PatternNode.Repeat node) {
            if (node.getMode() == PatternNode.Repeat.Mode.POSSESSIVE) {
                // The same quantifier that is not possessive, and the region is the whole quantifier.
                PatternNode greedy = PatternNode.Repeat.of(node.getBody(),
                        node.getMin(),
                        node.getMax(),
                        PatternNode.Repeat.Mode.GREEDY,
                        node.getFlags());
                return region(node, greedy, greedy);
            }
            int min = node.getMin();
            int max = node.getMax();
            PatternNode body = node.getBody();
            if (max == 0) {
                return epsilon();
            }

            boolean lazy = node.getMode() == PatternNode.Repeat.Mode.LAZY;
            boolean unbounded = max == PatternNode.Repeat.UNBOUNDED || max > expandLimit;
            if (min > expandLimit || (max != PatternNode.Repeat.UNBOUNDED && max > expandLimit)) {
                // Approximation, a loop has at least the ambiguity of a count.
                approximate = true;
            }
            int copies = Math.min(min, expandLimit);
            Info result = null;
            if (unbounded) {
                if (copies == 0) {
                    return loop(body.accept(this), true, lazy);
                }
                for (int i = 1; i < copies; i++) {
                    result = concat(result, body.accept(this));
                }
                return concat(result, loop(body.accept(this), false, lazy));
            }

            for (int i = 0; i < copies; i++) {
                result = concat(result, body.accept(this));
            }
            // Nested, (x(x(x)?)?)?, so the optional copies do not add ambiguity.
            Info optional = null;
            for (int i = max - min; i > 0; i--) {
                Info copy = body.accept(this);
                optional = optional(optional == null ? copy : concat(copy, optional), lazy);
            }
            if (optional != null) {
                result = concat(result, optional);
            }
            return result == null ? epsilon() : result;
        }
    }
}
