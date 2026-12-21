/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.build.ProjectionTransformer;
import software.amazon.smithy.build.TransformContext;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.transform.ModelTransformer;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * {@code removePatternAmbiguity} rewrites the {@code @pattern} traits that can take a polynomial or exponential time
 * to match into equivalent patterns that cannot.
 *
 * @see PatternTransforms#removeAmbiguity(ModelTransformer, Model)
 */
@SmithyUnstableApi
public final class RemovePatternAmbiguity implements ProjectionTransformer {
    @Override
    public String getName() {
        return "removePatternAmbiguity";
    }

    @Override
    public Model transform(TransformContext context) {
        return PatternTransforms.removeAmbiguity(context.getTransformer(), context.getModel());
    }
}
