.. _aws-dynamodb-customizations:

===========================
AWS DynamoDB Customizations
===========================

.. _aws-dynamodb-customizations-services:

Services
========

+----------+----------------------------------------------------------------------------------------------------------------+
| SDK ID   | Service shape ID                                                                                               |
+==========+================================================================================================================+
| DynamoDB | `com.amazonaws.dynamodb#DynamoDB_20120810 <https://github.com/aws/api-models-aws/tree/main/models/dynamodb>`__ |
+----------+----------------------------------------------------------------------------------------------------------------+

.. _aws-dynamodb-customizations-retry-defaults:

Retry defaults
==============

Customization ID: ``aws.dynamodb.retryDefaults``

- When the last failure observed was a non-throttling error, ``x`` in the
  exponential backoff calculation **MUST** be ``0.025`` (25 ms). The generic
  rule uses ``0.05`` (50 ms).
- If ``max_attempts`` is not provided, its default in the ``standard`` and
  ``adaptive`` retry modes is 4. The generic default is 3.

Test case: ``dynamodb-base-delay-and-four-attempts``.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `retry-dynamodb-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/retry-dynamodb-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/retry-standard-tests.schema.json>`__:
  Retry defaults of DynamoDB clients, in the format of the retry-standard suite. 1 test.
