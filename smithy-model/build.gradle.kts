/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
plugins {
    id("smithy.module-conventions")
    id("smithy.smithy-format-conventions")
    id("smithy.profiling-conventions")
    id("smithy.fuzz-test-conventions")
}

description = "This module provides the core implementation of loading, validating, " +
    "traversing, mutating, and serializing a Smithy model."

extra["displayName"] = "Smithy :: Model"
extra["moduleName"] = "software.amazon.smithy.model"

dependencies {
    api(project(":smithy-utils"))
    api(project(":smithy-jmespath"))
    jmh(project(":smithy-utils"))
}

// Shared conformance files, keyed by their directory in conformance/, and the classpath paths
// they are packaged at.
val conformanceDirs = mapOf(
    "loader/valid" to "software/amazon/smithy/model/loader/valid",
    "loader/errors" to "software/amazon/smithy/model/errorfiles/loader",
    "validators" to "software/amazon/smithy/model/errorfiles/validators",
    "selectors" to "software/amazon/smithy/model/selector/cases",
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
// .errors cases are checked in CI by .github/scripts/CheckConformanceLocation.java.
val checkConformanceLocation by tasks.registering {
    val oldDirs = conformanceDirs.filterKeys { it == "loader/valid" || it == "selectors" }
        .values.map { fileTree("src/test/resources/$it") }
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
