/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Syntactic features that a pattern can use and that are interesting for portability and analysis.
 *
 * <p>Only features that are not apparent from the AST alone, or that are convenient to query without walking
 * it, need to be here. They are collected by the parser.
 */
@SmithyUnstableApi
public enum PatternFeature {
    LOOKAHEAD,
    NEGATIVE_LOOKAHEAD,
    LOOKBEHIND,
    NEGATIVE_LOOKBEHIND,
    BACKREFERENCE,
    ATOMIC_GROUP,
    POSSESSIVE_QUANTIFIER,
    /** A quantifier applied to nothing, like a leading {@code {2}}. */
    QUANTIFIED_EMPTY,
    INLINE_FLAGS,
    QUOTING,
    CLASS_INTERSECTION,
    NESTED_CLASS,
    PROPERTY_CLASS,
    LINE_BREAK,
    INPUT_END_BEFORE_TERMINATOR_ANCHOR,
    LAST_MATCH_ANCHOR,
    OCTAL_ESCAPE,
    ESCAPE_ESCAPE
}
