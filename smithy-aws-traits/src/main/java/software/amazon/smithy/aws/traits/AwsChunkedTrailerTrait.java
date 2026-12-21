/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.aws.traits;

import java.util.Optional;
import software.amazon.smithy.model.node.Node;
import software.amazon.smithy.model.node.ObjectNode;
import software.amazon.smithy.model.node.StringNode;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.traits.AbstractTrait;
import software.amazon.smithy.model.traits.AbstractTraitBuilder;
import software.amazon.smithy.model.traits.Trait;
import software.amazon.smithy.utils.ToSmithyBuilder;

/**
 * Binds a {@code trailer} member to a field in the trailer section of an
 * aws-chunked encoded payload. The field is listed in the
 * {@code x-amz-trailer} header.
 */
public final class AwsChunkedTrailerTrait extends AbstractTrait implements ToSmithyBuilder<AwsChunkedTrailerTrait> {
    public static final ShapeId ID = ShapeId.from("aws.api#awsChunkedTrailer");

    private static final String NAME = "name";

    private final String name;

    private AwsChunkedTrailerTrait(Builder builder) {
        super(ID, builder.getSourceLocation());
        this.name = builder.name;
    }

    public static Builder builder() {
        return new Builder();
    }

    /**
     * Gets the name of the field in the trailer section.
     *
     * <p>When not set, the field name is the name of the member.
     *
     * @return Returns the optionally present field name.
     */
    public Optional<String> getName() {
        return Optional.ofNullable(name);
    }

    @Override
    public Builder toBuilder() {
        return builder().sourceLocation(getSourceLocation()).name(name);
    }

    @Override
    protected Node createNode() {
        return Node.objectNodeBuilder()
                .sourceLocation(getSourceLocation())
                .withOptionalMember(NAME, getName().map(Node::from))
                .build();
    }

    public static final class Provider extends AbstractTrait.Provider {
        public Provider() {
            super(ID);
        }

        @Override
        public Trait createTrait(ShapeId target, Node value) {
            ObjectNode objectNode = value.expectObjectNode();
            Builder builder = builder().sourceLocation(value);
            objectNode.getStringMember(NAME).map(StringNode::getValue).ifPresent(builder::name);
            AwsChunkedTrailerTrait result = builder.build();
            result.setNodeCache(value);
            return result;
        }
    }

    /** Builder for {@link AwsChunkedTrailerTrait}. */
    public static final class Builder extends AbstractTraitBuilder<AwsChunkedTrailerTrait, Builder> {
        private String name;

        private Builder() {}

        @Override
        public AwsChunkedTrailerTrait build() {
            return new AwsChunkedTrailerTrait(this);
        }

        /**
         * Sets the name of the field in the trailer section.
         *
         * @param name Field name, or null to use the member name.
         * @return Returns the builder.
         */
        public Builder name(String name) {
            this.name = name;
            return this;
        }
    }
}
