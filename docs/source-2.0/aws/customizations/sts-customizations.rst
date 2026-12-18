.. _aws-sts-customizations:

======================
AWS STS Customizations
======================

.. _aws-sts-customizations-services:

Services
========

+--------+---------------------------------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                                                    |
+========+=====================================================================================================================+
| STS    | `com.amazonaws.sts#AWSSecurityTokenServiceV20110615 <https://github.com/aws/api-models-aws/tree/main/models/sts>`__ |
+--------+---------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-sts-customizations-retry-behavior

.. _aws-sts-customizations-transient-idpcommunicationerror:

Transient IDPCommunicationError
===============================

Customization ID: ``aws.sts.idpCommunicationErrorRetry``

AWS SDKs **MUST** handle the ``IDPCommunicationError`` error code as a transient
network error only for STS service clients. The generic rules do not list
``IDPCommunicationError`` as a transient error.

.. region-end: aws-sts-customizations-retry-behavior
