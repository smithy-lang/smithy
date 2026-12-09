/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.jmespath.evaluation;

import java.util.List;
import software.amazon.smithy.jmespath.RuntimeType;

/**
 * {@code requires(instance, &predicate)} expresses a necessary precondition on an
 * operation instance: whenever the instance is a success (its {@code error} member
 * is null), {@code predicate} must be truthy. On a failure instance the requirement
 * is vacuously satisfied.
 *
 * <p>The predicate is an expression reference evaluated lazily, only when the instance
 * is a success, so a failure instance never evaluates it.
 */
class RequiresFunction implements Function {
    @Override
    public String name() {
        return "requires";
    }

    @Override
    public <T> T apply(JmespathRuntime<T> runtime, List<FunctionArgument<T>> arguments) {
        checkArgumentCount(2, arguments);
        T instance = arguments.get(0).expectObject();
        FunctionArgument<T> predicate = arguments.get(1);
        predicate.expectExpression();
        T error = runtime.value(instance, runtime.createString("error"));
        // On a failure instance the requirement is vacuously satisfied, so the predicate
        // is not evaluated. On a success instance it is evaluated lazily.
        if (!runtime.is(error, RuntimeType.NULL)) {
            return runtime.createBoolean(true);
        }
        return runtime.createBoolean(runtime.isTruthy(predicate.evaluateExpression(instance)));
    }
}
