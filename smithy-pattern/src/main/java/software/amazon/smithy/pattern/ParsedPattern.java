/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * The result of parsing a pattern.
 */
@SmithyUnstableApi
public final class ParsedPattern {

    private final String source;
    private final PatternNode root;
    private final PatternFeatures features;

    ParsedPattern(String source, PatternNode root, PatternFeatures features) {
        this.source = source;
        this.root = root;
        this.features = features;
    }

    /**
     * @return the pattern text that was parsed.
     */
    public String getSource() {
        return source;
    }

    /**
     * @return the root of the AST.
     */
    public PatternNode getRoot() {
        return root;
    }

    /**
     * @return the syntactic features used by the pattern.
     */
    public PatternFeatures getFeatures() {
        return features;
    }
}
