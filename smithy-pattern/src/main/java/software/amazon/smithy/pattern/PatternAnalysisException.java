/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Thrown when a pattern cannot be analyzed, because it has a construct that cannot be represented as a finite
 * automaton, a construct that is not supported yet, or because the automaton would be too big.
 */
@SmithyUnstableApi
public final class PatternAnalysisException extends RuntimeException {

    private final transient PatternNode node;
    private final boolean tooLarge;

    public PatternAnalysisException(String message, PatternNode node) {
        this(message, node, false);
    }

    PatternAnalysisException(String message, PatternNode node, boolean tooLarge) {
        super(message);
        this.node = node;
        this.tooLarge = tooLarge;
    }

    public PatternAnalysisException(String message) {
        this(message, null);
    }

    /**
     * @return true if the pattern is not analyzed because the automaton would be too big, and not because of a
     *   construct that is not supported.
     */
    public boolean isTooLarge() {
        return tooLarge;
    }

    /**
     * @return the node that cannot be analyzed, or null if the problem is not about a node.
     */
    public PatternNode getNode() {
        return node;
    }
}
