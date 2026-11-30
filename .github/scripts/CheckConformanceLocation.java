/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.concurrent.Callable;
import software.amazon.smithy.model.validation.testrunner.SmithyTestCase;
import software.amazon.smithy.model.validation.testrunner.SmithyTestSuite;

// Runs each .errors case passed as an argument with only smithy-model on the classpath. A case that
// still passes doesn't depend on its module, so it's a conformance case and belongs in conformance/.
public class CheckConformanceLocation {
    public static void main(String[] args) throws Exception {
        SmithyTestSuite suite = SmithyTestSuite.runner();
        for (String errors : args) {
            String stem = errors.substring(0, errors.length() - ".errors".length());
            for (String ext : new String[] {".smithy", ".json"}) {
                if (Files.exists(Path.of(stem + ext))) {
                    suite.addTestCase(SmithyTestCase.fromModelFile(stem + ext));
                }
            }
        }
        int found = 0;
        for (Callable<SmithyTestCase.Result> test : (Iterable<Callable<SmithyTestCase.Result>>) suite.testCaseCallables()::iterator) {
            SmithyTestCase.Result result = test.call();
            if (!result.isInvalid()) {
                System.out.println("::error file=" + result.getModelLocation() + "::Move this case to conformance/");
                found++;
            }
        }
        System.exit(found == 0 ? 0 : 1);
    }
}
