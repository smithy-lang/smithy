/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Thrown when a pattern cannot be parsed.
 *
 * <p>This is distinct from {@link java.util.regex.PatternSyntaxException} so callers can tell the difference between
 * the JDK rejecting a pattern and this parser rejecting it.
 */
@SmithyUnstableApi
public final class PatternParseException extends RuntimeException {

    private final String description;

    public PatternParseException(String description, String pattern, int index) {
        super(format(description, pattern, index));
        this.description = description;
    }

    /**
     * @return the description of the error, without the pattern or the position.
     */
    public String getDescription() {
        return description;
    }

    private static String format(String description, String pattern, int index) {
        StringBuilder result = new StringBuilder(description);
        if (index >= 0) {
            result.append(" near index ").append(index);
        }
        return result.append(System.lineSeparator()).append(pattern).toString();
    }
}
