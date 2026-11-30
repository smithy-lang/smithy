/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
plugins {
    id("smithy.module-conventions")
}

description = "This module detects differences between two Smithy models, identifying " +
    "changes that are safe and changes that are backward incompatible."

extra["displayName"] = "Smithy :: Diff"
extra["moduleName"] = "software.amazon.smithy.diff"

dependencies {
    api(project(":smithy-utils"))
    api(project(":smithy-model"))
}

// Shared conformance files, keyed by their directory in conformance/, and the classpath paths
// they are packaged at.
val conformanceDirs = mapOf(
    "diff" to "software/amazon/smithy/diff/diffs",
)

// Packages the shared conformance files at their classpath paths.
val conformanceTestResources by tasks.registering(Sync::class) {
    conformanceDirs.forEach { (dir, path) -> from(rootProject.file("conformance/$dir")) { into(path) } }
    into(layout.buildDirectory.dir("conformance"))
}

sourceSets.test {
    resources.srcDir(conformanceTestResources)
}

// Fails the build if conformance files are added at their old locations instead of conformance/.
val checkConformanceLocation by tasks.registering {
    val oldDirs = conformanceDirs.values.map { fileTree("src/test/resources/$it") }
    doLast {
        val found = oldDirs.flatMap { it.files }
        if (found.isNotEmpty()) {
            throw GradleException("Move these files to conformance/:\n" + found.joinToString("\n"))
        }
    }
}

tasks.check {
    dependsOn(checkConformanceLocation)
}
