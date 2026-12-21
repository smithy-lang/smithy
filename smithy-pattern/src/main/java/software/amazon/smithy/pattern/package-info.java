/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

/**
 * Building blocks for parsing and analyzing the regular expressions used by the {@code @pattern} trait.
 *
 * <p>The parser accepts every pattern accepted by {@link java.util.regex.Pattern#compile(String)} on Java 8 and
 * produces an immutable AST ({@link software.amazon.smithy.pattern.PatternNode}). This package is
 * for analyzing and rewriting patterns, it does not provide a matching engine.
 */
@SmithyUnstableApi
package software.amazon.smithy.pattern;

import software.amazon.smithy.utils.SmithyUnstableApi;
