/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
plugins {
    alias(libs.plugins.smithy.jar)
    id("smithy.module-conventions")
}

description = "Tests for the smithy rules engine language and traits"

extra["displayName"] = "Smithy :: Rules Engine :: Tests"
extra["moduleName"] = "software.amazon.smithy.rulesenginetests"

dependencies {
    implementation(project(path = ":smithy-cli", configuration = "shadow"))
    api(project(":smithy-rules-engine"))
    api(project(":smithy-model"))
    api(project(":smithy-utils"))
}

tasks.sourcesJar {
    dependsOn("smithyJarStaging")
}

smithy {
    sourceProjection.set("bddSource")
}

// Shared conformance files, keyed by their directory in conformance/, and the classpath paths
// they are packaged at.
val conformanceDirs = mapOf(
    "rules-engine" to "META-INF/smithy",
)

// Packages the shared conformance files at their classpath paths.
val conformanceResources by tasks.registering(Sync::class) {
    conformanceDirs.forEach { (dir, path) -> from(rootProject.file("conformance/$dir")) { into(path) } }
    into(layout.buildDirectory.dir("conformance"))
}

sourceSets.main {
    resources.srcDir(conformanceResources)
    extensions.getByName<SourceDirectorySet>("smithy").srcDir(conformanceDirs.keys.map { rootProject.file("conformance/$it") })
}

// Fails the build if conformance files are added at their old locations instead of conformance/.
val checkConformanceLocation by tasks.registering {
    val oldDirs = conformanceDirs.values.map { fileTree("src/main/resources/$it") }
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
