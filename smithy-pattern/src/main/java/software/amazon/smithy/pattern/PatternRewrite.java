/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.Objects;
import java.util.Optional;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * The result of rewriting a pattern with {@link PatternRewriter}: the new pattern, or the reason why there is not one.
 */
@SmithyUnstableApi
public final class PatternRewrite {

    /**
     * Why a pattern was not rewritten.
     */
    public enum Failure {
        /** The pattern cannot be parsed. */
        INVALID_PATTERN,
        /** The pattern has a construct that cannot be rewritten, like a backreference. */
        UNSUPPORTED,
        /** The automaton or the new pattern would be bigger than the limits. */
        TOO_LARGE,
        /** The new pattern still has ambiguity, so it is not used. */
        STILL_AMBIGUOUS,
        /**
         * The new pattern did not match the same strings as the original when it was checked, which is a bug of the
         * rewriter.
         */
        CHECK_FAILED
    }

    private final String pattern;
    private final PatternNode node;
    private final Failure failure;
    private final String message;
    private final Long minLength;
    private final Long maxLength;

    private PatternRewrite(String pattern, PatternNode node, Failure failure, String message) {
        this(pattern, node, failure, message, null, null);
    }

    private PatternRewrite(
            String pattern,
            PatternNode node,
            Failure failure,
            String message,
            Long minLength,
            Long maxLength
    ) {
        this.pattern = pattern;
        this.node = node;
        this.failure = failure;
        this.message = message;
        this.minLength = minLength;
        this.maxLength = maxLength;
    }

    /**
     * @return a successful rewrite of another pattern that is only equivalent with a length limit.
     */
    PatternRewrite withLength(Long min, Long max) {
        return new PatternRewrite(pattern, node, null, null, min, max);
    }

    static PatternRewrite success(PatternNode node) {
        return new PatternRewrite(PatternWriter.write(node), node, null, null);
    }

    static PatternRewrite success(PatternNode node, String pattern) {
        return new PatternRewrite(pattern, node, null, null);
    }

    static PatternRewrite failure(Failure failure, String message) {
        return new PatternRewrite(null, null, Objects.requireNonNull(failure), message);
    }

    /**
     * @return true if there is a new pattern.
     */
    public boolean isSuccess() {
        return pattern != null;
    }

    /**
     * Gets the new pattern. If {@link #hasLengthLimit()}, it is only equivalent to the original for strings within
     * the limits, which whoever uses it has to check too.
     *
     * @return the new pattern, or null if the pattern was not rewritten.
     */
    public String getPattern() {
        return pattern;
    }

    /**
     * @return the nodes of the new pattern, or null if the pattern was not rewritten.
     */
    public PatternNode getNode() {
        return node;
    }

    /**
     * @return why the pattern was not rewritten, or null if it was.
     */
    public Failure getFailure() {
        return failure;
    }

    /**
     * @return a description of why the pattern was not rewritten, or null if it was.
     */
    public String getMessage() {
        return message;
    }

    /**
     * Gets the least length, in code points, that a string must have for the new pattern to be equivalent to the
     * original, when a lookahead that limited the length was moved out of the pattern.
     *
     * @return the least length, or empty if there is no limit.
     */
    public Optional<Long> getMinLength() {
        return Optional.ofNullable(minLength);
    }

    /**
     * Gets the most length, in code points, that a string can have for the new pattern to be equivalent to the
     * original, when a lookahead that limited the length was moved out of the pattern.
     *
     * @return the most length, or empty if there is no limit.
     */
    public Optional<Long> getMaxLength() {
        return Optional.ofNullable(maxLength);
    }

    /**
     * @return true if the new pattern is only equivalent with the length limits.
     */
    public boolean hasLengthLimit() {
        return minLength != null || maxLength != null;
    }

    @Override
    public String toString() {
        return isSuccess() ? "PatternRewrite(" + pattern + ")" : "PatternRewrite(" + failure + ": " + message + ")";
    }
}
