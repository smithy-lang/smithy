/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.BitSet;
import java.util.Collection;
import java.util.Collections;
import java.util.Comparator;
import java.util.Deque;
import java.util.EnumSet;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Builds the DFA of the strings for which a pattern finds a match, for patterns with anchors and lookarounds.
 *
 * <h2>How it works</h2>
 *
 * <p>The input {@code w} is read as {@code ⊢ w ⊣}, with a start and an end symbol that are not code points. The
 * pattern {@code p} is wrapped as {@code ⊢ Σ* p Σ* ⊣}, which is what finding a match anywhere means. The automaton is
 * an NFA over the classes of code points and the two symbols, with these kinds of edges:
 * <ul>
 * <li>Code point edges, and the start and end symbol edges of the wrapper.</li>
 * <li>Assertion edges for {@code ^}, {@code $}, {@code \b} and {@code \B}. They consume nothing and can be taken
 * when the symbol before and the symbol after the position satisfy them, so they are resolved in the epsilon
 * closure that is computed knowing the previous symbol and the next one.</li>
 * <li>Lookahead edges. A path that takes one carries an obligation: the rest of the input must start with a match of
 * the body (or must not, for a negative lookahead). An obligation is a state of the DFA of {@code body Σ* ⊣}, which is
 * built in the same way, so lookaheads can be nested. An obligation is dropped as soon as its DFA accepts everything
 * that follows or nothing, which decides it.</li>
 * <li>Lookbehind edges. The DFA of {@code ⊢ Σ* body} runs from the start of the input in lockstep with everything
 * else, and a path can take the edge if it accepts at that position (or does not, for a negative lookbehind).
 * Lookbehinds can be nested.</li>
 * </ul>
 * A state of the resulting DFA is the previous symbol, the states of the lookbehind DFAs, and the set of NFA states of
 * the paths with their obligations. It is built lazily, from the start, for the classes of code points.
 *
 * <h2>Semantics</h2>
 *
 * <p>The result is the set of strings in which {@link java.util.regex.Matcher#find()} finds a match, except:
 * <ul>
 * <li>{@code $} matches only at the end of the input, like {@code \z} and like ECMA 262, and not before a final line
 * terminator like it does in Java.</li>
 * <li>{@code \b} and {@code \B} use the ASCII word characters {@code [A-Za-z0-9_]}, like ECMA 262 without flags and
 * Java 21 and later. Java 8 and 17 also count other letters and digits. With {@code UNICODE_CHARACTER_CLASS}, they use
 * the word characters of {@code \w} with that flag, like Java. Without it, Java also counts a non-spacing mark after a
 * letter or a digit as a word character, so it does not find {@code a\b} in "a" followed by U+0301 (a combining
 * acute accent), and the automaton does.</li>
 * <li>Code points are read as code points everywhere, like RE2 and Rust. Java reads lookbehinds over supplementary
 * code points by chars: {@code (?<=\x{1F600})} never matches in Java 8 to 25, and {@code a(?<!(.){3})} counts the two
 * chars of a supplementary code point as two. Java can also start {@code find()} inside of a surrogate pair: all the
 * JDKs find {@code \B} between the two chars of U+1F600 in "1", U+1F600, "1", and Java 8 finds {@code [^\p{L}]} in
 * U+10400, which is a letter.</li>
 * <li>{@code \R} can match the {@code \r} of a {@code \r\n} alone, like Java 9 and later. In Java 8 it is atomic, so
 * {@code ^\R\n$} does not match {@code "\r\n"}.</li>
 * </ul>
 * {@code \G} is the start of the input, which is what it is for the first call to {@code find()}, and {@code \Z} is
 * the end of the input or before a final line terminator, like in Java.
 *
 * <p>Backreferences, atomic groups, possessive quantifiers, the {@code MULTILINE} and {@code CANON_EQ} flags,
 * lookbehinds inside of lookaheads and lookaheads inside of lookbehinds are not supported. Neither is a group repeated
 * more than once that can match the empty string only with an anchor or a lookaround, like {@code (\s|\B){2}}: Java
 * ends a loop after an iteration that matches the empty string, even below the minimum (depending on how it compiles
 * the loop), while the automaton can match a code point after it, like RE2 and Rust.
 */
final class PatternMatchDfaBuilder {

    /**
     * The most edges of the NFA followed for each state of the limit, for small limits.
     */
    private static final long WORK_PER_STATE = 50_000;

    /**
     * The most edges of the NFA followed, whatever the limit of states. Java 8 follows about 70 million a second on a
     * laptop, so this is about 7 s. The patterns of the AWS models follow at most 1.5e8 with the limit of 10,000 states
     * of the rewriter, and all the others less than 5e7. It does not grow with the limit of states, since a state of
     * the DFA can have as many configurations as the limit, and 100,000 states took over 20 s.
     */
    private static final long MAX_WORK = 500_000_000L;

    private static final int EPSILON = 0;
    private static final int CHARS = 1;
    private static final int START_SYMBOL = 2;
    private static final int END_SYMBOL = 3;
    private static final int ASSERT = 4;
    private static final int LOOKBEHIND = 5;
    private static final int LOOKAHEAD = 6;

    private static final int AT_START = 0;
    private static final int AT_END = 1;
    private static final int WORD_BOUNDARY = 2;
    private static final int NOT_WORD_BOUNDARY = 3;
    // Not between the \r and the \n of a \r\n.
    private static final int NOT_INSIDE_CRLF = 4;
    // \b and \B with UNICODE_CHARACTER_CLASS, which use the word characters of \w with that flag.
    private static final int UNICODE_WORD_BOUNDARY = 5;
    private static final int UNICODE_NOT_WORD_BOUNDARY = 6;

    private static final PatternCharSet ASCII_WORD = PatternCharSet.builder()
            .add('0', '9')
            .add('A', 'Z')
            .add('_')
            .add('a', 'z')
            .build();

    private static final PatternCharSet LINE_TERMINATORS = PatternCharSet.builder()
            .add('\n')
            .add('\r')
            .add(0x85)
            .add(0x2028, 0x2029)
            .build();

    private static final class Edge {
        private final int kind;
        private final int argument;
        private final int target;
        private final PatternCharSet chars;
        private BitSet classes;

        Edge(int kind, int argument, int target, PatternCharSet chars) {
            this.kind = kind;
            this.argument = argument;
            this.target = target;
            this.chars = chars;
        }
    }

    private static final class Fragment {
        private final int start;
        private final int end;

        Fragment(int start, int end) {
            this.start = start;
            this.end = end;
        }
    }

    private static final class Lookaround {
        private final boolean ahead;
        private final boolean negated;
        // For a lookahead: the start of the body, the loop after it, and the final state after the end symbol.
        // For a lookbehind: the start of the tracker, and the end of the body, where the tracker accepts.
        private int start;
        private int tail;
        private int end;

        Lookaround(boolean ahead, boolean negated) {
            this.ahead = ahead;
            this.negated = negated;
        }
    }

    private final List<List<Edge>> edges = new ArrayList<>();
    private final List<Lookaround> lookarounds = new ArrayList<>();
    private final int maxStates;
    private final long maxWork;
    private long work;
    // The states of the DFA of the pattern built so far.
    private int builtStates;
    private final Deque<Boolean> enclosingLookarounds = new ArrayDeque<>();

    private int mainStart;
    private int mainTail;
    private int mainFinal;

    private PatternCharSet[] classes;
    private boolean[] wordClass;
    // The word characters of \w with UNICODE_CHARACTER_CLASS, or null if no assertion uses them.
    private PatternCharSet unicodeWord;
    private boolean[] unicodeWordClass;
    private int start;
    private int end;
    private int none;

    private LookaheadDfa[] lookaheadDfas;

    private PatternMatchDfaBuilder(int maxStates) {
        this.maxStates = maxStates;
        this.maxWork = Math.min((long) maxStates * WORK_PER_STATE, MAX_WORK);
    }

    static PatternDfa build(PatternNode root, int maxStates) {
        PatternMatchDfaBuilder builder = new PatternMatchDfaBuilder(maxStates);
        builder.buildNfa(root);
        builder.prepareClasses();
        return builder.buildDfa();
    }

    // ---- The NFA ----

    private int newState() {
        if (edges.size() >= maxStates) {
            throw tooLarge();
        }
        edges.add(new ArrayList<Edge>());
        return edges.size() - 1;
    }

    /**
     * Counts the edges that are followed, and fails when there are too many. A state of the DFA can have as many
     * configurations as the limit of states, so the limit of states alone lets the construction take minutes.
     */
    private void spend(int amount) {
        work += amount;
        if (work > maxWork) {
            throw new PatternAnalysisException("The pattern needs too much work to be analyzed: the limit of "
                    + maxWork + " steps was reached after building " + builtStates + " of at most " + maxStates
                    + " states", null, true);
        }
    }

    private PatternAnalysisException tooLarge() {
        return new PatternAnalysisException("The pattern needs more than " + maxStates + " states to be analyzed",
                null,
                true);
    }

    private void edge(int from, int kind, int argument, int to, PatternCharSet chars) {
        edges.get(from).add(new Edge(kind, argument, to, chars));
    }

    private void epsilon(int from, int to) {
        edge(from, EPSILON, 0, to, null);
    }

    private Fragment chars(PatternCharSet set) {
        int s = newState();
        int e = newState();
        edge(s, CHARS, 0, e, set);
        return new Fragment(s, e);
    }

    private Fragment assertion(int kind) {
        int s = newState();
        int e = newState();
        edge(s, ASSERT, kind, e, null);
        return new Fragment(s, e);
    }

    private Fragment empty() {
        int s = newState();
        int e = newState();
        epsilon(s, e);
        return new Fragment(s, e);
    }

    private Fragment concat(Fragment a, Fragment b) {
        if (a == null) {
            return b;
        }
        epsilon(a.end, b.start);
        return new Fragment(a.start, b.end);
    }

    private Fragment alternate(List<Fragment> alternatives) {
        int s = newState();
        int e = newState();
        for (Fragment alternative : alternatives) {
            epsilon(s, alternative.start);
            epsilon(alternative.end, e);
        }
        return new Fragment(s, e);
    }

    private Fragment loop(Fragment body, boolean nullable) {
        int s = newState();
        int e = newState();
        epsilon(s, body.start);
        epsilon(body.end, body.start);
        epsilon(body.end, e);
        if (nullable) {
            epsilon(s, e);
        }
        return new Fragment(s, e);
    }

    private void buildNfa(PatternNode root) {
        Fragment pattern = root.accept(new Visitor());
        mainStart = newState();
        int search = newState();
        mainTail = newState();
        mainFinal = newState();
        edge(mainStart, START_SYMBOL, 0, search, null);
        edge(search, CHARS, 0, search, PatternCharSet.FULL);
        epsilon(search, pattern.start);
        epsilon(pattern.end, mainTail);
        edge(mainTail, CHARS, 0, mainTail, PatternCharSet.FULL);
        edge(mainTail, END_SYMBOL, 0, mainFinal, null);
    }

    private interface FragmentSupplier {
        Fragment get();
    }

    private Fragment lookaround(boolean ahead, boolean negated, PatternNode node, FragmentSupplier body) {
        for (boolean enclosing : enclosingLookarounds) {
            if (enclosing != ahead) {
                throw new PatternAnalysisException(
                        "A lookahead inside of a lookbehind, or a lookbehind inside of a lookahead, is not supported",
                        node);
            }
        }
        enclosingLookarounds.push(ahead);
        Fragment fragment;
        try {
            fragment = body.get();
        } finally {
            enclosingLookarounds.pop();
        }
        // The id is given after the body, so nested lookarounds have smaller ids.
        Lookaround lookaround = new Lookaround(ahead, negated);
        int id = lookarounds.size();
        lookarounds.add(lookaround);
        if (ahead) {
            int tail = newState();
            int last = newState();
            epsilon(fragment.end, tail);
            edge(tail, CHARS, 0, tail, PatternCharSet.FULL);
            edge(tail, END_SYMBOL, 0, last, null);
            lookaround.start = fragment.start;
            lookaround.tail = tail;
            lookaround.end = last;
        } else {
            int trackerStart = newState();
            int loop = newState();
            edge(trackerStart, START_SYMBOL, 0, loop, null);
            edge(loop, CHARS, 0, loop, PatternCharSet.FULL);
            epsilon(loop, fragment.start);
            lookaround.start = trackerStart;
            lookaround.end = fragment.end;
        }
        int s = newState();
        int e = newState();
        edge(s, ahead ? LOOKAHEAD : LOOKBEHIND, id, e, null);
        return new Fragment(s, e);
    }

    /**
     * With UNICODE_CHARACTER_CLASS, Java uses the word characters of {@code \w} for {@code \b} and {@code \B}.
     */
    private boolean usesUnicodeWord(PatternNode.Anchor node) {
        if (!node.getFlags().contains(PatternFlag.UNICODE_CHARACTER_CLASS)) {
            return false;
        }
        if (unicodeWord == null) {
            unicodeWord = PatternCharSets.charSet(PatternNode.PredefinedClass.of(PatternNode.PredefinedClass.Kind.WORD,
                    EnumSet.of(PatternFlag.UNICODE_CHARACTER_CLASS)));
        }
        return true;
    }

    /**
     * @param assertions True if anchors and lookarounds can match the empty string, false if they cannot.
     * @return true if the node can match the empty string.
     */
    private static boolean matchesEmpty(PatternNode node, boolean assertions) {
        if (node instanceof PatternNode.Anchor) {
            return assertions;
        } else if (node instanceof PatternNode.Group) {
            switch (((PatternNode.Group) node).getKind()) {
                case LOOKAHEAD:
                case NEGATIVE_LOOKAHEAD:
                case LOOKBEHIND:
                case NEGATIVE_LOOKBEHIND:
                    return assertions;
                default:
                    return matchesEmpty(((PatternNode.Group) node).getBody(), assertions);
            }
        } else if (node instanceof PatternNode.Sequence) {
            for (PatternNode element : ((PatternNode.Sequence) node).getElements()) {
                if (!matchesEmpty(element, assertions)) {
                    return false;
                }
            }
            return true;
        } else if (node instanceof PatternNode.Alternation) {
            for (PatternNode alternative : ((PatternNode.Alternation) node).getAlternatives()) {
                if (matchesEmpty(alternative, assertions)) {
                    return true;
                }
            }
            return false;
        } else if (node instanceof PatternNode.Repeat) {
            PatternNode.Repeat repeat = (PatternNode.Repeat) node;
            return repeat.getMin() == 0 || matchesEmpty(repeat.getBody(), assertions);
        }
        return false;
    }

    /**
     * @return true if the node can match a code point, false if it can only match the empty string.
     */
    private static boolean matchesCodePoints(PatternNode node) {
        if (node instanceof PatternNode.Anchor) {
            return false;
        } else if (node instanceof PatternNode.Group) {
            switch (((PatternNode.Group) node).getKind()) {
                case LOOKAHEAD:
                case NEGATIVE_LOOKAHEAD:
                case LOOKBEHIND:
                case NEGATIVE_LOOKBEHIND:
                    return false;
                default:
                    return matchesCodePoints(((PatternNode.Group) node).getBody());
            }
        } else if (node instanceof PatternNode.Repeat) {
            PatternNode.Repeat repeat = (PatternNode.Repeat) node;
            return repeat.getMax() != 0 && matchesCodePoints(repeat.getBody());
        }
        for (PatternNode child : node.getChildren()) {
            if (matchesCodePoints(child)) {
                return true;
            }
        }
        return node.getChildren().isEmpty() && !(node instanceof PatternNode.Sequence);
    }

    private final class Visitor extends PatternNode.Visitor.Default<Fragment> {

        @Override
        protected Fragment getDefault(PatternNode node) {
            throw new PatternAnalysisException("This construct is not supported: " + node, node);
        }

        @Override
        public Fragment visitLiteral(PatternNode.Literal node) {
            return chars(PatternCharSets.charSet(node));
        }

        @Override
        public Fragment visitDot(PatternNode.Dot node) {
            return chars(PatternCharSets.charSet(node));
        }

        @Override
        public Fragment visitPredefinedClass(PatternNode.PredefinedClass node) {
            return chars(PatternCharSets.charSet(node));
        }

        @Override
        public Fragment visitProperty(PatternNode.Property node) {
            return chars(PatternCharSets.charSet(node));
        }

        @Override
        public Fragment visitCharClass(PatternNode.CharClass node) {
            return chars(PatternCharSets.charSet(node));
        }

        @Override
        public Fragment visitLineBreak(PatternNode.LineBreak node) {
            List<Fragment> alternatives = new ArrayList<>();
            alternatives.add(concat(chars(PatternCharSet.of('\r')), chars(PatternCharSet.of('\n'))));
            alternatives.add(chars(PatternCharSet.builder().add(0x0A, 0x0D).add(0x85).add(0x2028, 0x2029).build()));
            return alternate(alternatives);
        }

        @Override
        public Fragment visitAnchor(final PatternNode.Anchor node) {
            boolean multiline = node.getFlags().contains(PatternFlag.MULTILINE);
            switch (node.getKind()) {
                case LINE_START:
                    if (multiline) {
                        return getDefault(node);
                    }
                    return assertion(AT_START);
                case INPUT_START:
                case LAST_MATCH_END:
                    return assertion(AT_START);
                case LINE_END:
                    if (multiline) {
                        return getDefault(node);
                    }
                    return assertion(AT_END);
                case INPUT_END:
                    return assertion(AT_END);
                case WORD_BOUNDARY:
                    return assertion(usesUnicodeWord(node) ? UNICODE_WORD_BOUNDARY : WORD_BOUNDARY);
                case NOT_WORD_BOUNDARY:
                    return assertion(usesUnicodeWord(node) ? UNICODE_NOT_WORD_BOUNDARY : NOT_WORD_BOUNDARY);
                case INPUT_END_BEFORE_TERMINATOR:
                    // \Z is a lookahead for an optional line terminator and the end.
                    return lookaround(true, false, node, new FragmentSupplier() {
                        @Override
                        public Fragment get() {
                            Fragment terminator;
                            if (node.getFlags().contains(PatternFlag.UNIX_LINES)) {
                                terminator = chars(PatternCharSet.of('\n'));
                            } else {
                                List<Fragment> alternatives = new ArrayList<>();
                                alternatives.add(concat(chars(PatternCharSet.of('\r')),
                                        chars(PatternCharSet.of('\n'))));
                                alternatives.add(chars(LINE_TERMINATORS));
                                terminator = alternate(alternatives);
                            }
                            List<Fragment> optional = new ArrayList<>();
                            optional.add(terminator);
                            optional.add(empty());
                            Fragment body = concat(alternate(optional), assertion(AT_END));
                            // Java does not match \Z between the \r and the \n of a final \r\n.
                            return node.getFlags().contains(PatternFlag.UNIX_LINES)
                                    ? body
                                    : concat(assertion(NOT_INSIDE_CRLF), body);
                        }
                    });
                default:
                    return getDefault(node);
            }
        }

        @Override
        public Fragment visitSequence(PatternNode.Sequence node) {
            Fragment result = null;
            List<PatternNode> elements = node.getElements();
            boolean[] runs = PatternCharSets.literalRuns(elements);
            for (int i = 0; i < elements.size(); i++) {
                result = concat(result,
                        runs[i]
                                ? chars(PatternCharSets.literalInRun((PatternNode.Literal) elements.get(i)))
                                : elements.get(i).accept(this));
            }
            return result == null ? empty() : result;
        }

        @Override
        public Fragment visitAlternation(PatternNode.Alternation node) {
            List<Fragment> alternatives = new ArrayList<>();
            for (PatternNode alternative : node.getAlternatives()) {
                alternatives.add(alternative.accept(this));
            }
            return alternate(alternatives);
        }

        @Override
        public Fragment visitGroup(final PatternNode.Group node) {
            FragmentSupplier body = new FragmentSupplier() {
                @Override
                public Fragment get() {
                    return node.getBody().accept(Visitor.this);
                }
            };
            switch (node.getKind()) {
                case CAPTURING:
                case NAMED_CAPTURING:
                case NON_CAPTURING:
                    return node.getBody().accept(this);
                case LOOKAHEAD:
                    return lookaround(true, false, node, body);
                case NEGATIVE_LOOKAHEAD:
                    return lookaround(true, true, node, body);
                case LOOKBEHIND:
                    return lookaround(false, false, node, body);
                case NEGATIVE_LOOKBEHIND:
                    return lookaround(false, true, node, body);
                default:
                    return getDefault(node);
            }
        }

        @Override
        public Fragment visitRepeat(PatternNode.Repeat node) {
            if (node.getMode() == PatternNode.Repeat.Mode.POSSESSIVE) {
                return getDefault(node);
            }
            int min = node.getMin();
            int max = node.getMax();
            PatternNode body = node.getBody();
            if (max == 0) {
                return empty();
            }
            if (min > 1 && !matchesEmpty(body, false) && matchesEmpty(body, true) && matchesCodePoints(body)) {
                // Java ends a loop after an iteration that matches the empty string, even below the minimum, and
                // the NFA does not. That only changes the strings if the body matches the empty string at some
                // positions and not at others, fewer than min iterations match code points, and some do.
                throw new PatternAnalysisException("A group repeated more than once that can match the empty string "
                        + "only with an anchor or a lookaround is not supported", node);
            }
            Fragment result = null;
            if (max == PatternNode.Repeat.UNBOUNDED) {
                if (min == 0) {
                    return loop(body.accept(this), true);
                }
                for (int i = 1; i < min; i++) {
                    result = concat(result, body.accept(this));
                }
                return concat(result, loop(body.accept(this), false));
            }
            for (int i = 0; i < min; i++) {
                result = concat(result, body.accept(this));
            }
            // Nested optional copies: (x(x(x)?)?)?
            Fragment optional = null;
            for (int i = max - min; i > 0; i--) {
                Fragment copy = body.accept(this);
                Fragment inner = optional == null ? copy : concat(copy, optional);
                List<Fragment> choices = new ArrayList<>();
                choices.add(inner);
                choices.add(empty());
                optional = alternate(choices);
            }
            if (optional != null) {
                result = concat(result, optional);
            }
            return result == null ? empty() : result;
        }
    }

    // ---- Symbols ----

    private void prepareClasses() {
        List<PatternCharSet> sets = new ArrayList<>();
        sets.add(ASCII_WORD);
        if (unicodeWord != null) {
            sets.add(unicodeWord);
        }
        sets.add(PatternCharSet.of('\r'));
        sets.add(PatternCharSet.of('\n'));
        for (List<Edge> list : edges) {
            for (Edge edge : list) {
                if (edge.kind == CHARS) {
                    sets.add(edge.chars);
                }
            }
        }
        classes = PatternDfa.refine(new ArrayList<>(new LinkedHashSet<>(sets)));
        start = classes.length;
        end = classes.length + 1;
        none = classes.length + 2;
        wordClass = new boolean[classes.length];
        for (int c = 0; c < classes.length; c++) {
            wordClass[c] = ASCII_WORD.contains(classes[c].getFirst());
        }
        if (unicodeWord != null) {
            unicodeWordClass = new boolean[classes.length];
            for (int c = 0; c < classes.length; c++) {
                unicodeWordClass[c] = unicodeWord.contains(classes[c].getFirst());
            }
        }
        Map<PatternCharSet, BitSet> cache = new HashMap<>();
        for (List<Edge> list : edges) {
            for (Edge edge : list) {
                if (edge.kind == CHARS) {
                    BitSet bits = cache.get(edge.chars);
                    if (bits == null) {
                        bits = new BitSet(classes.length);
                        for (int c = 0; c < classes.length; c++) {
                            if (edge.chars.contains(classes[c].getFirst())) {
                                bits.set(c);
                            }
                        }
                        cache.put(edge.chars, bits);
                    }
                    edge.classes = bits;
                }
            }
        }
        lookaheadDfas = new LookaheadDfa[lookarounds.size()];
    }

    private boolean isSingle(int symbol, int codePoint) {
        return symbol < classes.length && classes[symbol].contains(codePoint);
    }

    private boolean isWord(int symbol) {
        return symbol < classes.length && wordClass[symbol];
    }

    private boolean isUnicodeWord(int symbol) {
        return symbol < classes.length && unicodeWordClass[symbol];
    }

    private boolean holds(int assertion, int previous, int next) {
        switch (assertion) {
            case AT_START:
                return previous == start;
            case AT_END:
                return next == end;
            case WORD_BOUNDARY:
                return isWord(previous) != isWord(next);
            case NOT_WORD_BOUNDARY:
                return isWord(previous) == isWord(next);
            case UNICODE_WORD_BOUNDARY:
                return isUnicodeWord(previous) != isUnicodeWord(next);
            case UNICODE_NOT_WORD_BOUNDARY:
                return isUnicodeWord(previous) == isUnicodeWord(next);
            case NOT_INSIDE_CRLF:
                return !(isSingle(previous, '\r') && isSingle(next, '\n'));
            default:
                throw new IllegalStateException("Unknown assertion " + assertion);
        }
    }

    private boolean consumes(Edge edge, int symbol) {
        switch (edge.kind) {
            case CHARS:
                return symbol < classes.length && edge.classes.get(symbol);
            case START_SYMBOL:
                return symbol == start;
            case END_SYMBOL:
                return symbol == end;
            default:
                return false;
        }
    }

    // ---- Paths with obligations ----

    /**
     * A state of the NFA with the lookahead obligations of the path that got there, sorted. An obligation is the id of
     * the lookahead in the upper 32 bits and the state of its DFA in the lower 32 bits.
     */
    private static final class Config {
        private final int state;
        private final long[] obligations;

        Config(int state, long[] obligations) {
            this.state = state;
            this.obligations = obligations;
        }

        @Override
        public boolean equals(Object o) {
            return o instanceof Config
                    && ((Config) o).state == state
                    && Arrays.equals(((Config) o).obligations, obligations);
        }

        @Override
        public int hashCode() {
            return state * 31 + Arrays.hashCode(obligations);
        }
    }

    private static final Comparator<Config> CONFIG_ORDER = new Comparator<Config>() {
        @Override
        public int compare(Config a, Config b) {
            if (a.state != b.state) {
                return Integer.compare(a.state, b.state);
            }
            int length = Math.min(a.obligations.length, b.obligations.length);
            for (int i = 0; i < length; i++) {
                if (a.obligations[i] != b.obligations[i]) {
                    return Long.compare(a.obligations[i], b.obligations[i]);
                }
            }
            return Integer.compare(a.obligations.length, b.obligations.length);
        }
    };

    private static final long[] NO_OBLIGATIONS = new long[0];

    private static long[] withObligation(long[] obligations, long obligation) {
        int index = Arrays.binarySearch(obligations, obligation);
        if (index >= 0) {
            return obligations;
        }
        int insert = -index - 1;
        long[] result = new long[obligations.length + 1];
        System.arraycopy(obligations, 0, result, 0, insert);
        result[insert] = obligation;
        System.arraycopy(obligations, insert, result, insert + 1, obligations.length - insert);
        return result;
    }

    private LookaheadDfa lookaheadDfa(int id) {
        if (lookaheadDfas[id] == null) {
            lookaheadDfas[id] = new LookaheadDfa(lookarounds.get(id));
        }
        return lookaheadDfas[id];
    }

    /**
     * Follows the edges that consume nothing.
     *
     * @param lookbehindAccepts Whether each lookbehind accepts at the position, or null if there are none.
     */
    private Set<Config> close(Collection<Config> configs, int previous, int next, boolean[] lookbehindAccepts) {
        Set<Config> result = new HashSet<>(configs);
        Deque<Config> pending = new ArrayDeque<>(configs);
        while (!pending.isEmpty()) {
            Config config = pending.pop();
            spend(edges.get(config.state).size());
            for (Edge edge : edges.get(config.state)) {
                Config target = null;
                switch (edge.kind) {
                    case EPSILON:
                        target = new Config(edge.target, config.obligations);
                        break;
                    case ASSERT:
                        if (holds(edge.argument, previous, next)) {
                            target = new Config(edge.target, config.obligations);
                        }
                        break;
                    case LOOKBEHIND:
                        if (lookbehindAccepts[edge.argument] != lookarounds.get(edge.argument).negated) {
                            target = new Config(edge.target, config.obligations);
                        }
                        break;
                    case LOOKAHEAD:
                        long obligation = ((long) edge.argument << 32) | lookaheadDfa(edge.argument).initial();
                        target = new Config(edge.target, withObligation(config.obligations, obligation));
                        break;
                    default:
                        break;
                }
                if (target != null && result.add(target)) {
                    if (result.size() > maxStates) {
                        throw tooLarge();
                    }
                    pending.push(target);
                }
            }
        }
        return result;
    }

    /**
     * Consumes a symbol, after the closure.
     */
    private Config[] step(Collection<Config> closed, int previous, int symbol) {
        Set<Config> result = new HashSet<>();
        for (Config config : closed) {
            long[] obligations = stepObligations(config.obligations, previous, symbol);
            if (obligations == null) {
                continue;
            }
            spend(edges.get(config.state).size());
            for (Edge edge : edges.get(config.state)) {
                if (consumes(edge, symbol)) {
                    result.add(new Config(edge.target, obligations));
                }
            }
        }
        Config[] sorted = result.toArray(new Config[0]);
        Arrays.sort(sorted, CONFIG_ORDER);
        return sorted;
    }

    /**
     * Consumes each of some classes of code points, after the closure, which must be the same for all of them.
     *
     * <p>This goes through the edges once for all the classes, instead of once for each class, since a state can have
     * as many configurations and classes as an alternation of single code points has alternatives.
     *
     * @return the configurations after each class, sorted, or null for the classes that are not in the set.
     */
    private Config[][] stepAll(Collection<Config> closed, int previous, BitSet symbols) {
        List<Set<Config>> results = new ArrayList<>(Collections.<Set<Config>>nCopies(classes.length, null));
        // The obligations of a configuration after each class, computed when an edge needs them.
        long[][] stepped = new long[classes.length][];
        int[] steppedFor = new int[classes.length];
        int configId = 0;
        for (Config config : closed) {
            configId++;
            spend(edges.get(config.state).size());
            for (Edge edge : edges.get(config.state)) {
                if (edge.kind != CHARS) {
                    continue;
                }
                for (int c = edge.classes.nextSetBit(0); c >= 0; c = edge.classes.nextSetBit(c + 1)) {
                    if (!symbols.get(c)) {
                        continue;
                    }
                    long[] obligations = config.obligations;
                    if (obligations.length > 0) {
                        if (steppedFor[c] != configId) {
                            steppedFor[c] = configId;
                            stepped[c] = stepObligations(obligations, previous, c);
                        }
                        obligations = stepped[c];
                        if (obligations == null) {
                            continue;
                        }
                    }
                    Set<Config> result = results.get(c);
                    if (result == null) {
                        result = new HashSet<>();
                        results.set(c, result);
                    }
                    result.add(new Config(edge.target, obligations));
                }
            }
        }
        Config[][] sorted = new Config[classes.length][];
        for (int c = symbols.nextSetBit(0); c >= 0; c = symbols.nextSetBit(c + 1)) {
            Set<Config> result = results.get(c);
            sorted[c] = result == null ? new Config[0] : result.toArray(new Config[0]);
            Arrays.sort(sorted[c], CONFIG_ORDER);
        }
        return sorted;
    }

    /**
     * @return the obligations after the symbol, or null if one of them fails.
     */
    private long[] stepObligations(long[] obligations, int previous, int symbol) {
        if (obligations.length == 0) {
            return obligations;
        }
        spend(obligations.length);
        long[] result = NO_OBLIGATIONS;
        for (long obligation : obligations) {
            int id = (int) (obligation >>> 32);
            boolean negated = lookarounds.get(id).negated;
            LookaheadDfa dfa = lookaheadDfa(id);
            int next = dfa.step((int) obligation, previous, symbol);
            byte status = dfa.status(next);
            if (status == LookaheadDfa.UNIVERSAL) {
                if (negated) {
                    return null;
                }
            } else if (status == LookaheadDfa.DEAD) {
                if (!negated) {
                    return null;
                }
            } else {
                result = withObligation(result, ((long) id << 32) | next);
            }
        }
        return result;
    }

    /**
     * The DFA of {@code body Σ* ⊣} of a lookahead, built lazily. The previous symbol is not part of its states, since it
     * is the same as the one of the automaton that has the obligation.
     */
    private final class LookaheadDfa {
        static final byte UNKNOWN = 0;
        static final byte UNIVERSAL = 1;
        static final byte DEAD = 2;

        private final Lookaround lookaround;
        private final List<Config[]> states = new ArrayList<>();
        private final List<Byte> statuses = new ArrayList<>();
        private final Map<List<Config>, Integer> ids = new HashMap<>();
        private final Map<Long, Integer> transitions = new HashMap<>();
        private final int initial;

        LookaheadDfa(Lookaround lookaround) {
            this.lookaround = lookaround;
            this.initial = intern(new Config[] {new Config(lookaround.start, NO_OBLIGATIONS)});
        }

        int initial() {
            return initial;
        }

        byte status(int state) {
            return statuses.get(state);
        }

        int step(int state, int previous, int symbol) {
            long key = ((long) state * (none + 1) + previous) * (none + 1) + symbol;
            Integer cached = transitions.get(key);
            if (cached != null) {
                return cached;
            }
            Set<Config> closed = close(Arrays.asList(states.get(state)), previous, symbol, null);
            int result = intern(PatternMatchDfaBuilder.this.step(closed, previous, symbol));
            transitions.put(key, result);
            return result;
        }

        private int intern(Config[] configs) {
            List<Config> key = Arrays.asList(configs);
            Integer id = ids.get(key);
            if (id == null) {
                if (states.size() >= maxStates) {
                    throw tooLarge();
                }
                id = states.size();
                ids.put(key, id);
                states.add(configs);
                byte status = configs.length == 0 ? DEAD : UNKNOWN;
                for (Config config : configs) {
                    if ((config.state == lookaround.tail || config.state == lookaround.end)
                            && config.obligations.length == 0) {
                        status = UNIVERSAL;
                    }
                }
                statuses.add(status);
            }
            return id;
        }
    }

    // ---- The DFA of the whole pattern ----

    /**
     * A state of the automaton of the pattern: the previous symbol, the states of the lookbehinds, and the paths.
     */
    private static final class GlobalState {
        private final int previous;
        private final BitSet[] trackers;
        private final Config[] configs;

        GlobalState(int previous, BitSet[] trackers, Config[] configs) {
            this.previous = previous;
            this.trackers = trackers;
            this.configs = configs;
        }

        @Override
        public boolean equals(Object o) {
            if (!(o instanceof GlobalState)) {
                return false;
            }
            GlobalState other = (GlobalState) o;
            return other.previous == previous
                    && Arrays.equals(other.trackers, trackers)
                    && Arrays.equals(other.configs, configs);
        }

        @Override
        public int hashCode() {
            return (previous * 31 + Arrays.hashCode(trackers)) * 31 + Arrays.hashCode(configs);
        }
    }

    private BitSet closeTracker(BitSet states, int previous, int next, boolean[] accepts) {
        BitSet result = (BitSet) states.clone();
        Deque<Integer> pending = new ArrayDeque<>();
        for (int s = result.nextSetBit(0); s >= 0; s = result.nextSetBit(s + 1)) {
            pending.push(s);
        }
        while (!pending.isEmpty()) {
            int state = pending.pop();
            spend(edges.get(state).size());
            for (Edge edge : edges.get(state)) {
                boolean follow;
                switch (edge.kind) {
                    case EPSILON:
                        follow = true;
                        break;
                    case ASSERT:
                        follow = holds(edge.argument, previous, next);
                        break;
                    case LOOKBEHIND:
                        follow = accepts[edge.argument] != lookarounds.get(edge.argument).negated;
                        break;
                    default:
                        follow = false;
                        break;
                }
                if (follow && !result.get(edge.target)) {
                    result.set(edge.target);
                    pending.push(edge.target);
                }
            }
        }
        return result;
    }

    private BitSet stepTracker(BitSet closed, int symbol) {
        BitSet result = new BitSet();
        for (int s = closed.nextSetBit(0); s >= 0; s = closed.nextSetBit(s + 1)) {
            spend(edges.get(s).size());
            for (Edge edge : edges.get(s)) {
                if (consumes(edge, symbol)) {
                    result.set(edge.target);
                }
            }
        }
        return result;
    }

    private GlobalState stepGlobal(GlobalState state, int symbol) {
        int previous = state.previous;
        int count = lookarounds.size();
        boolean[] accepts = new boolean[count];
        BitSet[] trackers = new BitSet[count];
        for (int id = 0; id < count; id++) {
            if (lookarounds.get(id).ahead) {
                trackers[id] = state.trackers[id];
                continue;
            }
            BitSet closed = closeTracker(state.trackers[id], previous, symbol, accepts);
            accepts[id] = closed.get(lookarounds.get(id).end);
            trackers[id] = stepTracker(closed, symbol);
        }
        Set<Config> closed = close(Arrays.asList(state.configs), previous, symbol, accepts);
        Config[] configs = step(closed, previous, symbol);
        if (configs.length == 0) {
            // The trackers do not matter if there are no paths.
            return new GlobalState(symbol, new BitSet[0], configs);
        }
        return new GlobalState(symbol, trackers, configs);
    }

    /**
     * Steps a state of the automaton for each class of code points.
     *
     * <p>The closure only depends on the class through the assertions and the lookbehinds, so it is computed once for
     * the classes that agree on them, and they are stepped together (see {@link #stepAll}).
     */
    private GlobalState[] stepGlobalAll(GlobalState state) {
        int previous = state.previous;
        int count = lookarounds.size();
        boolean[][] accepts = new boolean[classes.length][];
        BitSet[][] trackers = new BitSet[classes.length][];
        Map<BitSet, BitSet> groups = new HashMap<>();
        for (int c = 0; c < classes.length; c++) {
            accepts[c] = new boolean[count];
            trackers[c] = new BitSet[count];
            for (int id = 0; id < count; id++) {
                if (lookarounds.get(id).ahead) {
                    trackers[c][id] = state.trackers[id];
                    continue;
                }
                BitSet closed = closeTracker(state.trackers[id], previous, c, accepts[c]);
                accepts[c][id] = closed.get(lookarounds.get(id).end);
                trackers[c][id] = stepTracker(closed, c);
            }
            BitSet key = new BitSet();
            key.set(0, isWord(c));
            key.set(1, unicodeWordClass != null && isUnicodeWord(c));
            key.set(2, isSingle(c, '\n'));
            for (int id = 0; id < count; id++) {
                key.set(3 + id, accepts[c][id]);
            }
            BitSet group = groups.get(key);
            if (group == null) {
                group = new BitSet(classes.length);
                groups.put(key, group);
            }
            group.set(c);
        }
        GlobalState[] result = new GlobalState[classes.length];
        for (BitSet group : groups.values()) {
            int first = group.nextSetBit(0);
            Set<Config> closed = close(Arrays.asList(state.configs), previous, first, accepts[first]);
            Config[][] configs = stepAll(closed, previous, group);
            for (int c = group.nextSetBit(0); c >= 0; c = group.nextSetBit(c + 1)) {
                // The trackers do not matter if there are no paths.
                result[c] = configs[c].length == 0
                        ? new GlobalState(c, new BitSet[0], configs[c])
                        : new GlobalState(c, trackers[c], configs[c]);
            }
        }
        return result;
    }

    private boolean accepts(GlobalState afterEnd) {
        for (Config config : afterEnd.configs) {
            if (config.state == mainFinal && config.obligations.length == 0) {
                return true;
            }
        }
        return false;
    }

    private PatternDfa buildDfa() {
        int count = lookarounds.size();
        BitSet[] trackers = new BitSet[count];
        for (int id = 0; id < count; id++) {
            BitSet initial = new BitSet();
            Lookaround lookaround = lookarounds.get(id);
            if (!lookaround.ahead) {
                initial.set(lookaround.start);
            }
            trackers[id] = initial;
        }
        GlobalState initial = new GlobalState(none,
                trackers,
                new Config[] {new Config(mainStart, NO_OBLIGATIONS)});
        GlobalState first = stepGlobal(initial, start);

        Map<GlobalState, Integer> ids = new HashMap<>();
        List<GlobalState> states = new ArrayList<>();
        List<int[]> rows = new ArrayList<>();
        ids.put(first, 0);
        states.add(first);
        for (int s = 0; s < states.size(); s++) {
            GlobalState current = states.get(s);
            int[] row = new int[classes.length];
            GlobalState[] targets = stepGlobalAll(current);
            for (int c = 0; c < classes.length; c++) {
                GlobalState target = targets[c];
                Integer id = ids.get(target);
                if (id == null) {
                    if (states.size() >= maxStates) {
                        throw tooLarge();
                    }
                    id = states.size();
                    ids.put(target, id);
                    states.add(target);
                    builtStates = states.size();
                }
                row[c] = id;
            }
            rows.add(row);
        }
        boolean[] accepting = new boolean[states.size()];
        for (int s = 0; s < accepting.length; s++) {
            accepting[s] = accepts(stepGlobal(states.get(s), end));
        }
        return PatternDfa.create(classes, rows.toArray(new int[0][]), accepting);
    }
}
