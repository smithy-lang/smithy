.. _aws-identity-resolvers-environment-credentials:

=======================
Environment credentials
=======================

This specification defines a credential provider that retrieves AWS credentials
from system environment variables.

The following table names the environment variables which are used to construct
a set of AWS credentials:

+---------------------------+-----------+--------------------------------------+
| Name                      | Required? | Description                          |
+===========================+===========+======================================+
| ``AWS_ACCESS_KEY_ID``     | yes       | The credentials access key ID.       |
+---------------------------+-----------+--------------------------------------+
| ``AWS_SECRET_ACCESS_KEY`` | yes       | The credentials secret key.          |
+---------------------------+-----------+--------------------------------------+
| ``AWS_SESSION_TOKEN``     | no        | The credentials session token.       |
|                           |           | Provided by credentials returned     |
|                           |           | through STS operations (e.g.         |
|                           |           | ``AssumeRole``).                     |
+---------------------------+-----------+--------------------------------------+
| ``AWS_ACCOUNT_ID``        | no        | The AWS account's ID. Used for       |
|                           |           | account ID-based endpoint routing.   |
+---------------------------+-----------+--------------------------------------+

The account ID is used for the :doc:`account ID-based endpoint routing
specification </aws/rules-engine/built-ins>`.

When attempting to resolve credentials, implementations **MUST** validate that
all required fields are set in the environment. If they are not, implementations
**MUST** fail to resolve within the scope of this provider.

If all required fields are present, implementations **MUST** return credentials
with the values from the environment. Implementations **MUST** return any
additional optional values described above in their representation of those
credentials.

.. _aws-identity-resolvers-environment-credentials-aws-credential-expiration:

``AWS_CREDENTIAL_EXPIRATION``
=============================

Clients **MUST NOT** implement support for the ``AWS_CREDENTIAL_EXPIRATION``
variable.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `env-credentials-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/env-credentials-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/env-credentials-tests.schema.json>`__:
  Which environment variables resolve to credentials. 6 tests.
