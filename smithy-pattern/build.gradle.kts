/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
plugins {
    id("smithy.module-conventions")
}

description = "This module provides a parser and analysis of the regular expressions of the pattern trait, " +
    "validators for them, and transforms that rewrite them."

extra["displayName"] = "Smithy :: Pattern"
extra["moduleName"] = "software.amazon.smithy.pattern"

dependencies {
    api(project(":smithy-model"))
    api(project(":smithy-build"))
}
