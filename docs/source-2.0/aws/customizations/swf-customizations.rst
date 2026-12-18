.. _aws-swf-customizations:

======================
AWS SWF Customizations
======================

.. _aws-swf-customizations-services:

Services
========

+--------+----------------------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                                         |
+========+==========================================================================================================+
| SWF    | `com.amazonaws.swf#SimpleWorkflowService <https://github.com/aws/api-models-aws/tree/main/models/swf>`__ |
+--------+----------------------------------------------------------------------------------------------------------+

.. region-begin: aws-swf-customizations-retry-behavior

.. _aws-swf-customizations-long-polling-operations:

Long-polling operations
=======================

Customization ID: ``aws.swf.longPolling``

AWS SDKs **SHOULD** treat the ``PollForActivityTask`` and
``PollForDecisionTask`` operations as long-polling operations, whether or not
they have the ``smithy.api#longPoll`` trait, unless it requires significant
wasted effort to do so. The generic rule treats an operation as long-polling
only if it has the ``smithy.api#longPoll`` trait.

.. region-end: aws-swf-customizations-retry-behavior
