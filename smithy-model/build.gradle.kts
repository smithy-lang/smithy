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

// Packages the shared conformance files at their classpath paths.
val conformanceTestResources by tasks.registering(Sync::class) {
    val root = "software/amazon/smithy/model"
    from(rootProject.file("conformance/loader/valid")) { into("$root/loader/valid") }
    from(rootProject.file("conformance/loader/errors")) { into("$root/errorfiles/loader") }
    from(rootProject.file("conformance/validators")) { into("$root/errorfiles/validators") }
    from(rootProject.file("conformance/selectors")) { into("$root/selector/cases") }
    into(layout.buildDirectory.dir("conformance"))
}

sourceSets.test {
    resources.srcDir(conformanceTestResources)
}
