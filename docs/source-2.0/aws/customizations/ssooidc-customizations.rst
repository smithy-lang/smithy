.. _aws-ssooidc-customizations:

===========================
AWS SSO OIDC Customizations
===========================

.. _aws-ssooidc-customizations-services:

Services
========

+----------+---------------------------------------------------------------------------------------------------------------+
| SDK ID   | Service shape ID                                                                                              |
+==========+===============================================================================================================+
| SSO OIDC | `com.amazonaws.ssooidc#AWSSSOOIDCService <https://github.com/aws/api-models-aws/tree/main/models/sso-oidc>`__ |
+----------+---------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-ssooidc-customizations-service-customizations-backfill

.. _aws-ssooidc-customizations-oauth-error-messages:

OAuth error messages
====================

Customization ID: ``aws.ssooidc.oauth2ErrorMessage``

SSO OIDC errors follow OAuth 2.0 (RFC 6749 § 5.2). Their structures have
``error`` and ``error_description`` members and no ``message`` member:

.. code:: json

   {"error": "authorization_pending", "error_description": "Authorization is still pending"}

A client **SHOULD** use ``error_description``, when it is present, as the
message of an SSO OIDC error. When it is absent, the client **MAY** use
``error``. Without this customization, these errors have no message.

Test cases: ``ssooidc-oauth2-error-message`` suite.

.. region-end: aws-ssooidc-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `ssooidc-oauth2-error-message-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/ssooidc-oauth2-error-message-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/ssooidc-oauth2-error-message-tests.schema.json>`__:
  The message of SSO OIDC errors, whose OAuth 2.0 bodies carry error and error_description members and no message member. 7 tests.
