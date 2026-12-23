/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.aws.traits;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.instanceOf;

import java.util.Optional;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.node.Node;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.traits.Trait;
import software.amazon.smithy.model.traits.TraitFactory;

public class AwsChunkedTrailerTraitTest {
    private static final ShapeId TARGET = ShapeId.from("smithy.example#DownloadFileOutput$checksum");

    @Test
    public void loadsTraitWithoutName() {
        Node node = Node.objectNode();
        Trait trait = TraitFactory.createServiceFactory()
                .createTrait(AwsChunkedTrailerTrait.ID, TARGET, node)
                .get();

        assertThat(trait, instanceOf(AwsChunkedTrailerTrait.class));
        AwsChunkedTrailerTrait trailer = (AwsChunkedTrailerTrait) trait;
        assertThat(trailer.getName(), equalTo(Optional.empty()));
        assertThat(trailer.toNode(), equalTo(node));
        assertThat(trailer.toBuilder().build(), equalTo(trailer));
    }

    @Test
    public void loadsTraitWithName() {
        Node node = Node.objectNode().withMember("name", "x-amz-checksum-crc32");
        Trait trait = TraitFactory.createServiceFactory()
                .createTrait(AwsChunkedTrailerTrait.ID, TARGET, node)
                .get();

        AwsChunkedTrailerTrait trailer = (AwsChunkedTrailerTrait) trait;
        assertThat(trailer.getName(), equalTo(Optional.of("x-amz-checksum-crc32")));
        assertThat(trailer.toNode(), equalTo(node));
        assertThat(trailer.toBuilder().build(), equalTo(trailer));
    }

    @Test
    public void buildsTrait() {
        AwsChunkedTrailerTrait trailer = AwsChunkedTrailerTrait.builder().name("x-amz-checksum-crc32").build();

        assertThat(trailer.toNode(), equalTo(Node.objectNode().withMember("name", "x-amz-checksum-crc32")));
        assertThat(AwsChunkedTrailerTrait.builder().build().toNode(), equalTo(Node.objectNode()));
    }

    @Test
    public void loadsFromModel() {
        Model result = Model.assembler()
                .discoverModels(getClass().getClassLoader())
                .addImport(getClass().getResource("errorfiles/aws-chunked-trailer.smithy"))
                .assemble()
                .unwrap();

        AwsChunkedTrailerTrait defaulted = result.expectShape(TARGET).expectTrait(AwsChunkedTrailerTrait.class);
        AwsChunkedTrailerTrait named =
                result.expectShape(ShapeId.from("smithy.example#DownloadFileOutput$checksumCrc32"))
                        .expectTrait(AwsChunkedTrailerTrait.class);

        assertThat(defaulted.getName(), equalTo(Optional.empty()));
        assertThat(named.getName(), equalTo(Optional.of("x-amz-checksum-crc32")));
    }
}
