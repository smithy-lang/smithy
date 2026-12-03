/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.docgen;

import static org.hamcrest.MatcherAssert.assertThat;
import static org.hamcrest.Matchers.contains;

import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import software.amazon.smithy.model.node.Node;
import software.amazon.smithy.model.node.ObjectNode;

public class DocSettingsTest {
    @Test
    public void resolvesRelativeSnippetConfigsAgainstDeclaringFile(@TempDir Path tempDir) {
        Path absolute = tempDir.resolve("elsewhere/absolute.json").toAbsolutePath();
        ObjectNode settings = parseSettings(tempDir.resolve("project/smithy-build.json"),
                "snippets.json",
                "nested/more.json",
                absolute.toString());

        assertThat(DocSettings.fromNode(settings).snippetConfigs(),
                contains(
                        tempDir.resolve("project/snippets.json"),
                        tempDir.resolve("project/nested/more.json"),
                        absolute));
    }

    @Test
    public void leavesSnippetConfigsWithoutSourceLocationUnchanged() {
        ObjectNode settings = Node.objectNodeBuilder()
                .withMember("service", "smithy.example#Service")
                .withMember("snippetConfigs", Node.fromStrings("snippets.json"))
                .build();

        assertThat(DocSettings.fromNode(settings).snippetConfigs(), contains(Path.of("snippets.json")));
    }

    private static ObjectNode parseSettings(Path configFile, String... snippetConfigs) {
        ObjectNode settings = Node.objectNodeBuilder()
                .withMember("service", "smithy.example#Service")
                .withMember("snippetConfigs", Node.fromStrings(snippetConfigs))
                .build();
        return Node.parse(Node.printJson(settings), configFile.toString()).expectObjectNode();
    }
}
