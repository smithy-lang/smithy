/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.Collections;
import java.util.EnumMap;
import java.util.Map;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * The {@link PatternFeature}s used by a pattern, with the offset where each one first appears.
 */
@SmithyUnstableApi
public final class PatternFeatures {

    private final Map<PatternFeature, Integer> firstOffsets;

    PatternFeatures(Map<PatternFeature, Integer> firstOffsets) {
        Map<PatternFeature, Integer> copy = new EnumMap<>(PatternFeature.class);
        copy.putAll(firstOffsets);
        this.firstOffsets = Collections.unmodifiableMap(copy);
    }

    /**
     * @param feature Feature to check.
     * @return true if the pattern uses the feature.
     */
    public boolean has(PatternFeature feature) {
        return firstOffsets.containsKey(feature);
    }

    /**
     * Gets the char offset in the pattern of the first use of a feature.
     *
     * @param feature Feature to look up.
     * @return the offset, or -1 if the pattern does not use the feature.
     */
    public int getFirstOffset(PatternFeature feature) {
        Integer offset = firstOffsets.get(feature);
        return offset == null ? -1 : offset;
    }

    @Override
    public String toString() {
        return firstOffsets.toString();
    }
}
