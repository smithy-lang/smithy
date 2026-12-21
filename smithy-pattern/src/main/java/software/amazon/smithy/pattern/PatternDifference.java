/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.model.validation.Severity;

/**
 * A construct in a pattern that a validator reports.
 */
final class PatternDifference {
    private final String id;
    private final Severity severity;
    private final int offset;
    private final String description;
    private final String explanation;

    /**
     * @param id Last part of the ID of the validation event.
     * @param severity Severity of the validation event, which is {@link Severity#WARNING} or {@link Severity#NOTE}.
     * @param offset Offset of the construct in the pattern.
     * @param description Short description of the construct, like "a possessive quantifier".
     * @param explanation Why the construct is reported.
     */
    PatternDifference(String id, Severity severity, int offset, String description, String explanation) {
        this.id = id;
        this.severity = severity;
        this.offset = offset;
        this.description = description;
        this.explanation = explanation;
    }

    String getId() {
        return id;
    }

    Severity getSeverity() {
        return severity;
    }

    int getOffset() {
        return offset;
    }

    String getMessage() {
        return "This pattern uses " + description + " at index " + offset + ". " + explanation;
    }
}
