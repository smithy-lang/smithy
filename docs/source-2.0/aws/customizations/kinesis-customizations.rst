.. _aws-kinesis-customizations:

==========================
AWS Kinesis Customizations
==========================

.. _aws-kinesis-customizations-services:

Services
========

+---------+-------------------------------------------------------------------------------------------------------------+
| SDK ID  | Service shape ID                                                                                            |
+=========+=============================================================================================================+
| Kinesis | `com.amazonaws.kinesis#Kinesis_20131202 <https://github.com/aws/api-models-aws/tree/main/models/kinesis>`__ |
+---------+-------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-kinesis-customizations-retry-behavior

.. _aws-kinesis-customizations-long-polling-operations:

Long-polling operations
=======================

Customization ID: ``aws.kinesis.longPolling``

AWS SDKs **SHOULD** treat the ``ReceiveQueueRecords`` and
``ReceiveDeadLetterQueueRecords`` operations as long-polling operations, whether
or not they have the ``smithy.api#longPoll`` trait, unless it requires
significant wasted effort to do so. The generic rule treats an operation as
long-polling only if it has the ``smithy.api#longPoll`` trait.

.. region-end: aws-kinesis-customizations-retry-behavior
