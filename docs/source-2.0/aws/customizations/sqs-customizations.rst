.. _aws-sqs-customizations:

======================
AWS SQS Customizations
======================

.. _aws-sqs-customizations-services:

Services
========

+--------+----------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                             |
+========+==============================================================================================+
| SQS    | `com.amazonaws.sqs#AmazonSQS <https://github.com/aws/api-models-aws/tree/main/models/sqs>`__ |
+--------+----------------------------------------------------------------------------------------------+

.. _aws-sqs-customizations-long-polling-operations:

Long-polling operations
=======================

Customization ID: ``aws.sqs.longPolling``

AWS SDKs **SHOULD** treat the ``ReceiveMessage`` operation as a long-polling
operation, whether or not it has the ``aws.api#longPoll`` trait, unless it
requires significant wasted effort to do so. The generic rule treats an
operation as long-polling only if it has the ``aws.api#longPoll`` trait.
