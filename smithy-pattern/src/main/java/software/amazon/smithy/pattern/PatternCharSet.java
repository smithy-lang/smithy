/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.Arrays;
import java.util.Comparator;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * An immutable set of code points, stored as sorted, disjoint, non-adjacent inclusive ranges.
 *
 * <p>The set can hold any code point from 0 to {@link Character#MAX_CODE_POINT}, including the surrogates, since a
 * pattern can match a lone surrogate.
 */
@SmithyUnstableApi
public final class PatternCharSet {

    /** The smallest code point. */
    public static final int MIN = 0;

    /** The largest code point. */
    public static final int MAX = Character.MAX_CODE_POINT;

    /** The set without code points. */
    public static final PatternCharSet EMPTY = new PatternCharSet(new int[0]);

    /** The set with all the code points. */
    public static final PatternCharSet FULL = new PatternCharSet(new int[] {MIN, MAX});

    // Pairs of low and high: ranges[2 * i] and ranges[2 * i + 1].
    private final int[] ranges;

    private PatternCharSet(int[] ranges) {
        this.ranges = ranges;
    }

    /**
     * @param codePoint Code point in the set.
     * @return the set with only that code point.
     */
    public static PatternCharSet of(int codePoint) {
        return of(codePoint, codePoint);
    }

    /**
     * @param low First code point.
     * @param high Last code point, not less than the first.
     * @return the set with the code points from low to high, including both.
     */
    public static PatternCharSet of(int low, int high) {
        if (low < MIN || high > MAX || low > high) {
            throw new IllegalArgumentException("Invalid range of code points: " + low + ", " + high);
        }
        return new PatternCharSet(new int[] {low, high});
    }

    /**
     * @return a builder for sets made of many ranges.
     */
    public static Builder builder() {
        return new Builder();
    }

    /**
     * @param codePoint Code point to look for.
     * @return true if the set has the code point.
     */
    public boolean contains(int codePoint) {
        int low = 0;
        int high = ranges.length / 2 - 1;
        while (low <= high) {
            int mid = (low + high) >>> 1;
            if (codePoint < ranges[2 * mid]) {
                high = mid - 1;
            } else if (codePoint > ranges[2 * mid + 1]) {
                low = mid + 1;
            } else {
                return true;
            }
        }
        return false;
    }

    public boolean isEmpty() {
        return ranges.length == 0;
    }

    public boolean isFull() {
        return ranges.length == 2 && ranges[0] == MIN && ranges[1] == MAX;
    }

    /**
     * @return the number of ranges of consecutive code points.
     */
    public int getRangeCount() {
        return ranges.length / 2;
    }

    /**
     * @param index Index of the range, from 0 to {@link #getRangeCount()} exclusive. Ranges are in order.
     * @return the first code point of the range.
     */
    public int getRangeLow(int index) {
        return ranges[2 * index];
    }

    /**
     * @param index Index of the range, from 0 to {@link #getRangeCount()} exclusive. Ranges are in order.
     * @return the last code point of the range.
     */
    public int getRangeHigh(int index) {
        return ranges[2 * index + 1];
    }

    /**
     * @return the smallest code point in the set.
     * @throws IllegalStateException if the set is empty.
     */
    public int getFirst() {
        if (ranges.length == 0) {
            throw new IllegalStateException("The set is empty");
        }
        return ranges[0];
    }

    public PatternCharSet union(PatternCharSet other) {
        if (other.isEmpty()) {
            return this;
        } else if (isEmpty()) {
            return other;
        }
        Builder builder = new Builder();
        builder.add(this);
        builder.add(other);
        return builder.build();
    }

    public PatternCharSet intersection(PatternCharSet other) {
        int[] result = new int[ranges.length + other.ranges.length];
        int count = 0;
        int i = 0;
        int j = 0;
        while (i < ranges.length && j < other.ranges.length) {
            int low = Math.max(ranges[i], other.ranges[j]);
            int high = Math.min(ranges[i + 1], other.ranges[j + 1]);
            if (low <= high) {
                result[count++] = low;
                result[count++] = high;
            }
            if (ranges[i + 1] < other.ranges[j + 1]) {
                i += 2;
            } else {
                j += 2;
            }
        }
        return count == 0 ? EMPTY : new PatternCharSet(Arrays.copyOf(result, count));
    }

    /**
     * @return the code points that are not in the set.
     */
    public PatternCharSet complement() {
        if (isEmpty()) {
            return FULL;
        }
        int[] result = new int[ranges.length + 2];
        int count = 0;
        int next = MIN;
        for (int i = 0; i < ranges.length; i += 2) {
            if (ranges[i] > next) {
                result[count++] = next;
                result[count++] = ranges[i] - 1;
            }
            next = ranges[i + 1] + 1;
        }
        if (ranges[ranges.length - 1] < MAX) {
            result[count++] = next;
            result[count++] = MAX;
        }
        return count == 0 ? EMPTY : new PatternCharSet(Arrays.copyOf(result, count));
    }

    /**
     * @param other Set to remove.
     * @return the code points in this set that are not in the other.
     */
    public PatternCharSet subtract(PatternCharSet other) {
        return intersection(other.complement());
    }

    @Override
    public boolean equals(Object o) {
        return o instanceof PatternCharSet && Arrays.equals(ranges, ((PatternCharSet) o).ranges);
    }

    @Override
    public int hashCode() {
        return Arrays.hashCode(ranges);
    }

    @Override
    public String toString() {
        StringBuilder result = new StringBuilder("[");
        for (int i = 0; i < ranges.length; i += 2) {
            if (i > 0) {
                result.append(", ");
            }
            result.append(Integer.toHexString(ranges[i]));
            if (ranges[i + 1] != ranges[i]) {
                result.append('-').append(Integer.toHexString(ranges[i + 1]));
            }
        }
        return result.append(']').toString();
    }

    /**
     * Builds a set from ranges in any order, which can overlap.
     */
    public static final class Builder {
        private int[] ranges = new int[8];
        private int count;

        private Builder() {}

        public Builder add(int codePoint) {
            return add(codePoint, codePoint);
        }

        public Builder add(int low, int high) {
            if (low < MIN || high > MAX || low > high) {
                throw new IllegalArgumentException("Invalid range of code points: " + low + ", " + high);
            }
            if (count + 2 > ranges.length) {
                ranges = Arrays.copyOf(ranges, ranges.length * 2);
            }
            ranges[count++] = low;
            ranges[count++] = high;
            return this;
        }

        public Builder add(PatternCharSet set) {
            for (int i = 0; i < set.getRangeCount(); i++) {
                add(set.getRangeLow(i), set.getRangeHigh(i));
            }
            return this;
        }

        public PatternCharSet build() {
            if (count == 0) {
                return EMPTY;
            }
            Integer[] order = new Integer[count / 2];
            for (int i = 0; i < order.length; i++) {
                order[i] = i;
            }
            final int[] source = ranges;
            Arrays.sort(order, new Comparator<Integer>() {
                @Override
                public int compare(Integer a, Integer b) {
                    return Integer.compare(source[2 * a], source[2 * b]);
                }
            });
            int[] result = new int[count];
            int size = 0;
            for (int index : order) {
                int low = source[2 * index];
                int high = source[2 * index + 1];
                // Merge ranges that overlap or touch.
                if (size > 0 && low <= result[size - 1] + 1) {
                    result[size - 1] = Math.max(result[size - 1], high);
                } else {
                    result[size++] = low;
                    result[size++] = high;
                }
            }
            return new PatternCharSet(Arrays.copyOf(result, size));
        }
    }
}
