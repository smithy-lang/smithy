/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Unicode properties, like {@code \p{L}}, that a rewritten pattern can use instead of listing their code points.
 *
 * <p>A class like {@code [\p{L}\p{N}_]} has hundreds of ranges, and a rewritten pattern that lists them is too long
 * to be useful. Only the general categories that the original pattern uses are given, so the new pattern does not
 * need more of the engine than the original, and they are written in a form that Java, RE2 and the {@code regex}
 * crate of Rust read the same: a class of properties and code points like {@code [\p{L}_]}, or a property without some
 * code points like {@code [^a\P{L}]}, which has no set operations. A set that is written with a property has the code
 * points of the property in the engine that reads it, which can have a different version of Unicode than the one the
 * pattern was checked with, as the original pattern does. For C, the engines also differ on whether unassigned code
 * points are in it.
 */
final class PropertyNames {

    static final PropertyNames NONE = new PropertyNames(Collections.<String, PatternCharSet>emptyMap());

    /** The general categories that all the engines know, which leaves out Cn for RE2 and Cs for Rust. */
    private static final Pattern GENERAL_CATEGORY = Pattern.compile(
            "(?:Is)?(L[ultmo]?|M[nce]?|N[dlo]?|P[cdseifo]?|S[mcko]?|Z[slp]?|C[cfo]?)");

    /** The most ranges taken out of a property, as in {@code [^a-c\P{L}]}. */
    private static final int MAX_EXCLUDED_RANGES = 16;

    private static final Set<PatternFlag> NO_FLAGS = EnumSet.noneOf(PatternFlag.class);

    /** The prefix of the keys of the complements of properties. */
    private static final String NEGATED = "^";

    private final Map<String, PatternCharSet> properties;

    private PropertyNames(Map<String, PatternCharSet> properties) {
        this.properties = properties;
    }

    /**
     * @param root Root of the original pattern.
     * @return the general categories that the pattern uses.
     */
    static PropertyNames of(PatternNode root) {
        Map<String, PatternCharSet> found = new LinkedHashMap<>();
        List<PatternNode> pending = new ArrayList<>();
        pending.add(root);
        while (!pending.isEmpty()) {
            PatternNode node = pending.remove(pending.size() - 1);
            if (node instanceof PatternNode.Property) {
                Matcher matcher = GENERAL_CATEGORY.matcher(((PatternNode.Property) node).getName());
                if (matcher.matches() && !found.containsKey(matcher.group(1))) {
                    // A property and its complement, which is written \P{L}.
                    String name = matcher.group(1);
                    PatternCharSet property = PatternCharSets.charSet(PatternNode.Property.of(name, false, NO_FLAGS));
                    found.put(name, property);
                    found.put(NEGATED + name, property.complement());
                }
            }
            pending.addAll(node.getChildren());
        }
        if (found.isEmpty()) {
            return NONE;
        }
        // Bigger properties first, so a property inside of another one is not used next to it.
        List<Map.Entry<String, PatternCharSet>> entries = new ArrayList<>(found.entrySet());
        Collections.sort(entries, new Comparator<Map.Entry<String, PatternCharSet>>() {
            @Override
            public int compare(Map.Entry<String, PatternCharSet> a, Map.Entry<String, PatternCharSet> b) {
                return Long.compare(size(b.getValue()), size(a.getValue()));
            }
        });
        Map<String, PatternCharSet> sorted = new LinkedHashMap<>();
        for (Map.Entry<String, PatternCharSet> entry : entries) {
            sorted.put(entry.getKey(), entry.getValue());
        }
        return new PropertyNames(sorted);
    }

    private static long size(PatternCharSet set) {
        long size = 0;
        for (int i = 0; i < set.getRangeCount(); i++) {
            size += set.getRangeHigh(i) - set.getRangeLow(i) + 1;
        }
        return size;
    }

