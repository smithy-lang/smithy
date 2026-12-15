/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.aws.apigateway.openapi;

import org.junit.jupiter.api.Test;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.node.Node;
import software.amazon.smithy.model.node.ObjectNode;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.openapi.OpenApiConfig;
import software.amazon.smithy.openapi.fromsmithy.OpenApiConverter;
import software.amazon.smithy.utils.IoUtils;

public class DiscriminatedUnionsTest {
    // API Gateway doesn't support the OpenAPI discriminator or
    // non-alphanumeric model names, so the defaults leave out the
    // discriminator and strip the names of the member schemas.
    @Test
    public void omitsDiscriminatorWithDefaults() {
        Model model = Model.assembler()
                .discoverModels(getClass().getClassLoader())
                .addImport(getClass().getResource("discriminated-union.smithy"))
                .assemble()
                .unwrap();

        OpenApiConfig config = new OpenApiConfig();
        config.setService(ShapeId.from("example.smithy#MyService"));
        ObjectNode result = OpenApiConverter.create()
                .config(config)
                .convertToNode(model);

        Node.assertEquals(result, Node.parse(IoUtils.readUtf8Resource(getClass(), "discriminated-union.openapi.json")));
    }
}
