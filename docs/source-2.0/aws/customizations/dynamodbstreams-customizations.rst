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

.. _aws-dynamodbstreams-customizations-retry-defaults:

Retry defaults
==============

Customization ID: ``aws.dynamodbstreams.retryDefaults``

- When the last failure observed was a non-throttling error, ``x`` in the
  exponential backoff calculation **MUST** be ``0.025`` (25 ms). The generic
  rule uses ``0.05`` (50 ms).
- If ``max_attempts`` is not provided, its default in the ``standard`` and
  ``adaptive`` retry modes is 4. The generic default is 3.