    /**
     * Writes a set of code points, with properties if that is shorter than with ranges.
     */
    PatternNode write(PatternCharSet set) {
        PatternNode plain = PatternRegexBuilder.charClass(set);
        if (properties.isEmpty() || set.isEmpty() || set.isFull() || set.getRangeCount() < 8) {
            return plain;
        }
        PatternNode ranges = shorter(plain, negated(set));
        // The properties that are in the set go in one class, and the ones that are in the set but for a few code
        // points are each an alternative of their own, like [^a\P{L}]. The alternatives must not match the same code
        // points, or the pattern is ambiguous. The bigger properties come first.
        List<String> whole = new ArrayList<>();
        PatternCharSet wholeSets = PatternCharSet.EMPTY;
        PatternCharSet partial = PatternCharSet.EMPTY;
        List<PatternNode> alternatives = new ArrayList<>();
        for (Map.Entry<String, PatternCharSet> entry : properties.entrySet()) {
            PatternCharSet property = entry.getValue();
            PatternCharSet inside = property.intersection(set);
            if (inside.isEmpty() || !inside.intersection(partial).isEmpty()) {
                continue;
            }
            PatternCharSet excluded = property.subtract(set);
            if (excluded.isEmpty()) {
                if (!property.subtract(wholeSets).isEmpty()) {
                    whole.add(entry.getKey());
                    wholeSets = wholeSets.union(property);
                }
            } else if (excluded.getRangeCount() <= MAX_EXCLUDED_RANGES
                    && !PatternRegexBuilder.hasSurrogateEndpoint(excluded)
                    && inside.intersection(wholeSets).isEmpty()) {
                List<PatternNode> items = new ArrayList<>(items(excluded));
                items.add(property(entry.getKey(), true));
                alternatives.add(PatternNode.CharClass.of(true,
                        Collections.singletonList(PatternNode.ClassOperand.of(items, NO_FLAGS)),
                        NO_FLAGS));
                partial = partial.union(inside);
            }
        }
        if (whole.isEmpty() && alternatives.isEmpty()) {
            return ranges;
        }
        PatternCharSet rest = set.subtract(wholeSets).subtract(partial);
        if (PatternRegexBuilder.hasSurrogateEndpoint(rest)) {
            return ranges;
        }
        if (!whole.isEmpty() || !rest.isEmpty()) {
            List<PatternNode> items = new ArrayList<>();
            for (String key : whole) {
                items.add(property(key, false));
            }
            items.addAll(items(rest));
            alternatives.add(PatternNode.CharClass.of(false,
                    Collections.singletonList(PatternNode.ClassOperand.of(items, NO_FLAGS)),
                    NO_FLAGS));
        }
        PatternNode named = alternatives.size() == 1
                ? alternatives.get(0)
                : PatternNode.Alternation.of(alternatives, NO_FLAGS);
        return shorter(named, ranges);
    }

    /**
     * Writes a set as a negated class of properties and code points, like {@code [^\p{C}$]}, if its complement is
     * made of whole properties and a few more code points that are not surrogates.
     */
    private PatternNode negated(PatternCharSet set) {
        PatternCharSet complement = set.complement();
        List<PatternNode> items = new ArrayList<>();
        PatternCharSet covered = PatternCharSet.EMPTY;
        for (Map.Entry<String, PatternCharSet> entry : properties.entrySet()) {
            if (entry.getValue().subtract(complement).isEmpty() && !entry.getValue().subtract(covered).isEmpty()) {
                items.add(property(entry.getKey(), false));
                covered = covered.union(entry.getValue());
            }
        }
        if (items.isEmpty()) {
            return null;
        }
        PatternCharSet others = complement.subtract(covered);
        if (PatternRegexBuilder.hasSurrogateEndpoint(others)) {
            // Rust does not accept surrogate code points, so the class is written without the negation.
            return null;
        }
        items.addAll(items(others));
        return PatternNode.CharClass.of(true,
                Collections.singletonList(PatternNode.ClassOperand.of(items, NO_FLAGS)),
                NO_FLAGS);
    }

    private static PatternNode shorter(PatternNode a, PatternNode b) {
        if (a == null) {
            return b;
        } else if (b == null) {
            return a;
        }
        return PatternWriter.write(a).length() < PatternWriter.write(b).length() ? a : b;
    }

    /**
     * @param key Name of a property, or of its complement.
     * @param negated True for the complement of the key.
     */
    private static PatternNode property(String key, boolean negated) {
        boolean complement = key.startsWith(NEGATED);
        String name = complement ? key.substring(NEGATED.length()) : key;
        return PatternNode.Property.of(name, complement != negated, NO_FLAGS);
    }

    private static List<PatternNode> items(PatternCharSet set) {
        List<PatternNode> items = new ArrayList<>();
        for (int i = 0; i < set.getRangeCount(); i++) {
            int low = set.getRangeLow(i);
            int high = set.getRangeHigh(i);
            if (low == high) {
                items.add(PatternNode.Literal.of(low, NO_FLAGS));
            } else {
                items.add(PatternNode.ClassRange.of(low, high, NO_FLAGS));
            }
        }
        return items;
    }
}
