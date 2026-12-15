/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.openapi.fromsmithy.mappers;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;
import software.amazon.smithy.jsonschema.Schema;
import software.amazon.smithy.model.node.Node;
import software.amazon.smithy.model.node.ObjectNode;
import software.amazon.smithy.model.shapes.MemberShape;
import software.amazon.smithy.model.shapes.UnionShape;
import software.amazon.smithy.model.traits.DiscriminatedTrait;
import software.amazon.smithy.model.traits.Trait;
import software.amazon.smithy.openapi.OpenApiException;
import software.amazon.smithy.openapi.fromsmithy.Context;
import software.amazon.smithy.openapi.fromsmithy.OpenApiMapper;
import software.amazon.smithy.openapi.model.ComponentsObject;
import software.amazon.smithy.openapi.model.OpenApi;
import software.amazon.smithy.utils.SmithyInternalApi;
import software.amazon.smithy.utils.StringUtils;

/**
 * Adds an OpenAPI discriminator to unions marked with the
 * {@link DiscriminatedTrait discriminated trait}.
 *
 * <p>The JSON schema converter creates a {@code oneOf} schema for these
 * unions that inlines a schema for each member. OpenAPI discriminator
 * mappings can only refer to named schemas, so each of those member schemas
 * is moved to a schema component named after the union and the member (for
 * example, {@code ShapeCircle} for the {@code circle} member of
 * {@code Shape}). A {@code discriminator} that maps each member name to its
 * component is then added to the union schema.
 *
 * <p>The member schemas are added as synthesized schemas before the
 * conversion, so that their names don't conflict with other schemas, and
 * the union schemas are updated to refer to them after the conversion.
 *
 * <p>When the {@code disableFeatures} setting contains {@code discriminator},
 * the member schemas are still moved to schema components, but no
 * {@code discriminator} is added. Each member schema still requires its
 * discriminator value, so the {@code oneOf} alone describes the union.
 */
@SmithyInternalApi
public final class DiscriminatedUnions implements OpenApiMapper {
    private static final Pattern NON_ALPHA_NUMERIC = Pattern.compile("[^A-Za-z0-9]");
    private static final String DISCRIMINATOR = "discriminator";

    // The discriminator of each union, keyed by the name of the union schema.
    // A new mapper is created for each conversion, so this is only shared by
    // the before and after methods of a single conversion.
    private final Map<String, ObjectNode> discriminators = new LinkedHashMap<>();

    @Override
    public void before(Context<? extends Trait> context, OpenApi.Builder builder) {
        discriminators.clear();
        String schemaPointerPrefix = context.getConfig().getDefinitionPointer() + "/";

        List<UnionShape> unions = new ArrayList<>(context.getModel().getUnionShapesWithTrait(DiscriminatedTrait.class));
        unions.sort(Comparator.comparing(UnionShape::getId));

        for (UnionShape union : unions) {
            String pointer = context.getPointer(union);
            Schema unionSchema = getSchema(context, pointer);
            if (unionSchema == null || !pointer.startsWith(schemaPointerPrefix)) {
                // The union isn't part of the converted service.
                continue;
            }

            List<MemberShape> members = new ArrayList<>(union.getAllMembers().values());
            List<Schema> variants = unionSchema.getOneOf();
            if (variants.size() != members.size()) {
                throw new OpenApiException(String.format(
                        "Unable to add an OpenAPI discriminator to the `%s` union: expected its JSON schema to have "
                                + "a `oneOf` entry for each of its %d members, but found %d. Check whether a custom "
                                + "`JsonSchemaMapper` or the `disableFeatures` setting changed the `oneOf` of this schema.",
                        union.getId(),
                        members.size(),
                        variants.size()));
            }

            String unionName = pointer.substring(schemaPointerPrefix.length());
            ObjectNode.Builder mapping = Node.objectNodeBuilder();
            for (int i = 0; i < members.size(); i++) {
                MemberShape member = members.get(i);
                String name = unionName + StringUtils.capitalize(member.getMemberName());
                if (context.getConfig().getAlphanumericOnlyRefs()) {
                    // The union name is already alphanumeric (it comes from the ref strategy),
                    // but member names can contain underscores.
                    name = NON_ALPHA_NUMERIC.matcher(name).replaceAll("");
                }

                mapping.withMember(member.getMemberName(), context.putSynthesizedSchema(name, variants.get(i)));
            }

            discriminators.put(unionName,
                    Node.objectNodeBuilder()
                            .withMember("propertyName", union.expectTrait(DiscriminatedTrait.class).getValue())
                            .withMember("mapping", mapping.build())
                            .build());
        }
    }

    @Override
    public OpenApi after(Context<? extends Trait> context, OpenApi openapi) {
        if (discriminators.isEmpty()) {
            return openapi;
        }

        // The discriminator is added after the JSON schema conversion, so the
        // DisableMapper that applies the disableFeatures setting never sees it.
        boolean addDiscriminator = !context.getConfig().getDisableFeatures().contains(DISCRIMINATOR);
        Map<String, Schema> schemas = openapi.getComponents().getSchemas();
        ComponentsObject.Builder components = openapi.getComponents().toBuilder();
        discriminators.forEach((unionName, discriminator) -> {
            Schema unionSchema = schemas.get(unionName);
            if (unionSchema != null) {
                List<Schema> refs = new ArrayList<>();
                for (Node pointer : discriminator.expectObjectMember("mapping").getMembers().values()) {
                    refs.add(Schema.builder().ref(pointer.expectStringNode().getValue()).build());
                }
                Schema.Builder updated = unionSchema.toBuilder().oneOf(refs);
                if (addDiscriminator) {
                    updated.putExtension(DISCRIMINATOR, discriminator);
                }
                components.putSchema(unionName, updated.build());
            }
        });
        return openapi.toBuilder().components(components.build()).build();
    }

    // Returns null if there's no schema for the pointer, which is the case
    // for shapes that aren't part of the converted service.
    private static Schema getSchema(Context<? extends Trait> context, String pointer) {
        try {
            return context.getSchema(pointer);
        } catch (OpenApiException e) {
            return null;
        }
    }
}
