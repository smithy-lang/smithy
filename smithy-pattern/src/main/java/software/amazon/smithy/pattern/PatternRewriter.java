/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Rewrites patterns into equivalent ones without lookarounds, which engines that do not backtrack can compile, or
 * without the ambiguity that makes engines that backtrack slow.
 *
 * <p>{@link #removeLookarounds(String)} builds the automaton of the strings that satisfy a {@code @pattern} trait with
 * the pattern ({@link PatternDfa#ofPattern(PatternNode, int)}), and writes a pattern for it by state elimination. When the
 * lookarounds are lookaheads at the start or lookbehinds at the end that are decided after a few code points, like
 * {@code ^(?!-)[a-z-]{1,62}[a-z]$}, it also writes one from the derivatives of the pattern, which keeps its counted
 * quantifiers ({@code ^[a-z][a-z-]{0,61}[a-z]$}), and keeps the shorter one. A
 * pattern that is rewritten:
 * <ul>
 * <li>Has no lookarounds, backreferences, or other constructs that need backtracking.</li>
 * <li>Is satisfied by the same strings as the original, as a {@code @pattern} trait. It starts with {@code ^} only if
 * it has to, and ends with {@code $} only if it has to, so {@code (?<=a)b} is {@code ab}. {@code $} is the end of the
 * input, like in ECMA 262 and in non-backtracking engines, so Java implementations must read it as {@code \z} for the
 * patterns to be the same.</li>
 * <li>Uses only explicit classes of code points, so the meaning of {@code .}, {@code \s} or {@code \w} in the target
 * engine does not matter, and has no flags.</li>
 * <li>Is written in the syntax of {@code java.util.regex}, with code points that are not printable ASCII as hex
 * escapes. Those above U+00FF are written as {@code \x{...}}, which RE2, Go and Rust understand and ECMA 262 does
 * not.</li>
 * </ul>
 *
 * <p>A pattern without lookarounds is returned as it is, with whatever constructs and flags it has, and its {@code $}
 * keeps the meaning it has in the engine that uses it. {@link #removeAmbiguity(String)} does the same to remove the
 * polynomial ambiguity of a pattern, with smaller limits.
 *
 * <p>Before returning a new pattern, its automaton is built again and compared to the one of the original. This
 * checks that the new pattern is written correctly for the automaton. It does not check the automaton of the original
 * itself, since both are built in the same way, which is what the tests do against {@code java.util.regex}.
 *
 * <p>Classes like {@code \p{L}} have hundreds of ranges, so a pattern with a lookaround and one of them can be too
 * long to rewrite.
 *
 * <p>The new pattern can be much longer and harder to read than the original. It is meant for generated code, not as
 * a suggestion for the author of a model.
 */
@SmithyUnstableApi
public final class PatternRewriter {

    /** The default most states of the automata. */
    public static final int DEFAULT_MAX_STATES = 10_000;

    /** The default most characters of the new pattern. */
    public static final int DEFAULT_MAX_LENGTH = 4096;

    /** The default most characters of a pattern that was rewritten to remove its ambiguity. */
    public static final int DEFAULT_AMBIGUITY_MAX_LENGTH = 1024;

    /** The default most times that a pattern that was rewritten to remove its ambiguity can grow. */
    public static final int DEFAULT_AMBIGUITY_MAX_GROWTH = 8;

    /** The most characters that a pattern can grow to when it is short, so growth limits are not tiny. */
    private static final int MIN_AMBIGUITY_LIMIT = 128;

    private PatternRewriter() {}

    /**
     * Rewrites a pattern without lookarounds, with the default limits.
     *
     * @param pattern Pattern to rewrite.
     * @return the result.
     */
    public static PatternRewrite removeLookarounds(String pattern) {
        return removeLookarounds(pattern, DEFAULT_MAX_STATES, DEFAULT_MAX_LENGTH);
    }

    /**
     * Rewrites a pattern without lookarounds.
     *
     * @param pattern Pattern to rewrite.
     * @param maxStates Most states of the automata.
     * @param maxLength Most characters of the new pattern.
     * @return the result.
     */
    public static PatternRewrite removeLookarounds(String pattern, int maxStates, int maxLength) {
        return removeLookarounds(pattern, maxStates, maxLength, false);
    }

    /**
     * Rewrites a pattern without lookarounds, moving the lookaheads that limit the length of the string out of it,
     * with the default limits.
     *
     * @param pattern Pattern to rewrite.
     * @return the result.
     * @see #removeLookarounds(String, int, int, boolean)
     */
    public static PatternRewrite removeLookaroundsMovingLength(String pattern) {
        return removeLookarounds(pattern, DEFAULT_MAX_STATES, DEFAULT_MAX_LENGTH, true);
    }

    /**
     * Rewrites a pattern without lookarounds.
     *
     * <p>A lookahead at the start that only limits the length of the string, like {@code (?=.{1,64}$)}, needs a
     * state for each length in a pattern without it. With {@code moveLength}, such lookaheads are taken out of the
     * pattern, and the limits are in {@link PatternRewrite#getMinLength()} and
     * {@link PatternRewrite#getMaxLength()}: the new pattern is only equivalent to the original for strings within
     * them, so whoever uses it has to check the length too, for example with a {@code @length} trait. That is only
     * done if the rest of the pattern cannot match code points that the lookahead does not allow, like the line
     * terminators that {@code .} does not match. The length is in code points, like {@code .} counts them.
     *
     * @param pattern Pattern to rewrite.
     * @param maxStates Most states of the automata.
     * @param maxLength Most characters of the new pattern.
     * @param moveLength True to move the lookaheads that limit the length out of the pattern.
     * @return the result.
     */
    public static PatternRewrite removeLookarounds(String pattern, int maxStates, int maxLength, boolean moveLength) {
        ParsedPattern parsed;
        try {
            parsed = PatternParser.parse(pattern);
        } catch (PatternParseException e) {
            return PatternRewrite.failure(PatternRewrite.Failure.INVALID_PATTERN, e.getMessage());
        }
        PatternFeatures features = parsed.getFeatures();
        if (!features.has(PatternFeature.LOOKAHEAD)
                && !features.has(PatternFeature.NEGATIVE_LOOKAHEAD)
                && !features.has(PatternFeature.LOOKBEHIND)
                && !features.has(PatternFeature.NEGATIVE_LOOKBEHIND)) {
            // Nothing to remove.
            return PatternRewrite.success(parsed.getRoot(), pattern);
        }
        if (moveLength) {
            PatternLengthLookaheads.Extracted extracted = PatternLengthLookaheads.extract(parsed.getRoot(), maxStates);
            if (extracted != null) {
                // The rest is rewritten from its automaton even if it has no lookarounds left, so it has explicit
                // classes and no flags like any other rewrite, and other engines read it like Java.
                PatternRewrite rest = rewrite(PatternWriter.write(extracted.remainder), maxStates, maxLength);
                if (rest.isSuccess()) {
                    if (extracted.min == 0 && extracted.max == null) {
                        // A lookahead like (?=.*$) only limits the code points, which the rest already does.
                        return rest.withLength(null, null);
                    }
                    PatternRewrite moved = rest.withLength(extracted.min, extracted.max);
                    if (lengthMoveIsEquivalent(parsed, moved, maxStates)) {
                        return moved;
                    }
                }
            }
        }
        return rewrite(pattern, parsed, maxStates, maxLength);
    }

    /**
     * Rewrites a pattern that can take a polynomial or exponential time to match into one that cannot, with the
     * default limits.
     *
     * @param pattern Pattern to rewrite.
     * @return the result.
     * @see #removeAmbiguity(String, int, int, int)
     */
    public static PatternRewrite removeAmbiguity(String pattern) {
        return removeAmbiguity(pattern,
                DEFAULT_MAX_STATES,
                DEFAULT_AMBIGUITY_MAX_LENGTH,
                DEFAULT_AMBIGUITY_MAX_GROWTH);
    }

    /**
     * Rewrites a pattern that can take a polynomial or exponential time to match into one that cannot.
     *
     * <p>The new pattern is written from the automaton of the original, in the same way as
     * {@link #removeLookarounds(String)}, so it has only one way to match each string and engines that backtrack do
     * not take more than linear time. It is satisfied by the same strings, and it is checked with
     * {@link PatternAmbiguity} that it is not ambiguous. The new pattern is often much longer and harder to read than
     * the original, and a small change to the original, like using {@code [^/]+} instead of {@code .+} where that is
     * what its author meant, is usually better, so the pattern is only replaced if it stays small.
     *
     * <p>A pattern that is not ambiguous is returned as it is. Polynomial ambiguity, exponential ambiguity and patterns
     * with too many paths are rewritten: their ambiguity is in the paths that a backtracking engine follows, and the
     * automaton of the strings is usually small, like the two states of {@code ^(a+)+$}, which becomes {@code ^a+$}. A
     * pattern with a backreference is reported as {@link PatternRewrite.Failure#UNSUPPORTED}. If the new pattern would
     * be longer than the limit, which is the smaller of {@code maxLength} and {@code maxGrowth} times the length of the
     * pattern (but not less than 128 characters), the result is {@link PatternRewrite.Failure#TOO_LARGE}. If the new
     * pattern still has ambiguity, it is {@link PatternRewrite.Failure#STILL_AMBIGUOUS}.
     *
     * @param pattern Pattern to rewrite.
     * @param maxStates Most states of the automata.
     * @param maxLength Most characters of the new pattern.
     * @param maxGrowth Most times that the new pattern can be longer than the original.
     * @return the result.
     */
    public static PatternRewrite removeAmbiguity(String pattern, int maxStates, int maxLength, int maxGrowth) {
        ParsedPattern parsed;
        try {
            parsed = PatternParser.parse(pattern);
        } catch (PatternParseException e) {
            return PatternRewrite.failure(PatternRewrite.Failure.INVALID_PATTERN, e.getMessage());
        }
        PatternAmbiguity ambiguity;
        try {
            ambiguity = PatternAmbiguity.analyze(parsed.getRoot());
        } catch (PatternAnalysisException e) {
            return analysisFailure(e);
        }
        if (ambiguity.getKind() == PatternAmbiguity.Kind.NONE) {
            return PatternRewrite.success(parsed.getRoot(), pattern);
        }

        long growth = (long) pattern.length() * Math.max(1, maxGrowth);
        int limit = (int) Math.min(maxLength, Math.max(growth, MIN_AMBIGUITY_LIMIT));
        PatternRewrite rewrite = rewrite(pattern, parsed, maxStates, limit, false);
        if (!rewrite.isSuccess()) {
            return rewrite;
        }
        PatternAmbiguity after;
        try {
            after = PatternAmbiguity.analyze(rewrite.getNode());
        } catch (PatternAnalysisException e) {
            return analysisFailure(e);
        }
        if (after.getKind() != PatternAmbiguity.Kind.NONE) {
            return PatternRewrite.failure(PatternRewrite.Failure.STILL_AMBIGUOUS,
                    "The new pattern still has " + after.getKind()
                            .name()
                            .toLowerCase(Locale.ENGLISH)
                            .replace('_', ' ') + " ambiguity: " + rewrite.getPattern());
        }
        return rewrite;
    }

    /**
     * Rewrites a pattern from its automaton, even if it has no lookarounds.
     */
    static PatternRewrite rewrite(String pattern, int maxStates, int maxLength) {
        try {
            return rewrite(pattern, PatternParser.parse(pattern), maxStates, maxLength);
        } catch (PatternParseException e) {
            return PatternRewrite.failure(PatternRewrite.Failure.INVALID_PATTERN, e.getMessage());
        }
    }

    private static PatternRewrite rewrite(String pattern, ParsedPattern parsed, int maxStates, int maxLength) {
        return rewrite(pattern, parsed, maxStates, maxLength, true);
    }

    /**
     * @param derivatives True to also write the pattern from its derivatives. They keep the structure of the
     *   original, so they are not used to remove ambiguity.
     */
    private static PatternRewrite rewrite(
            String pattern,
            ParsedPattern parsed,
            int maxStates,
            int maxLength,
            boolean derivatives
    ) {
        PatternDfa dfa;
        try {
            dfa = PatternDfa.ofPattern(parsed.getRoot(), maxStates).minimize();
        } catch (PatternAnalysisException e) {
            return analysisFailure(e);
        }

        // Two ways to write the pattern, and the shorter one that passes the check is kept: derivatives of the
        // pattern for lookarounds that are decided after a few code points, which keeps counted quantifiers, and
        // state elimination of the automaton for any pattern.
        PropertyNames names = PropertyNames.of(parsed.getRoot());
        List<PatternNode> candidates = new ArrayList<>();
        if (derivatives) {
            PatternDerivatives.Result derived = PatternDerivatives.removeLookarounds(parsed.getRoot());
            if (derived != null) {
                candidates.add(PatternRegexBuilder.anchored(derived.re,
                        derived.anchorStart,
                        derived.anchorEnd,
                        names));
            }
        }
        PatternRewrite failure = tooLong(maxLength);
        try {
            PatternNode eliminated = eliminate(dfa, maxStates, maxLength, names);
            if (eliminated != null) {
                candidates.add(eliminated);
            }
        } catch (PatternAnalysisException e) {
            failure = analysisFailure(e);
        }
        List<String> written = new ArrayList<>();
        for (PatternNode candidate : candidates) {
            written.add(PatternWriter.write(candidate));
        }
        if (candidates.size() == 2 && written.get(1).length() < written.get(0).length()) {
            Collections.reverse(candidates);
            Collections.reverse(written);
        }
        for (int i = 0; i < candidates.size(); i++) {
            if (written.get(i).length() > maxLength) {
                continue;
            }
            PatternRewrite checked = check(pattern, dfa, candidates.get(i), written.get(i), maxStates);
            if (checked.isSuccess()) {
                return checked;
            }
            failure = checked;
        }
        return failure;
    }

    /**
     * Checks that a new pattern matches the same strings as the original.
     */
    private static PatternRewrite check(
            String pattern,
            PatternDfa dfa,
            PatternNode node,
            String written,
            int maxStates
    ) {
        try {
            PatternDfa check = PatternDfa.ofPattern(PatternParser.parse(written).getRoot(), maxStates);
            if (check.isEquivalentTo(dfa, maxStates)) {
                return PatternRewrite.success(node);
            }
        } catch (PatternAnalysisException e) {
            if (e.isTooLarge()) {
                return analysisFailure(e);
            }
        } catch (PatternParseException e) {
            // Falls through to the failure below.
        }
        // This is a bug of the rewriter, and the pattern is not changed.
        return PatternRewrite.failure(PatternRewrite.Failure.CHECK_FAILED,
                "The new pattern does not match the same strings as the original: " + written);
    }

    /**
     * Checks that the new pattern with the length limits matches the same strings as the original, when the
     * automaton of the original is small enough to build. A length limit is often what makes it too big, and then
     * the move is only right by construction.
     *
     * @return false if the check found a difference.
     */
    private static boolean lengthMoveIsEquivalent(ParsedPattern original, PatternRewrite moved, int maxStates) {
        try {
            PatternDfa expected = PatternDfa.ofPattern(original.getRoot(), maxStates);
            String counts = "{" + moved.getMinLength().orElse(0L) + ","
                    + (moved.getMaxLength().isPresent() ? moved.getMaxLength().get() : "") + "}";
            PatternDfa lengths = PatternDfa.ofPattern(PatternParser.parse("^[\\s\\S]" + counts + "$").getRoot(),
                    maxStates);
            PatternDfa actual = PatternDfa.ofPattern(PatternParser.parse(moved.getPattern()).getRoot(), maxStates)
                    .intersect(lengths, maxStates);
            return actual.isEquivalentTo(expected, maxStates);
        } catch (PatternAnalysisException | PatternParseException e) {
            return true;
        }
    }

    /**
     * Writes the shortest strings that make the pattern match, without the anchors that are not needed, by state
     * elimination.
     *
     * @return the pattern, or null if it would be too long.
     */
    private static PatternNode eliminate(PatternDfa dfa, int maxStates, int maxLength, PropertyNames names) {
        boolean anchorEnd = !dfa.acceptsAllExtensions();
        PatternDfa matches = dfa;
        if (!anchorEnd) {
            matches = matches.withoutLongerMatches();
        }
        boolean anchorStart = true;
        try {
            // The reversed automaton can be much bigger, and is only needed to leave out the ^, which is always right.
            PatternDfa reversed = dfa.reverse(maxStates).minimize();
            if (reversed.acceptsAllExtensions()) {
                matches = matches.intersect(reversed.withoutLongerMatches().reverse(maxStates), maxStates);
                anchorStart = false;
            }
        } catch (PatternAnalysisException e) {
            if (!e.isTooLarge()) {
                throw e;
            }
        }
        PatternRegexBuilder.Re re = PatternRegexBuilder.build(matches, maxLength);
        return re == null ? null : PatternRegexBuilder.anchored(re, anchorStart, anchorEnd, names);
    }

    private static PatternRewrite tooLong(int maxLength) {
        return PatternRewrite.failure(PatternRewrite.Failure.TOO_LARGE,
                "The new pattern would be longer than " + maxLength + " characters");
    }

    private static PatternRewrite analysisFailure(PatternAnalysisException e) {
        return PatternRewrite.failure(
                e.isTooLarge() ? PatternRewrite.Failure.TOO_LARGE : PatternRewrite.Failure.UNSUPPORTED,
                e.getMessage());
    }
}
