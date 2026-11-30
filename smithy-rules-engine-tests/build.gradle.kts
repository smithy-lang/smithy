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

// Packages the shared conformance files at their classpath paths.
val conformanceResources by tasks.registering(Sync::class) {
    from(rootProject.file("conformance/rules-engine")) { into("META-INF/smithy") }
    into(layout.buildDirectory.dir("conformance"))
}

sourceSets.main {
    resources.srcDir(conformanceResources)
    extensions.getByName<SourceDirectorySet>("smithy").srcDir(rootProject.file("conformance/rules-engine"))
}
