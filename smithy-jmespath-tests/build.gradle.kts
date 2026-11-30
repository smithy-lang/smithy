/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
plugins {
    id("smithy.module-conventions")
}

description = "Compliance tests for JMESPath"

extra["displayName"] = "Smithy :: JMESPath Tests"
extra["moduleName"] = "software.amazon.smithy.jmespathtests"

tasks.compileJava {
    options.release.set(17)
}

dependencies {
    api(libs.junit.jupiter.api)
    api(libs.junit.jupiter.params)
    api(project(":smithy-jmespath"))
    implementation(project(":smithy-utils"))
}

// Shared conformance files, keyed by their directory in conformance/, and the classpath paths
// they are packaged at.
val conformanceDirs = mapOf(
    "jmespath" to "software/amazon/smithy/jmespath/tests/compliance",
)

// Packages the shared conformance files at their classpath paths.
val conformanceResources by tasks.registering(Sync::class) {
    conformanceDirs.forEach { (dir, path) -> from(rootProject.file("conformance/$dir")) { into(path) } }
    into(layout.buildDirectory.dir("conformance"))
}

sourceSets.main {
    resources.srcDir(conformanceResources)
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
