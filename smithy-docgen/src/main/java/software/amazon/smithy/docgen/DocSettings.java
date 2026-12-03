/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.docgen;

import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;
import software.amazon.smithy.model.SourceLocation;
import software.amazon.smithy.model.node.Node;
import software.amazon.smithy.model.node.ObjectNode;
import software.amazon.smithy.model.shapes.ShapeId;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Settings for documentation generation. These can be set in the
 * {@code smithy-build.json} configuration for this plugin.
 *
 * @param service The shape id of the service to generate documentation for.
 * @param format The format to generate documentation in. The default is markdown.
 * @param references A mapping of external resources to their documentation URIs, used
 *     when generating links for the
 *     <a href="https://smithy.io/2.0/spec/resource-traits.html#references-trait">references trait</a>
 *     for resources that are not contained within the model.
 * @param snippetConfigs A list of files containing snippets to include when generating docs. When loaded
 *     from {@code smithy-build.json}, relative paths are resolved against the directory containing that file.
 */
@SmithyUnstableApi
public record DocSettings(ShapeId service, String format, Map<ShapeId, String> references, List<Path> snippetConfigs) {

    /**
     * Settings for documentation generation. These can be set in the
     * {@code smithy-build.json} configuration for this plugin.
     *
     * @param service The shape id of the service to generate documentation for.
     * @param format The format to generate documentation in. The default is markdown.
     */
    public DocSettings {
        Objects.requireNonNull(service);
        Objects.requireNonNull(format);
    }

    public DocSettings(ShapeId service, String format, Map<ShapeId, String> references) {
        this(service, format, references, List.of());
    }

    /**
     * Load the settings from an {@code ObjectNode}.
     *
     * @param pluginSettings the {@code ObjectNode} to load settings from.
     * @return loaded settings based on the given node.
     */
    public static DocSettings fromNode(ObjectNode pluginSettings) {
        var references = pluginSettings.getObjectMember("references")
                .orElse(ObjectNode.objectNode())
                .getMembers()
                .entrySet()
                .stream()
                .collect(Collectors.toMap(
                        e -> ShapeId.from(e.getKey().getValue()),
                        e -> e.getValue().expectStringNode().getValue()));
        var snippetConfigs = pluginSettings.getArrayMember("snippetConfigs")
                .orElse(Node.arrayNode())
                .getElementsAs(DocSettings::resolveSnippetConfigPath);
        return new DocSettings(
                pluginSettings.expectStringMember("service").expectShapeId(),
                pluginSettings.getStringMemberOrDefault("format", "sphinx-markdown"),
                references,
                snippetConfigs);
    }

    // Resolve relative paths against the directory of the config file that declared them, which is
    // how smithy-build resolves "sources" and "imports". This makes builds independent of the CWD.
    private static Path resolveSnippetConfigPath(Node node) {
        Path path = Path.of(node.expectStringNode().getValue());
        SourceLocation location = node.getSourceLocation();
        if (path.isAbsolute() || location.equals(SourceLocation.NONE)) {
            return path;
        }
        Path configDirectory = Path.of(location.getFilename()).getParent();
        return configDirectory == null ? path : configDirectory.resolve(path);
    }
}
