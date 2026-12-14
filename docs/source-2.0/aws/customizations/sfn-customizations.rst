.. _aws-sfn-customizations:

======================
AWS SFN Customizations
======================

.. _aws-sfn-customizations-services:

Services
========

+--------+-----------------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                                    |
+========+=====================================================================================================+
| SFN    | `com.amazonaws.sfn#AWSStepFunctions <https://github.com/aws/api-models-aws/tree/main/models/sfn>`__ |
+--------+-----------------------------------------------------------------------------------------------------+

.. _aws-sfn-customizations-long-polling-operations:

Long-polling operations
=======================

Customization ID: ``aws.sfn.longPolling``

AWS SDKs **SHOULD** treat the ``GetActivityTask`` operation as a long-polling
operation, whether or not it has the ``aws.api#longPoll`` trait, unless it
requires significant wasted effort to do so. The generic rule treats an
operation as long-polling only if it has the ``aws.api#longPoll`` trait.
