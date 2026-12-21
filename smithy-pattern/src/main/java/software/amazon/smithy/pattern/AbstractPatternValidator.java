/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.Shape;
import software.amazon.smithy.model.traits.PatternTrait;
import software.amazon.smithy.model.validation.AbstractValidator;
import software.amazon.smithy.model.validation.Severity;
import software.amazon.smithy.model.validation.ValidationEvent;

/**
 * Base class of the validators that report constructs in the patterns of {@code @pattern} traits.
 *
 * <p>Each kind of construct is reported once per pattern, at its first use, with an event ID made of the name of
 * the validator and the ID of the construct. The IDs make it possible to suppress a single kind of construct.
 */
abstract class AbstractPatternValidator extends AbstractValidator {

    private static final Logger LOGGER = Logger.getLogger(AbstractPatternValidator.class.getName());

    @Override
    public final List<ValidationEvent> validate(Model model) {
        List<ValidationEvent> events = new ArrayList<>();
        // Many shapes often share a pattern, so its result is cached instead of parsing and analyzing it again for
        // each shape, which made the cost grow with the number of shapes.
        Map<List<Object>, List<PatternDifference>> cache = new HashMap<>();
        for (Shape shape : model.getShapesWithTrait(PatternTrait.class)) {
            PatternTrait trait = shape.expectTrait(PatternTrait.class);
            Object key = cacheKey(model, shape);
            List<Object> entry = key == null ? null : Arrays.asList(trait.getValue(), key);
            List<PatternDifference> differences;
            if (entry != null && cache.containsKey(entry)) {
                differences = cache.get(entry);
            } else {
                differences = findSortedDifferences(model, shape, trait);
                if (entry != null) {
                    cache.put(entry, differences);
                }
            }
            // Report the first use of each kind of construct.
            Set<String> reported = new HashSet<>();
            for (PatternDifference difference : differences) {
                if (reported.add(difference.getId())) {
                    events.add(event(shape, trait, difference));
                }
            }
        }
        return events;
    }

    /**
     * @return the differences of the pattern of a shape, sorted by offset, or none if it cannot be checked.
     */
    private List<PatternDifference> findSortedDifferences(Model model, Shape shape, PatternTrait trait) {
        ParsedPattern parsed;
        try {
            parsed = PatternParser.parse(trait.getValue());
        } catch (PatternParseException e) {
            // The trait was created, so the running version of Java accepts the pattern, but the parser only
            // accepts the syntax of Java 8, or the pattern is nested too deeply.
            parsed = null;
        }
        List<PatternDifference> differences;
        try {
            differences = new ArrayList<>(parsed == null
                    ? findUnparsedDifferences(trait.getValue())
                    : findDifferences(model, shape, parsed));
        } catch (RuntimeException | StackOverflowError e) {
            // An analysis must not break loading the model. The validators report what they cannot analyze, so
            // this is a bug of the analysis, or a tree too deep for a part of it that recurses.
            LOGGER.log(Level.WARNING, "Could not check the pattern of " + shape.getId(), e);
            return Collections.emptyList();
        }
        Collections.sort(differences, new Comparator<PatternDifference>() {
            @Override
            public int compare(PatternDifference a, PatternDifference b) {
                return Integer.compare(a.getOffset(), b.getOffset());
            }
        });
        return differences;
    }

    /**
     * Finds the constructs to report in a pattern that the running version of Java accepts and the parser does not,
     * like {@code \\X} of Java 9.
     *
     * @param pattern Pattern to check.
     * @return the constructs, none by default.
     */
    List<PatternDifference> findUnparsedDifferences(String pattern) {
        return Collections.emptyList();
    }

    /**
     * Gets what the result of {@link #findDifferences} depends on, besides the pattern, so shapes with the same
     * pattern and key are only analyzed once per run of the validator.
     *
     * @param model Model that has the shape.
     * @param shape Shape with the pattern trait.
     * @return the key, or null if the result depends on the shape in other ways and must not be cached.
     */
    Object cacheKey(Model model, Shape shape) {
        return null;
    }

    private ValidationEvent event(Shape shape, PatternTrait trait, PatternDifference difference) {
        if (difference.getSeverity() == Severity.NOTE) {
            return note(shape, trait, difference.getMessage(), difference.getId());
        }
        return warning(shape, trait, difference.getMessage(), difference.getId());
    }

    /**
     * Finds the constructs to report, in any order.
     *
     * @param model Model that has the shape.
     * @param shape Shape with the pattern trait.
     * @param pattern Pattern to check.
     * @return the constructs.
     */
    abstract List<PatternDifference> findDifferences(Model model, Shape shape, ParsedPattern pattern);
}
