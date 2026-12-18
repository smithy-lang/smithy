.. _aws-client-customizations-recursion-detection:

===================
Recursion detection
===================

Runaway workloads, caused by AWS resources being configured in a way that leads
to an infinite loop, lead to large surprise bills and erode customer trust. For
example, a customer that configures a Lambda to execute upon writing to an S3
bucket could trigger an infinite loop by writing back to that S3 bucket from the
Lambda. This specification defines additional context for AWS SDKs to attach to
requests originating from Lambda so that services can detect these loops and
halt them.

Within a Lambda environment, the lineage is available as user data embedded in
the X-Ray trace ID, which comes from the ``_X_AMZN_TRACE_ID`` environment
variable. When constructing requests, AWS SDKs **MUST** determine if the
``X-Amzn-Trace-Id`` header is already set. If it is NOT, then AWS SDKs **MUST**
look for the ``AWS_LAMBDA_FUNCTION_NAME`` and ``_X_AMZN_TRACE_ID`` environment
variables. If there is a value for ``AWS_LAMBDA_FUNCTION_NAME``, and if
``_X_AMZN_TRACE_ID`` is set, then the AWS SDKs **MUST** add a
``X-Amzn-Trace-Id`` header with the value of ``_X_AMZN_TRACE_ID``.

The following sources of ``X-Amzn-Trace-Id`` header values **MUST** take
priority over the ``_X_AMZN_TRACE_ID`` environment variable value:

- Any field modeled to be sent as an ``X-Amzn-Trace-Id`` header *iff* a customer
  has provided a value for this field
- Any custom ``X-Amzn-Trace-Id`` header value set on the request by a customer
- Any service customization that adds ``X-Amzn-Trace-Id`` to a request

The trace ID value from ``_X_AMZN_TRACE_ID`` will only ever have non-control
ASCII characters in it. However, since it is an environment variable and can be
a user input, AWS SDKs **MUST NOT** directly insert the value into an HTTP
request without either validating that it is a valid header value OR percent
encoding it. See
`RFC-2616-4.2 <https://datatracker.ietf.org/doc/html/rfc2616#section-4.2>`__ for
specification on valid HTTP header values. See `RFC
3986-2.1 <https://datatracker.ietf.org/doc/html/rfc3986#section-2.1>`__ for
details on how to do percent encoding. If choosing to percent encode the value,
then characters in hex ranges 0x00-0x1F **MUST** be percent encoded while
alphanumeric characters and characters ``'-'``, ``'='``, ``';'``, ``':'``,
``'+'``, ``'&'``, ``'['``, ``']'``, ``'{'``, ``'}'``, ``'"'``, ``'\''``, ``','``
**MUST NOT** be percent encoded. This character set is derived from what is
expected to be in a trace ID value, as services are not expecting percent
encoding on the trace ID. The intent here is purely to avoid putting characters
into the header value that would break the HTTP request.

.. region-begin: aws-client-customizations-recursion-detection-multi-concurrency-lambda-environments

.. _aws-client-customizations-recursion-detection-multi-concurrency-lambda-environments:

Multi-concurrency Lambda environments
=====================================

AWS SDKs can check the environment variable ``AWS_LAMBDA_MAX_CONCURRENCY`` to
determine whether multi-concurrency is enabled. AWS SDKs with a per-invocation
context mechanism **MUST** first attempt to retrieve the trace ID from that
context. If no value is available, they **MUST** fall back to the
``_X_AMZN_TRACE_ID`` environment variable.

AWS SDKs **MUST NOT** throw exceptions if trace ID context retrieval fails. The
following behavior **MUST** be consistent across all AWS SDK implementations:

1. **Fallback order**: AWS SDKs MUST first attempt to read the trace ID from the
   per-invocation context. If the value is ``null`` or unavailable, AWS SDKs
   MUST silently fall back to reading ``_X_AMZN_TRACE_ID`` from the environment
   variable.
2. **Both sources null**: If both the per-invocation context and the environment
   variable are ``null`` or empty, the AWS SDK MUST omit the ``X-Amzn-Trace-Id``
   header from the downstream request. The AWS SDK **MUST NOT** raise an error
   or warning.
3. **Context retrieval exceptions**: If reading from the per-invocation context
   throws an unexpected exception, the AWS SDK MUST catch the exception,
   silently fall back to the environment variable, and not propagate the error
   to the customer.

.. region-end: aws-client-customizations-recursion-detection-multi-concurrency-lambda-environments

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `recursion-detection-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/recursion-detection-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/recursion-detection-tests.schema.json>`__:
  When an AWS SDK adds the X-Amzn-Trace-Id header to a request, and with which value. 6 tests.
