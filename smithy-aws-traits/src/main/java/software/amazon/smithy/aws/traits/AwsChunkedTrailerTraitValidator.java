/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.aws.traits;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.MemberShape;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.validation.AbstractValidator;
import software.amazon.smithy.model.validation.ValidationEvent;
import software.amazon.smithy.model.validation.ValidationUtils;

/**
 * Validates that the trailer field names of the {@code aws.api#awsChunkedTrailer}
 * members of a structure are case-insensitively unique.
 *
 * <p>The field name of a member is the {@code name} of its trait, or the
 * member name when it is not set.
 */
public final class AwsChunkedTrailerTraitValidator extends AbstractValidator {
    @Override
    public List<ValidationEvent> validate(Model model) {
        // Structure ID -> lowercased field name -> member names.
        Map<ShapeId, Map<String, List<String>>> fieldNames = new TreeMap<>();
        for (MemberShape member : model.getMemberShapesWithTrait(AwsChunkedTrailerTrait.class)) {
            String fieldName = member.expectTrait(AwsChunkedTrailerTrait.class)
                    .getName()
                    .orElse(member.getMemberName())
                    .toLowerCase(Locale.US);
            fieldNames.computeIfAbsent(member.getContainer(), id -> new TreeMap<>())
                    .computeIfAbsent(fieldName, name -> new ArrayList<>())
                    .add(member.getMemberName());
        }

        List<ValidationEvent> events = new ArrayList<>();
        fieldNames.forEach((structure, members) -> members.forEach((fieldName, memberNames) -> {
            if (memberNames.size() > 1) {
                events.add(error(model.expectShape(structure),
                        String.format(
                                "`aws.api#awsChunkedTrailer` field name conflicts found for the `%s` trailer field "
                                        + "in the following structure members: %s",
                                fieldName,
                                ValidationUtils.tickedList(memberNames))));
            }
        }));
        return events;
    }
}
