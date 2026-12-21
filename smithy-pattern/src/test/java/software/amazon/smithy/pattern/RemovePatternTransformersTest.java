/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.instanceOf;
import static org.hamcrest.Matchers.not;

import java.nio.file.Paths;
import org.junit.jupiter.api.Test;
import software.amazon.smithy.build.ProjectionTransformer;
import software.amazon.smithy.build.TransformContext;
import software.amazon.smithy.model.Model;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.model.traits.PatternTrait;

public class RemovePatternTransformersTest {

    private static String pattern(Model model, String id) {
        return model.expectShape(ShapeId.from(id)).expectTrait(PatternTrait.class).getValue();
    }

    private Model load(String name) throws Exception {
        return Model.assembler()
                .addImport(Paths.get(getClass().getResource(name).toURI()))
                .assemble()
                .unwrap();
    }

    @Test
    public void removesLookaroundsFromPatterns() throws Exception {
        TransformContext context = TransformContext.builder().model(load("remove-pattern-lookarounds.smithy")).build();
        Model result = new RemovePatternLookarounds().transform(context);

        assertThat(pattern(result, "smithy.example#Name"), equalTo("^[0-9A-Za-z][\\-0-9A-Za-z]{1,31}$"));
        assertThat(pattern(result, "smithy.example#NoLookarounds"), equalTo("^[a-z]+$"));
    }

    @Test
    public void removesAmbiguityFromPatterns() throws Exception {
        Model model = load("remove-pattern-ambiguity.smithy");
        TransformContext context = TransformContext.builder().model(model).build();
        Model result = new RemovePatternAmbiguity().transform(context);

        assertThat(pattern(result, "smithy.example#Arn"), not(equalTo(pattern(model, "smithy.example#Arn"))));
        assertThat(pattern(result, "smithy.example#NotAmbiguous"), equalTo("^[a-z]+$"));
    }

    @Test
    public void areRegisteredByName() {
        assertThat(ProjectionTransformer.createServiceFactory().apply("removePatternLookarounds").get(),
                instanceOf(RemovePatternLookarounds.class));
        assertThat(ProjectionTransformer.createServiceFactory().apply("removePatternAmbiguity").get(),
                instanceOf(RemovePatternAmbiguity.class));
    }
}
