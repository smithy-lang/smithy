.. _aws-dynamodbstreams-customizations:

===================================
AWS DynamoDB Streams Customizations
===================================

.. _aws-dynamodbstreams-customizations-services:

Services
========

+------------------+--------------------------------------------------------------------------------------------------------------------------------------+
| SDK ID           | Service shape ID                                                                                                                     |
+==================+======================================================================================================================================+
| DynamoDB Streams | `com.amazonaws.dynamodbstreams#DynamoDBStreams_20120810 <https://github.com/aws/api-models-aws/tree/main/models/dynamodb-streams>`__ |
+------------------+--------------------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-dynamodbstreams-customizations-retry-behavior

.. _aws-dynamodbstreams-customizations-retry-defaults:

Retry defaults
==============

Customization ID: ``aws.dynamodbstreams.retryDefaults``

- When the last failure observed was a non-throttling error, ``x`` in the
  exponential backoff calculation **MUST** be ``0.025`` (25 ms). The generic
  rule uses ``0.05`` (50 ms).
- If ``max_attempts`` is not provided, its default in the ``standard`` and
  ``adaptive`` retry modes is 4. The generic default is 3.

.. region-end: aws-dynamodbstreams-customizations-retry-behavior

.. region-begin: aws-dynamodbstreams-customizations-service-customizations-backfill

.. _aws-dynamodbstreams-customizations-response-crc32:

Response CRC32
==============

Customization ID: ``aws.dynamodbstreams.crc32``

DynamoDB Streams also sends an ``x-amz-crc32`` header with its responses,
computed in the same way as DynamoDB's. A client **MAY** validate it with the
rules of ``aws.dynamodb.crc32``, including the ``Accept-Encoding: identity``
rule.

Test cases: ``dynamodbstreams-crc32`` suite.

.. region-end: aws-dynamodbstreams-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `dynamodbstreams-crc32-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/dynamodbstreams-crc32-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/dynamodbstreams-crc32-tests.schema.json>`__:
  How a client that validates the x-amz-crc32 header of DynamoDB Streams responses does it. 9 tests.

