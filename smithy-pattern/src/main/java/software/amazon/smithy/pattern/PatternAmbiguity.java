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
import java.util.Deque;
import java.util.EnumSet;
import java.util.HashMap;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Finds out if a pattern can make a backtracking regular expression engine, like the ones of Java and JavaScript, take
 * more than linear time to reject a string.
 *
 * <p>A backtracking engine tries all the ways a pattern can match the text so far before it gives up, so a pattern that
 * can match the same text in many ways is slow for input that almost matches. The number of ways is the degree of
 * ambiguity of the automaton of the pattern. If it grows exponentially with the length of the input the automaton has
 * <em>exponential degree of ambiguity</em> (EDA), and if it grows as a polynomial of degree two or more it has
 * <em>infinite degree of ambiguity</em> (IDA) without EDA. These are the criteria of Weber and Seidl, "On the degree of
 * ambiguity of finite automata" (1991), applied to a {@link PatternAmbiguityGraph}:
 * <ul>
 * <li>EDA: there is a state with two different cycles that read the same word. In the product of the automaton with
 * itself, that is a strongly connected component with a state (q, q) and a pair of different paths.</li>
 * <li>IDA: there are two different states p and q, and a word v such that p goes to p, p goes to q, and q goes to q
 * reading v. In the product of three copies, that is a path from (p, p, q) to (p, q, q).</li>
 * </ul>
 *
 * <p>An automaton with a finite degree of ambiguity can still be slow when the degree is a huge constant, as in nested
 * counted quantifiers like {@code (?:[a-z]{1,10}){1,10}}. These are found by counting the paths that an engine follows
 * at once for input made of one kind of character, and reporting {@link Kind#MANY_PATHS} when there are more than
 * about ten million. The count is the one of an engine that tries every path. Some engines are quicker for some forms,
 * like Java and V8 for {@code (a?){30}a{30}}, and the pattern is reported anyway because others are not.
 *
 * <p>The analysis follows how engines work: a pattern that is not anchored at the start is tried at every position, the
 * engine stops at the first match when the pattern is not anchored at the end, and an ambiguity only counts when there is
 * some input that can fail after it, so a state that accepts anything that follows is not a risk. Where the engine can
 * stop, a greedy quantifier first tries to match more, and that part is analyzed, since the engine backtracks all of it
 * when it fails, as for {@code (?:(a|a)*b)?} in {@code ^x(?:(a|a)*b)?}. A lazy quantifier stops first. The engine
 * does not stop where an assertion that can fail comes next, like a lookbehind, {@code \b}, {@code \B} or a
 * backreference, so the ambiguity before one at the end is kept, as for {@code ^(?:a|a)*(?<=b)}. As a heuristic, it is
 * not kept in a pattern that is not anchored at the start and starts with such an assertion, like
 * {@code \b[a-z]+\b}, since the assertion limits the positions the engine starts at, which is not modeled.
 *
 * <h2>Heuristics</h2>
 *
 * <p>Some constructs cannot be represented exactly, and some patterns are too big to be analyzed exactly. For these
 * the analysis uses heuristics, which can report a pattern that is not a risk or miss one that is. A result that
 * depends on a heuristic says so in {@link #getHeuristics()}. The heuristics are described in {@link Heuristic}.
 */
@SmithyUnstableApi
public final class PatternAmbiguity {

    /** The most nodes of the product of three automata that are visited looking for IDA. */
    private static final int MAX_TRIPLE_NODES = 2_000_000;

    /**
     * The most steps of work of an analysis, counted as edges and pairs of edges looked at, shared by the analyses of
     * the atomic groups inside of it. The size of a graph is limited, but the work on it grows as a power of its
     * size, so the work is limited too: it is one to two seconds on Java 8. The most that a pattern of the public AWS
     * models needs is about a quarter of it (1.3e8). {@link PatternRedosValidator} shares one budget among the
     * analyses of the parts of a pattern, like the bodies of its lookaheads.
     */
    static final long WORK_BUDGET = 500_000_000L;

    /** The most states a graph can have for the states that accept everything to be looked for. */
    private static final int MAX_STATES_TO_CHECK_UNIVERSAL = 200;

    /** The most states a DFA for checking if a state accepts everything can have. */
    private static final int MAX_UNIVERSAL_STATES = 5000;

    /**
     * The heuristics that a result depends on.
     */
    public enum Heuristic {
        /**
         * Backreferences are ignored, as if they matched the empty string. A backreference only restricts what can
         * match, so the ambiguity of the rest of the pattern is still there (measured on Java 8:
         * {@code ^(a+)+\1$} is exponential because of {@code (a+)+}). But the backreference can make some inputs fail
         * that the analysis thinks are matched, and it has a cost of its own, to try each length of the group, which is
         * not counted.
         */
        BACKREFERENCES_IGNORED("backreferences were ignored"),

        /**
         * Atomic groups and possessive quantifiers are analyzed as if they were not atomic, and an ambiguity that is
         * wholly inside one of them is dropped when the group is safe on its own. A group is safe on its own when its
         * body, that starts at the beginning and stops at its first match, has no ambiguity. This follows how the
         * engines work, they do not backtrack into the group after it matched (measured on Java 8:
         * {@code ^(?>(a+)+)b} is fast and {@code ^(?>(a+)+$)} is exponential), but it does not look at what
         * is outside of the group, or at paths that leave the group and come back to it.
         */
        ATOMIC_GROUPS("atomic groups and possessive quantifiers were approximated"),

        /**
         * A pattern with too many positions was analyzed again with counted quantifiers expanded to fewer copies, and
         * then as loops. The loops are what make the ambiguity infinite, so the result for exponential and polynomial
         * is likely the same, but the number of paths of the exact counts is not checked.
         */
        COUNTS_SHRUNK("the counts of quantifiers were shrunk because the pattern is big"),

        /**
         * Counted quantifiers with a count above 32 were treated as loops, which has at least the ambiguity of the
         * count. This loses the limit that the count puts on the length of the input, so a pattern whose only loops
         * come from such counts can be reported as polynomial although the counts bound its cost: each start
         * position of {@code ^[a-z]{1,64}[a-z0-9]{1,64}$} tries at most 64 * 64 ways (measured on Java 8: 0 ms for
         * 1000 a and !), and the same pattern with counts of 20 has no risk.
         */
        COUNTS_APPROXIMATED("counted quantifiers with big counts were treated as loops"),

        /**
         * The length limit of the string was used to find out if the work of an engine, which is the number of paths
         * that it follows added up over the string, is small. It is a lower bound for the inputs that were tried: strings
         * of one kind of character, a string that keeps as many paths alive as it can, a match of the pattern
         * repeated, and for an exponential pattern the word that makes its paths multiply, repeated. The count stops
         * at 5,000 characters, and a longer limit extends the growth that was found. The work is small when it is
         * below ten million steps, a few tens of milliseconds on Java 8.
         */
        LENGTH_LIMIT("the length limit of the string was used");

        private final String description;

        Heuristic(String description) {
            this.description = description;
        }

        /**
         * @return a short description of what was done, like "backreferences were ignored".
         */
        public String getDescription() {
            return description;
        }
    }

    /**
     * How much slower than linear a pattern can be.
     */
    public enum Kind {
        /** No risk was found. */
        NONE,
        /** The time can grow as a polynomial of the length of the input, with a degree of at least two. */
        POLYNOMIAL,
        /** The time can grow exponentially with the length of the input. */
        EXPONENTIAL,
        /**
         * The number of ways to match does not grow with the length of the input, but it is so big that an input can
         * take a long time to reject.
         */
        MANY_PATHS
    }

    /**
     * The number of paths that a backtracking engine has to follow at once to be considered slow. Timing Java 8 on
     * nested counted quantifiers, 1e6 paths take about 0.15 seconds to reject an input, 2e7 take about 3 seconds, and
     * the time is more or less proportional.
     *
     * <p>The length limit check compares the work, which is the paths added up over the whole string, with the same
     * number. That is stricter: Java 8 does about 5e8 steps a second, so 1e7 steps are about 20 ms, and
     * {@code ^\s*\s*$} is bounded up to about 4,500 characters, where Java 8 takes about 40 ms.
     */
    static final double MANY_PATHS_THRESHOLD = 1e7;

    /** A short length of a string, in code points, that {@link #getPathsByLength()} has an estimate for. */
    public static final int SHORT_LENGTH = 100;

    /** A long length of a string, in code points, that {@link #getPathsByLength()} has an estimate for. */
    public static final int LONG_LENGTH = 1000;

    private static final int[] ESTIMATE_LENGTHS = {SHORT_LENGTH, LONG_LENGTH};

    /** The most characters of the inputs whose paths are counted, longer limits are projected. */
    private static final int MAX_COUNTED_STEPS = 5000;

    /** The most work (steps, edges and kinds of characters) spent on choosing a string that has many paths. */
    private static final long GREEDY_BUDGET = 50_000_000L;

    /** The most work (steps, edges and kinds of characters) spent on estimating the paths. */
    private static final long ESTIMATE_BUDGET = 50_000_000L;

    private final Kind kind;
    private final int offset;
    private final int otherOffset;
    private final boolean involvesSearch;
    private final double pathCount;
    private final Set<Heuristic> heuristics;
    private final boolean boundedByLength;
    private final Map<Integer, Double> pathsByLength;

    private PatternAmbiguity(
            Kind kind,
            int offset,
            int otherOffset,
            boolean involvesSearch,
            double pathCount,
            Set<Heuristic> heuristics,
            boolean boundedByLength
    ) {
        this(kind, offset, otherOffset, involvesSearch, pathCount, heuristics, boundedByLength, Collections.emptyMap());
    }

    private PatternAmbiguity(
            Kind kind,
            int offset,
            int otherOffset,
            boolean involvesSearch,
            double pathCount,
            Set<Heuristic> heuristics,
            boolean boundedByLength,
            Map<Integer, Double> pathsByLength
    ) {
        this.kind = kind;
        this.offset = offset;
        this.otherOffset = otherOffset;
        this.involvesSearch = involvesSearch;
        this.pathCount = pathCount;
        this.heuristics = Collections.unmodifiableSet(EnumSet.copyOf(
                heuristics.isEmpty() ? EnumSet.noneOf(Heuristic.class) : heuristics));
        this.boundedByLength = boundedByLength;
        this.pathsByLength = Collections.unmodifiableMap(new TreeMap<>(pathsByLength));
    }

    public Kind getKind() {
        return kind;
    }

    /**
     * @return the offset in the pattern of a part that can match the same text in many ways, or -1 if no risk was
     *   found. For a polynomial risk, it is the part that comes first.
     */
    public int getOffset() {
        return offset;
    }

    /**
     * @return for a polynomial risk, the offset of the part that comes after the one of {@link #getOffset()}, or -1.
     */
    public int getOtherOffset() {
        return otherOffset;
    }

    /**
     * @return true if the ambiguity is between the start of the pattern, that is tried at each position of the input
     *   because the pattern is not anchored at the start, and a part of the pattern.
     */
    public boolean involvesSearch() {
        return involvesSearch;
    }

    /**
     * @return for {@link Kind#MANY_PATHS}, the most paths that the engine has to follow at the same time while
     *   reading an input, and 0 for the other kinds.
     */
    public double getPathCount() {
        return pathCount;
    }

    /**
     * Gets an estimate of how the cost of rejecting a string grows with its length, for {@link Kind#POLYNOMIAL} and
     * {@link Kind#EXPONENTIAL}.
     *
     * <p>The keys are lengths of the string in code points, which are {@link #SHORT_LENGTH} and {@link #LONG_LENGTH}, and each value is
     * the most paths that an engine that backtracks follows at once for a string of up to that length. It is a lower
     * bound of the paths an attacker can make the engine follow, since only a few strings are tried: strings of one
     * kind of character, a string that is built to keep as many paths alive as it can, a match of the pattern
     * repeated, and for {@link Kind#EXPONENTIAL} the word that makes its paths multiply, repeated. A pattern that needs a string that is more specific to be slow can show a small number. A length is missing if it is longer than the length limit given to the analysis, if the pattern was too
     * big to count the paths, or if the counts are not exact because of atomic groups or approximated quantifiers.
     *
     * @return the paths at once by length, which can be empty.
     */
    public Map<Integer, Double> getPathsByLength() {
        return pathsByLength;
    }

    /**
     * @return the heuristics that the result depends on, which can be empty.
     */
    public Set<Heuristic> getHeuristics() {
        return heuristics;
    }

    /**
     * @return true if the pattern can be slow in general, but the length limit that was given to the analysis keeps
     *   the number of paths that an engine follows small enough.
     */
    public boolean isBoundedByLength() {
        return boundedByLength;
    }

    /**
     * Analyzes a pattern, finding out from the nodes if it is anchored.
     *
     * @param root Root of the pattern.
     * @return the result.
     * @throws PatternAnalysisException if the pattern cannot be analyzed.
     */
    public static PatternAmbiguity analyze(PatternNode root) {
        return analyze(root, !isAnchoredAtStart(root), true);
    }

    /**
     * Analyzes a pattern.
     *
     * @param root Root of the pattern.
     * @param searchFromAnyPosition True if the pattern is tried at every position of the input.
     * @param successEndsMatch True if the engine stops as soon as it reaches the end of the pattern, like
     *   {@code find()}, and false if the match must also end at the end of the input, like {@code matches()}.
     * @return the result.
     * @throws PatternAnalysisException if the pattern cannot be analyzed.
     */
    public static PatternAmbiguity analyze(PatternNode root, boolean searchFromAnyPosition, boolean successEndsMatch) {
        return analyze(root, searchFromAnyPosition, successEndsMatch, -1);
    }

    /**
     * Analyzes a pattern.
     *
     * @param root Root of the pattern.
     * @param searchFromAnyPosition True if the pattern is tried at every position of the input.
     * @param successEndsMatch True if the engine stops as soon as it reaches the end of the pattern, like
     *   {@code find()}, and false if the match must also end at the end of the input, like {@code matches()}.
     * @param maxLength The maximum number of code points of the strings, or -1 if there is no limit. When a pattern
     *   is a risk for strings of any length but the limit keeps the cost small, the result says so, see
     *   {@link #isBoundedByLength()}.
     * @return the result.
     * @throws PatternAnalysisException if the pattern cannot be analyzed.
     */
    public static PatternAmbiguity analyze(
            PatternNode root,
            boolean searchFromAnyPosition,
            boolean successEndsMatch,
            long maxLength
    ) {
        return analyze(root, searchFromAnyPosition, successEndsMatch, maxLength, new Context());
    }

    /**
     * Analyzes a pattern with the work budget and the results of atomic groups of a context, which can be shared by
     * the analyses of the parts of one pattern so that their work is limited together.
     */
    static PatternAmbiguity analyze(
            PatternNode root,
            boolean searchFromAnyPosition,
            boolean successEndsMatch,
            long maxLength,
            Context context
    ) {
        try {
            PatternAnalysisException tooLarge = null;
            // Heuristic: a pattern that is too big is analyzed again with the counts of its quantifiers shrunk.
            for (int expandLimit : new int[] {PatternAmbiguityGraph.DEFAULT_EXPAND_LIMIT, 8, 2}) {
                try {
                    PatternAmbiguityGraph graph =
                            PatternAmbiguityGraph.build(root, searchFromAnyPosition, successEndsMatch, expandLimit);
                    return new Analysis(graph, maxLength, context).run();
                } catch (PatternAnalysisException e) {
                    if (!e.isTooLarge()) {
                        throw e;
                    }
                    tooLarge = e;
                }
            }
            throw tooLarge;
        } catch (StackOverflowError e) {
            throw new PatternAnalysisException("The pattern is nested too deeply to be analyzed", root);
        }
    }

    /**
     * Checks if a node can only match at the start of the input. {@code \G} is the end of the previous match, which is
     * the start of the input for the first {@code find()} of a matcher, the way a pattern is used to validate a string.
     *
     * @param node Node to check.
     * @return true if the node can only match at the start of the input.
     */
    public static boolean isAnchoredAtStart(PatternNode node) {
        if (node instanceof PatternNode.Anchor) {
            PatternNode.Anchor.Kind kind = ((PatternNode.Anchor) node).getKind();
            return kind == PatternNode.Anchor.Kind.INPUT_START
                    || kind == PatternNode.Anchor.Kind.LAST_MATCH_END
                    || (kind == PatternNode.Anchor.Kind.LINE_START
                            && !node.getFlags().contains(PatternFlag.MULTILINE));
        } else if (node instanceof PatternNode.Sequence) {
            for (PatternNode element : node.getChildren()) {
                if (isAnchoredAtStart(element)) {
                    return true;
                }
                if (!matchesNothing(element)) {
                    return false;
                }
            }
            return false;
        } else if (node instanceof PatternNode.Alternation) {
            for (PatternNode alternative : node.getChildren()) {
                if (!isAnchoredAtStart(alternative)) {
                    return false;
                }
            }
            return true;
        } else if (node instanceof PatternNode.Group) {
            return !isLookaround((PatternNode.Group) node) && isAnchoredAtStart(((PatternNode.Group) node).getBody());
        }
        return false;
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
     * @return true for nodes that do not consume input and can be before an anchor, like another anchor or a
     *   lookaround.
     */
    private static boolean matchesNothing(PatternNode node) {
        return node instanceof PatternNode.Anchor
                || (node instanceof PatternNode.Group && isLookaround((PatternNode.Group) node));
    }

    /**
     * What the analysis of a pattern shares with the analyses of the atomic groups inside of it, and with the analyses
     * of the other parts of the same pattern, like the bodies of its lookaheads.
     */
    static final class Context {
        private long work = WORK_BUDGET;
        // Whether the body of an atomic group or possessive quantifier is safe on its own, by node.
        private final Map<PatternNode, Boolean> regionSafe = new IdentityHashMap<>();

        void spend(long steps) {
            work -= steps;
            if (work < 0) {
                throw new PatternAnalysisException("The pattern needs too much work to be analyzed for backtracking");
            }
        }

        boolean isExhausted() {
            return work < 0;
        }
    }

    private static final class Analysis {
        private final PatternAmbiguityGraph graph;
        private final int n;
        private final int[][] successors;
        private final boolean[] keep;
        // The states that are kept and are not final. The engine does not backtrack past a final state, since it
        // stops there with a match when what it prefers fails, so an ambiguity is only counted between these.
        private final boolean[] inner;
        // The final states where the engine stops, which are not the ones that only end a match when an assertion
        // after them holds, as in ^(?:a|a)*(?<=b).
        private final boolean[] finals;
        private final byte[] compatible;
        private final byte[] universal;
        private final long maxLength;
        private final Context context;
        // The strongly connected components of the states that are not final, and the states in a cycle.
        private int[] cycleComponent;
        private boolean[] cyclic;
        private final Set<Heuristic> heuristics = EnumSet.noneOf(Heuristic.class);
        // For an exponential ambiguity, the code points that reach it and the word that makes its paths multiply.
        private int[][] pumping;

        Analysis(PatternAmbiguityGraph graph, long maxLength, Context context) {
            this.graph = graph;
            this.maxLength = maxLength;
            this.context = context;
            this.n = graph.getStateCount();
            this.successors = new int[n][];
            for (int s = 0; s < n; s++) {
                successors[s] = graph.getSuccessors(s);
            }
            this.keep = trim();
            this.finals = new boolean[n];
            this.inner = new boolean[n];
            for (int s = 0; s < n; s++) {
                finals[s] = graph.isFinal(s) && !graph.isGuarded(s);
                inner[s] = keep[s] && !finals[s];
            }
            this.compatible = new byte[n * n];
            this.universal = new byte[n];
            if (graph.hasIgnoredBackreferences()) {
                heuristics.add(Heuristic.BACKREFERENCES_IGNORED);
            }
            if (graph.getRegionCount() > 0) {
                heuristics.add(Heuristic.ATOMIC_GROUPS);
            }
            if (graph.isExpandLimitReduced()) {
                heuristics.add(Heuristic.COUNTS_SHRUNK);
            }
            if (graph.isApproximate()) {
                heuristics.add(Heuristic.COUNTS_APPROXIMATED);
            }
        }

        private PatternAmbiguity none() {
            return new PatternAmbiguity(Kind.NONE, -1, -1, false, 0, heuristics, false);
        }

        private PatternAmbiguity risk(Kind kind, int offset, int otherOffset, boolean search, double paths) {
            boolean bounded = false;
            Set<Heuristic> used = EnumSet.noneOf(Heuristic.class);
            used.addAll(heuristics);
            if (maxLength >= 0 && kind != Kind.MANY_PATHS) {
                // Heuristic: the string cannot be longer than the limit, so find out how many paths there can be.
                Peak peak = peakPaths((int) Math.min(maxLength, MAX_COUNTED_STEPS), null, null, maxLength);
                // The work is what the paths add up to over the whole string, not the most at once.
                if (peak.work.project(maxLength) < MANY_PATHS_THRESHOLD) {
                    bounded = true;
                    used.add(Heuristic.LENGTH_LIMIT);
                }
            }
            Map<Integer, Double> estimates = Collections.emptyMap();
            if ((kind == Kind.POLYNOMIAL || kind == Kind.EXPONENTIAL)
                    && graph.getRegionCount() == 0
                    && !graph.isApproximate()
                    && !graph.isExpandLimitReduced()) {
                estimates = estimatePaths();
            }
            return new PatternAmbiguity(kind, offset, otherOffset, search, paths, used, bounded, estimates);
        }

        /**
         * Finds the most paths at once for strings of up to the lengths of {@link #ESTIMATE_LENGTHS}, as far as the
         * budget lets the count go.
         */
        private Map<Integer, Double> estimatePaths() {
            long work = Math.max(1, (long) graph.getEdgeCount());
            // Each kind of character is a run of its own, and the classes are at most the number of states.
            long steps = ESTIMATE_BUDGET / (work * Math.max(1, Math.min(n, 16)));
            int maxSteps = (int) Math.min(ESTIMATE_LENGTHS[ESTIMATE_LENGTHS.length - 1], steps);
            if (maxSteps < ESTIMATE_LENGTHS[0]) {
                return Collections.emptyMap();
            }
            double[] counts = new double[ESTIMATE_LENGTHS.length];
            peakPaths(maxSteps, ESTIMATE_LENGTHS, counts, maxSteps);
            Map<Integer, Double> result = new TreeMap<>();
            for (int i = 0; i < ESTIMATE_LENGTHS.length; i++) {
                // A string cannot be longer than the length limit.
                if (ESTIMATE_LENGTHS[i] <= maxSteps && (maxLength < 0 || ESTIMATE_LENGTHS[i] <= maxLength)) {
                    result.put(ESTIMATE_LENGTHS[i], counts[i]);
                }
            }
            return result;
        }

        /**
         * Keeps the states that can be reached and that can reach a final state.
         */
        private boolean[] trim() {
            boolean[] reached = new boolean[n];
            Deque<Integer> pending = new ArrayDeque<>();
            reached[0] = true;
            pending.push(0);
            while (!pending.isEmpty()) {
                int s = pending.pop();
                for (int t : successors[s]) {
                    // A position with no code points, like the empty class [a&&b], matches nothing and cannot be on a
                    // path. An end position has none either, but it is reached at the end of the input.
                    if (!reached[t] && (graph.isEndPosition(t) || !graph.getLabel(t).isEmpty())) {
                        reached[t] = true;
                        pending.push(t);
                    }
                }
            }
            List<List<Integer>> predecessors = new ArrayList<>();
            for (int s = 0; s < n; s++) {
                predecessors.add(new ArrayList<Integer>());
            }
            for (int s = 0; s < n; s++) {
                for (int t : successors[s]) {
                    predecessors.get(t).add(s);
                }
            }
            boolean[] reaches = new boolean[n];
            for (int s = 0; s < n; s++) {
                if (graph.isFinal(s)) {
                    reaches[s] = true;
                    pending.push(s);
                }
            }
            while (!pending.isEmpty()) {
                int s = pending.pop();
                for (int p : predecessors.get(s)) {
                    if (!reaches[p]) {
                        reaches[p] = true;
                        pending.push(p);
                    }
                }
            }
            boolean[] result = new boolean[n];
            for (int s = 0; s < n; s++) {
                result[s] = reached[s] && reaches[s];
            }
            return result;
        }

        PatternAmbiguity run() {
            if (!keep[0]) {
                return none();
            }
            PatternAmbiguity exponential = findExponential();
            if (exponential != null) {
                return exponential;
            }
            PatternAmbiguity polynomial = findPolynomial();
            if (polynomial != null) {
                return polynomial;
            }
            PatternAmbiguity manyPaths = findManyPaths();
            return manyPaths == null ? none() : manyPaths;
        }

        // ---- Many paths: the number of paths at once for an input of one kind of character ----

        /**
         * The most paths that the engine follows at once, and a state where there are the most.
         */
        private static final class Peak {
            private final double count;
            private final int state;
            private final Tally work;

            Peak(double count, int state, Tally work) {
                this.count = count;
                this.state = state;
                this.work = work;
            }

            /**
             * @return the peak with the most paths at once, with the work of the input that has the most for a
             *   string of the given length.
             */
            static Peak best(Peak a, Peak b, long length) {
                Peak more = b.count > a.count ? b : a;
                return new Peak(more.count,
                        more.state,
                        b.work.project(length) > a.work.project(length) ? b.work : a.work);
            }
        }

        /**
         * The paths that the engine follows while it reads an input, added up over all its positions, which is the
         * work it does. A peak does not show it: with a number of paths that grows by one with each character, the
         * peak is the length of the input and the work is its square.
         */
        private static final class Tally {
            private final int early;
            private double total;
            private double totalEarly;
            private int steps;
            private int limit;

            Tally(int limit) {
                this.limit = limit;
                this.early = Math.max(1, limit / 10);
            }

            void add(double paths) {
                total += paths;
                steps++;
                if (steps == early) {
                    totalEarly = total;
                }
            }

            /**
             * Estimates the work for an input of some length.
             *
             * <p>If the count stopped growing before the steps that were tried, or the input is not longer than them,
             * it is the work that was counted. If not, the growth between a tenth of the steps and all of them is
             * extended as a power of the length, which is what polynomial and exponential growth look like, and it is
             * infinity if the work does not fit in a double.
             */
            double project(long length) {
                if (steps < limit || length <= steps || totalEarly <= 0) {
                    return total;
                }
                double exponent = Math.log(total / totalEarly) / Math.log((double) steps / early);
                double result = total * Math.pow((double) length / steps, exponent);
                // A count that overflowed is infinity, and infinity over infinity is NaN, which is too much work.
                return Double.isNaN(result) ? Double.POSITIVE_INFINITY : result;
            }
        }

        /**
         * Counts the paths that read an input made only of one group of code points that the states treat the same,
         * for each group, and finds the most paths at once.
         *
         * <p>The count at a position of the input is the number of nodes the engine visits for that position, so the
         * most is a lower bound of how many paths an attacker can make the engine follow. The states that match are not
         * counted when matching stops at the first match, because the input has to be one that is rejected, and neither
         * are the states after which everything is accepted.
         *
         * @param limit The most characters of the input.
         */
        private Peak peakPaths(int limit) {
            // Without a limit, the counts of a pattern with a finite number of paths do not change after a number of
            // steps. With a limit, count until it, since a pattern with infinite ambiguity grows with every step.
            int maxSteps = limit == Integer.MAX_VALUE
                    ? Math.min(3 * n + 10, MAX_COUNTED_STEPS)
                    : Math.min(limit, MAX_COUNTED_STEPS);
            return peakPaths(maxSteps, null, null, limit);
        }

        /**
         * Like {@link #peakPaths(int)}, and also finds the most paths at once for inputs up to some lengths.
         *
         * @param maxSteps The most characters of the input.
         * @param lengths Lengths to report the most paths at once for, in ascending order, or null.
         * @param atLengths Where to put the most paths for each length, with 0 for the lengths that were not reached.
         * @param horizon Length of the strings to compare the work of the inputs for.
         */
        private Peak peakPaths(int maxSteps, int[] lengths, double[] atLengths, long horizon) {
            List<PatternCharSet> labels = new ArrayList<>();
            for (int s = 0; s < n; s++) {
                if (keep[s]) {
                    labels.add(graph.getLabel(s));
                }
            }
            PatternCharSet[] classes = PatternDfa.refine(labels);

            boolean[] excluded = new boolean[n];
            for (int s = 0; s < n; s++) {
                if (inner[s] && n <= MAX_STATES_TO_CHECK_UNIVERSAL && isUniversal(s)) {
                    // Reaching it means the input is accepted.
                    excluded[s] = true;
                }
            }

            // Classes that the same states match are the same input.
            Set<BitSet> seen = new HashSet<>();
            List<BitSet> kinds = new ArrayList<>();
            Tally bestTally = new Tally(maxSteps);
            double bestPeak = 0;
            int bestState = -1;
            for (PatternCharSet characters : classes) {
                int representative = characters.getFirst();
                BitSet enabled = new BitSet(n);
                for (int s = 0; s < n; s++) {
                    if (keep[s] && !excluded[s] && graph.getLabel(s).contains(representative)) {
                        enabled.set(s);
                    }
                }
                if (!seen.add(enabled)) {
                    continue;
                }
                kinds.add(enabled);
                Tally tally = new Tally(maxSteps);
                double[] current = new double[n];
                current[0] = 1;
                for (int step = 0; step < maxSteps; step++) {
                    double[] next = new double[n];
                    double total = advance(current, enabled, next);
                    int heaviest = heaviest(next);
                    if (isIdle(total, current, next)) {
                        break;
                    }
                    tally.add(total);
                    if (total > bestPeak) {
                        bestPeak = total;
                        bestState = heaviest;
                    }
                    if (lengths != null) {
                        // The input has step + 1 characters.
                        for (int i = 0; i < lengths.length; i++) {
                            if (lengths[i] >= step + 1 && total > atLengths[i]) {
                                atLengths[i] = total;
                            }
                        }
                    }
                    current = next;
                }
                if (tally.project(horizon) > bestTally.project(horizon)) {
                    bestTally = tally;
                }
            }
            // Strings of one kind of character miss the patterns that need different parts, like literals between
            // two repeats, so also try a string chosen to keep as many paths alive as it can.
            Peak result = new Peak(bestPeak, bestState, bestTally);
            result = Peak.best(result, greedyPaths(kinds, maxSteps, lengths, atLengths), horizon);
            // And a string that is a match of the pattern, repeated, which goes through the literals between repeats.
            result = Peak.best(result, repeatedMatchPaths(excluded, maxSteps, lengths, atLengths), horizon);
            if (pumping != null) {
                // And the word that makes an exponential ambiguity, after what reaches it.
                result = Peak.best(result,
                        stringPaths(pumping[0], pumping[1], excluded, maxSteps, lengths, atLengths),
                        horizon);
            }
            return result;
        }

        /**
         * Moves the paths of the engine over one code point that enables some states.
         *
         * <p>The engine follows one path past a final state, since it stops with a match when that path fails, so the
         * paths at a final state are one, and they are not counted in the work: the work is for an input that the
         * pattern rejects, or for what the engine tries before it stops.
         *
         * @return the paths that are not at a final state.
         */
        private double advance(double[] current, BitSet enabled, double[] next) {
            long steps = 2L * n;
            for (int s = 0; s < n; s++) {
                if (current[s] != 0) {
                    steps += successors[s].length;
                    for (int t : successors[s]) {
                        if (enabled.get(t)) {
                            next[t] += current[s];
                        }
                    }
                }
            }
            context.spend(steps);
            double total = 0;
            for (int s = 0; s < n; s++) {
                if (finals[s]) {
                    next[s] = Math.min(next[s], 1);
                } else {
                    total += next[s];
                }
            }
            return total;
        }

        /**
         * @return true if no path is left, or if the only paths are at final states and stay there, so nothing more
         *   is counted for the input.
         */
        private boolean isIdle(double total, double[] current, double[] next) {
            if (total != 0) {
                return false;
            }
            for (int s = 0; s < n; s++) {
                if (finals[s] && next[s] != 0) {
                    return Arrays.equals(current, next);
                }
            }
            return true;
        }

        private int heaviest(double[] paths) {
            int heaviest = 0;
            for (int s = 1; s < n; s++) {
                if (paths[s] > paths[heaviest]) {
                    heaviest = s;
                }
            }
            return heaviest;
        }

        /**
         * Finds the shortest string that reaches a final state, or the end of the input, with one code point for each
         * position.
         *
         * @return the code points, or null if there is no such string or it is empty.
         */
        private int[] shortestMatch() {
            int[] previous = new int[n];
            Arrays.fill(previous, -2);
            previous[0] = -1;
            Deque<Integer> queue = new ArrayDeque<>();
            queue.add(0);
            while (!queue.isEmpty()) {
                int s = queue.remove();
                for (int t : successors[s]) {
                    if (previous[t] != -2 || !keep[t]) {
                        continue;
                    }
                    previous[t] = s;
                    if (graph.isFinal(t) || graph.isEndPosition(t)) {
                        // Build the code points of the positions on the way, without an end position.
                        List<Integer> reversed = new ArrayList<>();
                        for (int p = graph.isEndPosition(t) ? s : t; p > 0; p = previous[p]) {
                            reversed.add(graph.getLabel(p).getFirst());
                        }
                        if (reversed.isEmpty()) {
                            return null;
                        }
                        int[] result = new int[reversed.size()];
                        for (int i = 0; i < result.length; i++) {
                            result[i] = reversed.get(result.length - 1 - i);
                        }
                        return result;
                    }
                    queue.add(t);
                }
            }
            return null;
        }

        /**
         * Counts the paths for an input that is a match of the pattern repeated. Strings of one kind of code point
         * cannot go through the literals between two repeats, like in {@code ^a.+b.+c.+$}, but a match repeated can.
         */
        private Peak repeatedMatchPaths(boolean[] excluded, int maxSteps, int[] lengths, double[] atLengths) {
            return stringPaths(new int[0], shortestMatch(), excluded, maxSteps, lengths, atLengths);
        }

        /**
         * Counts the paths for an input that is some code points and then a word repeated.
         */
        private Peak stringPaths(
                int[] prefix,
                int[] unit,
                boolean[] excluded,
                int maxSteps,
                int[] lengths,
                double[] atLengths
        ) {
            long edges = Math.max(1, graph.getEdgeCount());
            int steps = (int) Math.min(maxSteps, GREEDY_BUDGET / edges);
            if (unit == null || steps < 1) {
                return new Peak(0, -1, new Tally(1));
            }
            Tally tally = new Tally(steps);
            Map<Integer, BitSet> enabledByCodePoint = new HashMap<>();
            double[] current = new double[n];
            current[0] = 1;
            double bestPeak = 0;
            int bestState = -1;
            for (int step = 0; step < steps; step++) {
                int codePoint = step < prefix.length
                        ? prefix[step]
                        : unit[(step - prefix.length) % unit.length];
                BitSet enabled = enabledByCodePoint.get(codePoint);
                if (enabled == null) {
                    enabled = new BitSet(n);
                    for (int s = 0; s < n; s++) {
                        if (keep[s] && !excluded[s] && graph.getLabel(s).contains(codePoint)) {
                            enabled.set(s);
                        }
                    }
                    enabledByCodePoint.put(codePoint, enabled);
                }
                double[] next = new double[n];
                double total = advance(current, enabled, next);
                int heaviest = heaviest(next);
                if (isIdle(total, current, next)) {
                    break;
                }
                tally.add(total);
                if (total > bestPeak) {
                    bestPeak = total;
                    bestState = heaviest;
                }
                if (lengths != null) {
                    for (int i = 0; i < lengths.length; i++) {
                        if (lengths[i] >= step + 1 && total > atLengths[i]) {
                            atLengths[i] = total;
                        }
                    }
                }
                current = next;
            }
            return new Peak(bestPeak, bestState, tally);
        }

        /**
         * Counts the paths for an input that is built one code point at a time, taking the kind of code point that
         * leaves the most paths at once. That follows the parts of the pattern that a string has to go through, like
         * the literals between two repeats, and then makes the paths of the repeats multiply.
         *
         * <p>It is a lower bound like the other counts, since the choice looks only one step ahead.
         *
         * @param kinds The states that each kind of code point enables.
         * @param maxSteps The most characters of the input.
         * @param lengths Lengths to report the most paths at once for, in ascending order, or null.
         * @param atLengths Where to put the most paths for each length.
         */
        private Peak greedyPaths(List<BitSet> kinds, int maxSteps, int[] lengths, double[] atLengths) {
            long edges = Math.max(1, graph.getEdgeCount());
            long affordable = GREEDY_BUDGET / (edges * Math.max(1, kinds.size()));
            int steps = (int) Math.min(maxSteps, affordable);
            if (kinds.size() < 2 || steps < 1) {
                return new Peak(0, -1, new Tally(1));
            }
            Tally tally = new Tally(steps);
            double[] current = new double[n];
            current[0] = 1;
            double bestPeak = 0;
            int bestState = -1;
            for (int step = 0; step < steps; step++) {
                double[] chosen = null;
                double chosenTotal = 0;
                double chosenScore = 0;
                for (BitSet enabled : kinds) {
                    double[] next = new double[n];
                    double total = advance(current, enabled, next);
                    // A path at a final state still goes on, so it counts for the choice, after the others.
                    double score = total;
                    for (int s = 0; s < n; s++) {
                        if (finals[s]) {
                            score += next[s];
                        }
                    }
                    if (total > chosenTotal || (total == chosenTotal && score > chosenScore)) {
                        chosenScore = score;
                        chosenTotal = total;
                        chosen = next;
                    }
                }
                if (chosen == null || isIdle(chosenTotal, current, chosen)) {
                    break;
                }
                double[] next = chosen;
                int heaviest = heaviest(next);
                tally.add(chosenTotal);
                if (chosenTotal > bestPeak) {
                    bestPeak = chosenTotal;
                    bestState = heaviest;
                }
                if (lengths != null) {
                    for (int i = 0; i < lengths.length; i++) {
                        if (lengths[i] >= step + 1 && chosenTotal > atLengths[i]) {
                            atLengths[i] = chosenTotal;
                        }
                    }
                }
                current = next;
            }
            return new Peak(bestPeak, bestState, tally);
        }

        /**
         * Looks for a finite number of paths that is so big that the engine takes a long time to try them.
         */
        private PatternAmbiguity findManyPaths() {
            // Heuristic: the counts are not exact when there are atomic groups, or when counted quantifiers were
            // approximated, so they are not used.
            if (graph.getRegionCount() > 0 || graph.isApproximate() || graph.isExpandLimitReduced()) {
                return null;
            }
            int limit = maxLength >= 0 ? (int) Math.min(maxLength, Integer.MAX_VALUE) : Integer.MAX_VALUE;
            Peak peak = peakPaths(limit);
            if (peak.count >= MANY_PATHS_THRESHOLD) {
                Set<Heuristic> used = EnumSet.noneOf(Heuristic.class);
                used.addAll(heuristics);
                if (maxLength >= 0) {
                    used.add(Heuristic.LENGTH_LIMIT);
                }
                return new PatternAmbiguity(Kind.MANY_PATHS,
                        graph.getOffset(peak.state),
                        -1,
                        peak.state == 0,
                        peak.count,
                        used,
                        false);
            }
            return null;
        }

        /**
         * @return true if some code point can take the automaton to both states.
         */
        private boolean compatible(int a, int b) {
            int index = a * n + b;
            if (compatible[index] == 0) {
                boolean result = !graph.getLabel(a).intersection(graph.getLabel(b)).isEmpty();
                compatible[index] = (byte) (result ? 1 : 2);
                compatible[b * n + a] = compatible[index];
            }
            return compatible[index] == 1;
        }

        // ---- Exponential: Tarjan on the product of two copies ----

        /**
         * Finds the strongly connected components of the states that are not final, and the states in a cycle.
         */
        private void findCycles() {
            if (cycleComponent == null) {
                cycleComponent = new int[n];
                cyclic = new boolean[n];
                findComponents(cycleComponent, cyclic);
            }
        }

        private PatternAmbiguity findExponential() {
            // A cycle of the product of two copies is a cycle in each copy, so its pairs are of states in a cycle,
            // and in the same component. The others are not looked at, which keeps the product small.
            findCycles();
            int total = n * n;
            int[] index = new int[total];
            int[] low = new int[total];
            int[] component = new int[total];
            Arrays.fill(index, -1);
            Arrays.fill(component, -1);
            boolean[] onStack = new boolean[total];
            int[] stack = new int[total];
            int stackSize = 0;
            int[] callNode = new int[total];
            int[] callCursor = new int[total];
            int nextIndex = 0;
            int componentCount = 0;

            // Only the components with a state (q, q) matter, and they are found from those states.
            for (int q = 0; q < n; q++) {
                int root = q * n + q;
                if (index[root] >= 0 || !cyclic[q]) {
                    continue;
                }
                int depth = 0;
                callNode[0] = root;
                callCursor[0] = 0;
                index[root] = low[root] = nextIndex++;
                stack[stackSize++] = root;
                onStack[root] = true;
                while (depth >= 0) {
                    int node = callNode[depth];
                    int p = node / n;
                    int r = node % n;
                    int degreeR = successors[r].length;
                    int edges = successors[p].length * degreeR;
                    if (callCursor[depth] == 0) {
                        context.spend(edges + 1);
                    }
                    boolean descended = false;
                    while (callCursor[depth] < edges) {
                        int cursor = callCursor[depth]++;
                        int p2 = successors[p][cursor / degreeR];
                        int r2 = successors[r][cursor % degreeR];
                        if (!cyclic[p2] || !cyclic[r2]
                                || cycleComponent[p2] != cycleComponent[r2]
                                || !compatible(p2, r2)) {
                            continue;
                        }
                        int target = p2 * n + r2;
                        if (index[target] < 0) {
                            index[target] = low[target] = nextIndex++;
                            stack[stackSize++] = target;
                            onStack[target] = true;
                            depth++;
                            callNode[depth] = target;
                            callCursor[depth] = 0;
                            descended = true;
                            break;
                        } else if (onStack[target]) {
                            low[node] = Math.min(low[node], index[target]);
                        }
                    }
                    if (descended) {
                        continue;
                    }
                    if (low[node] == index[node]) {
                        int member;
                        do {
                            member = stack[--stackSize];
                            onStack[member] = false;
                            component[member] = componentCount;
                        } while (member != node);
                        componentCount++;
                    }
                    depth--;
                    if (depth >= 0) {
                        int parent = callNode[depth];
                        low[parent] = Math.min(low[parent], low[node]);
                    }
                }
            }

            // A component is a risk if it has a state (q, q) and either another pair of states or two different edges
            // between the same states.
            boolean[] hasDifferentPair = new boolean[componentCount];
            boolean[] hasDifferentEdges = new boolean[componentCount];
            // Heuristic: the paths of a component split in states, and an atomic group does not give back what it
            // matched, so it is not a risk if all of them are inside of groups that are safe on their own.
            boolean[] hasUnsafeSplit = new boolean[componentCount];
            for (int node = 0; node < total; node++) {
                int c = component[node];
                if (c < 0) {
                    continue;
                }
                int p = node / n;
                int r = node % n;
                if (p != r) {
                    hasDifferentPair[c] = true;
                    if (!isSplitInSafeRegion(p, r)) {
                        hasUnsafeSplit[c] = true;
                    }
                } else {
                    // Different edges that stay in the component.
                    context.spend((long) successors[p].length * successors[p].length + 1);
                    for (int i = 0; i < successors[p].length; i++) {
                        for (int j = 0; j < successors[p].length; j++) {
                            int a = successors[p][i];
                            int b = successors[p][j];
                            if (i != j && inner[a] && inner[b] && compatible(a, b) && component[a * n + b] == c) {
                                hasDifferentEdges[c] = true;
                                if (!isSplitInSafeRegion(p, p)) {
                                    hasUnsafeSplit[c] = true;
                                }
                            }
                        }
                    }
                }
            }
            for (int q = 0; q < n; q++) {
                int c = component[q * n + q];
                if (c >= 0 && (hasDifferentPair[c] || hasDifferentEdges[c]) && hasUnsafeSplit[c] && !isUniversal(q)) {
                    pumping = pumpingString(q, c, component);
                    return risk(Kind.EXPONENTIAL, graph.getOffset(q), -1, q == 0, 0);
                }
            }
            return null;
        }

        /**
         * Finds a string that makes the paths of an exponential ambiguity multiply: the shortest one that reaches a
         * state, and then the shortest word that takes the state back to itself in two different ways, repeated. The
         * strings that are counted otherwise can miss the word, like {@code cd} in {@code ^(?:aaaa!|b(?:cd|cd)*e)$}.
         *
         * @return the code points before the word and of the word, or null if they are not found.
         */
        private int[][] pumpingString(int q, int c, int[] component) {
            int[] prefix = pathFromStart(q);
            int[] word = shortestAmbiguousCycle(q, c, component);
            return prefix == null || word == null ? null : new int[][] {prefix, word};
        }

        /**
         * @return the code points of the shortest path from the start to a state, or null.
         */
        private int[] pathFromStart(int state) {
            int[] previous = new int[n];
            Arrays.fill(previous, -2);
            previous[0] = -1;
            Deque<Integer> queue = new ArrayDeque<>();
            queue.add(0);
            while (!queue.isEmpty()) {
                int s = queue.remove();
                if (s == state) {
                    List<Integer> reversed = new ArrayList<>();
                    for (int p = s; p > 0; p = previous[p]) {
                        reversed.add(graph.getLabel(p).getFirst());
                    }
                    int[] result = new int[reversed.size()];
                    for (int i = 0; i < result.length; i++) {
                        result[i] = reversed.get(result.length - 1 - i);
                    }
                    return result;
                }
                for (int t : successors[s]) {
                    // An end position consumes nothing and is only reached at the end, so it is not on the way.
                    if (keep[t] && previous[t] == -2 && !graph.isEndPosition(t)) {
                        previous[t] = s;
                        queue.add(t);
                    }
                }
            }
            return null;
        }

        /**
         * Finds the shortest cycle of the component of (q, q) in the product of two copies that goes from (q, q) back
         * to it, with two paths that differ somewhere: they are at different states, or take different edges.
         *
         * @return the code points of the word that the cycle reads, or null.
         */
        private int[] shortestAmbiguousCycle(int q, int c, int[] component) {
            // A node is a pair of states, and whether the paths differed yet.
            int total = n * n;
            int[] previous = new int[2 * total];
            Arrays.fill(previous, -1);
            int start = q * n + q;
            previous[start] = start;
            Deque<Integer> queue = new ArrayDeque<>();
            queue.add(start);
            while (!queue.isEmpty()) {
                int node = queue.remove();
                boolean split = node >= total;
                int pair = split ? node - total : node;
                int p = pair / n;
                int r = pair % n;
                context.spend((long) successors[p].length * successors[r].length + 1);
                for (int i = 0; i < successors[p].length; i++) {
                    int a = successors[p][i];
                    for (int j = 0; j < successors[r].length; j++) {
                        int b = successors[r][j];
                        if (!inner[a] || !inner[b] || component[a * n + b] != c || !compatible(a, b)) {
                            continue;
                        }
                        boolean differs = split || a != b || (p == r && i != j);
                        int next = (differs ? total : 0) + a * n + b;
                        if (previous[next] >= 0) {
                            continue;
                        }
                        previous[next] = node;
                        if (next == total + start) {
                            List<Integer> reversed = new ArrayList<>();
                            for (int m = next; m != start; m = previous[m]) {
                                int at = m >= total ? m - total : m;
                                reversed.add(graph.getLabel(at / n).intersection(graph.getLabel(at % n)).getFirst());
                            }
                            int[] result = new int[reversed.size()];
                            for (int k = 0; k < result.length; k++) {
                                result[k] = reversed.get(result.length - 1 - k);
                            }
                            return result;
                        }
                        queue.add(next);
                    }
                }
            }
            return null;
        }

        /**
         * @return true if paths split in the states and the states are in an atomic region that is safe.
         */
        private boolean isSplitInSafeRegion(int a, int b) {
            if (graph.getRegionCount() == 0) {
                return false;
            }
            BitSet regions = regionsOf(a);
            regions.and(regionsOf(b));
            return hasSafeRegion(regions);
        }

        // ---- Atomic groups and possessive quantifiers (heuristic) ----

        /**
         * @return the atomic regions that have a state, from the innermost to the outermost.
         */
        private BitSet regionsOf(int state) {
            BitSet regions = new BitSet();
            for (int region = graph.getRegion(state); region >= 0; region = graph.getRegionParent(region)) {
                regions.set(region);
            }
            return regions;
        }

        /**
         * Checks if any of the regions can be backtracked into without a risk. An ambiguity inside of one is not a risk.
         */
        private boolean hasSafeRegion(BitSet regions) {
            if (regions == null) {
                return false;
            }
            for (int region = regions.nextSetBit(0); region >= 0; region = regions.nextSetBit(region + 1)) {
                if (isRegionSafe(region)) {
                    return true;
                }
            }
            return false;
        }

        /**
         * A region is safe if its body has no ambiguity when it starts at the beginning and the engine stops at its first
         * match, which is what happens when the engine does not backtrack into it after it matched.
         */
        private boolean isRegionSafe(int region) {
            // The result is kept for the analyses of the groups this one is inside of, so that each group is
            // analyzed once, and not once for each group around it, which grows exponentially with the nesting.
            PatternNode key = graph.getRegionKey(region);
            Boolean cached = context.regionSafe.get(key);
            if (cached == null) {
                try {
                    PatternNode body = graph.getRegionBody(region);
                    cached = analyze(body, false, true, maxLength, context).getKind() == Kind.NONE;
                } catch (PatternAnalysisException e) {
                    if (context.isExhausted()) {
                        throw e;
                    }
                    cached = false;
                }
                context.regionSafe.put(key, cached);
            }
            return cached;
        }

        // ---- Polynomial: two states in different cycles ----

        private PatternAmbiguity findPolynomial() {
            findCycles();

            // Reachability between the states that are in a cycle.
            List<Integer> cycleStates = new ArrayList<>();
            for (int s = 0; s < n; s++) {
                if (inner[s] && cyclic[s]) {
                    cycleStates.add(s);
                }
            }
            long budget = MAX_TRIPLE_NODES;
            for (int p : cycleStates) {
                BitSet reachable = reachableFrom(p);
                for (int q : cycleStates) {
                    if (p == q || cycleComponent[p] == cycleComponent[q] || !reachable.get(q)) {
                        continue;
                    }
                    int[] visited = new int[1];
                    if (hasTriplePath(p, q, (int) Math.min(budget, Integer.MAX_VALUE), visited)) {
                        // Heuristic: the paths split in p, where the engine stays in the loop or leaves it to go to q,
                        // and an atomic group does not give back what it matched.
                        if (!isSplitInSafeRegion(p, p) && !isUniversal(p) && !isUniversal(q)) {
                            int first = graph.getOffset(p);
                            return risk(Kind.POLYNOMIAL, first, graph.getOffset(q), p == 0, 0);
                        }
                    }
                    budget -= visited[0];
                    if (budget <= 0) {
                        throw new PatternAnalysisException(
                                "The pattern is too complex to be analyzed for backtracking");
                    }
                }
            }
            return null;
        }

        private BitSet reachableFrom(int start) {
            BitSet seen = new BitSet(n);
            Deque<Integer> pending = new ArrayDeque<>();
            for (int t : successors[start]) {
                if (inner[t] && !seen.get(t)) {
                    seen.set(t);
                    pending.push(t);
                }
            }
            while (!pending.isEmpty()) {
                int s = pending.pop();
                for (int t : successors[s]) {
                    if (inner[t] && !seen.get(t)) {
                        seen.set(t);
                        pending.push(t);
                    }
                }
            }
            return seen;
        }

        /**
         * Finds the strongly connected components of the automaton, and the states that are in a cycle.
         */
        private void findComponents(int[] component, boolean[] cyclic) {
            Arrays.fill(component, -1);
            int[] index = new int[n];
            int[] low = new int[n];
            Arrays.fill(index, -1);
            boolean[] onStack = new boolean[n];
            int[] stack = new int[n];
            int stackSize = 0;
            int[] callNode = new int[n];
            int[] callCursor = new int[n];
            int nextIndex = 0;
            int count = 0;
            for (int root = 0; root < n; root++) {
                if (index[root] >= 0 || !inner[root]) {
                    continue;
                }
                int depth = 0;
                callNode[0] = root;
                callCursor[0] = 0;
                index[root] = low[root] = nextIndex++;
                stack[stackSize++] = root;
                onStack[root] = true;
                while (depth >= 0) {
                    int node = callNode[depth];
                    boolean descended = false;
                    while (callCursor[depth] < successors[node].length) {
                        int target = successors[node][callCursor[depth]++];
                        if (!inner[target]) {
                            continue;
                        }
                        if (index[target] < 0) {
                            index[target] = low[target] = nextIndex++;
                            stack[stackSize++] = target;
                            onStack[target] = true;
                            depth++;
                            callNode[depth] = target;
                            callCursor[depth] = 0;
                            descended = true;
                            break;
                        } else if (onStack[target]) {
                            low[node] = Math.min(low[node], index[target]);
                        }
                    }
                    if (descended) {
                        continue;
                    }
                    if (low[node] == index[node]) {
                        List<Integer> members = new ArrayList<>();
                        int member;
                        do {
                            member = stack[--stackSize];
                            onStack[member] = false;
                            component[member] = count;
                            members.add(member);
                        } while (member != node);
                        if (members.size() > 1) {
                            for (int m : members) {
                                cyclic[m] = true;
                            }
                        }
                        count++;
                    }
                    depth--;
                    if (depth >= 0) {
                        int parent = callNode[depth];
                        low[parent] = Math.min(low[parent], low[node]);
                    }
                }
            }
            // A state with an edge to itself is in a cycle.
            for (int s = 0; s < n; s++) {
                for (int t : successors[s]) {
                    if (t == s && inner[s]) {
                        cyclic[s] = true;
                    }
                }
            }
        }

        /**
         * Looks for a word that takes the automaton from p to p, p to q, and q to q, which is a path from (p, p, q)
         * to (p, q, q) in the product of three copies.
         *
         * <p>The search is breadth first, since the word is often short and a depth first search can spend the budget
         * far from it, and the nodes are numbers in a hash set of ints: n is at most
         * {@link PatternAmbiguityGraph#MAX_STATES}, so n^3 fits in an int, and boxed numbers took over 100 MB.
         */
        private boolean hasTriplePath(int p, int q, int budget, int[] visitedCount) {
            IntSet seen = new IntSet();
            int start = (p * n + p) * n + q;
            int goal = (p * n + q) * n + q;
            seen.add(start);
            // The nodes in the order they were found, which is the queue of the search.
            int[] queue = new int[16];
            int size = 0;
            queue[size++] = start;
            long steps = 0;
            for (int head = 0; head < size; head++) {
                int node = queue[head];
                int c = node % n;
                int b = (node / n) % n;
                int a = node / n / n;
                for (int a2 : successors[a]) {
                    if (!inner[a2]) {
                        continue;
                    }
                    for (int b2 : successors[b]) {
                        steps++;
                        if (!inner[b2] || !compatible(a2, b2)) {
                            continue;
                        }
                        PatternCharSet ab = graph.getLabel(a2).intersection(graph.getLabel(b2));
                        for (int c2 : successors[c]) {
                            steps++;
                            if (!inner[c2] || !compatible(a2, c2)
                                    || !compatible(b2, c2)
                                    || ab.intersection(graph.getLabel(c2)).isEmpty()) {
                                continue;
                            }
                            int target = (a2 * n + b2) * n + c2;
                            if (target == goal) {
                                visitedCount[0] = seen.size();
                                context.spend(steps);
                                return true;
                            }
                            if (seen.add(target)) {
                                if (seen.size() > budget) {
                                    visitedCount[0] = seen.size();
                                    throw new PatternAnalysisException(
                                            "The pattern is too complex to be analyzed for backtracking");
                                }
                                if (size == queue.length) {
                                    queue = Arrays.copyOf(queue, size * 2);
                                }
                                queue[size++] = target;
                            }
                        }
                    }
                }
                context.spend(steps);
                steps = 0;
            }
            visitedCount[0] = seen.size();
            return false;
        }

        /**
         * A set of ints that are not negative, with open addressing.
         */
        private static final class IntSet {
            private int[] table = new int[64];
            private int size;

            IntSet() {
                Arrays.fill(table, -1);
            }

            int size() {
                return size;
            }

            /**
             * @return true if the value was not in the set.
             */
            boolean add(int value) {
                if (2 * (size + 1) > table.length) {
                    int[] old = table;
                    table = new int[old.length * 2];
                    Arrays.fill(table, -1);
                    for (int v : old) {
                        if (v >= 0) {
                            insert(v);
                        }
                    }
                }
                if (insert(value)) {
                    size++;
                    return true;
                }
                return false;
            }

            private boolean insert(int value) {
                int mask = table.length - 1;
                int i = (value * 0x9E3779B9) >>> 1 & mask;
                while (table[i] >= 0) {
                    if (table[i] == value) {
                        return false;
                    }
                    i = (i + 1) & mask;
                }
                table[i] = value;
                return true;
            }
        }

        /**
         * Checks if every string that follows a state is accepted, so there is no input that makes the engine fail
         * after reaching the state.
         */
        private boolean isUniversal(int state) {
            if (universal[state] == 0) {
                boolean result;
                try {
                    List<List<PatternNfa.Edge>> edges = new ArrayList<>();
                    for (int s = 0; s <= n; s++) {
                        edges.add(new ArrayList<PatternNfa.Edge>());
                    }
                    for (int s = 0; s < n; s++) {
                        if (!keep[s]) {
                            continue;
                        }
                        for (int t : successors[s]) {
                            // The search loop is retrying at the next position after a failure, not a way for a
                            // match to go on, so it does not make the start accept everything.
                            if (keep[t] && !(s == 0 && t == 0)) {
                                PatternCharSet label = graph.isEndPosition(t) ? null : graph.getLabel(t);
                                edges.get(s).add(new PatternNfa.Edge(label, t));
                            }
                        }
                        if (finals[s]) {
                            edges.get(s).add(new PatternNfa.Edge(null, n));
                        }
                    }
                    PatternNfa nfa = new PatternNfa(edges, state, n);
                    // Building the whole automaton took seconds for big patterns; the answer is usually known after
                    // a few sets of states, at the first one that does not accept.
                    result = PatternDfa.acceptsEverything(nfa, MAX_UNIVERSAL_STATES);
                } catch (PatternAnalysisException e) {
                    result = false;
                }
                universal[state] = (byte) (result ? 1 : 2);
            }
            return universal[state] == 1;
        }
    }
}
