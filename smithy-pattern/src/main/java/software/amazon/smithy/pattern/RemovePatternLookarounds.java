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
 * {@code removePatternLookarounds} rewrites the {@code @pattern} traits that use lookarounds into equivalent patterns
 * without them.
 *
 * @see PatternTransforms#removeLookarounds(ModelTransformer, Model)
 */
@SmithyUnstableApi
public final class RemovePatternLookarounds implements ProjectionTransformer {
    @Override
    public String getName() {
        return "removePatternLookarounds";
    }

    @Override
    public Model transform(TransformContext context) {
        return PatternTransforms.removeLookarounds(context.getTransformer(), context.getModel());
    }
}
