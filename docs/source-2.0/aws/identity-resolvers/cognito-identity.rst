.. _aws-identity-resolvers-cognito-identity:

================
Cognito identity
================

This specification defines a credentials provider that uses Amazon Cognito to
retrieve credentials.

.. _aws-identity-resolvers-cognito-identity-configuration-overview:

Configuration Overview
======================

Implementations MUST define the following configuration options:

+------------------------+-----------------------------------------------------+
| Name                   | Description                                         |
+========================+=====================================================+
| ``IdentityPoolId``     | Cognito Identity Pool ID used to fetch identity     |
|                        | tokens. Required if ``IdentityId`` is not provided. |
+------------------------+-----------------------------------------------------+
| ``IdentityId``         | Cognito Identity ID used to fetch identity tokens.  |
|                        | Required if ``IdentityPoolId`` is not provided.     |
+------------------------+-----------------------------------------------------+
| ``AccountId``          | A standard AWS account ID.                          |
+------------------------+-----------------------------------------------------+
| ``IdentityPoolRegion`` | AWS Region of the Cognito Identity Pool.            |
+------------------------+-----------------------------------------------------+
| ``CustomRoleArn``      | ARN of a custom role to assume for credentials.     |
+------------------------+-----------------------------------------------------+
| ``Logins``             | Map of identity provider names to authentication    |
|                        | tokens.                                             |
+------------------------+-----------------------------------------------------+
| ``CognitoClient``      | A fully initialized Cognito client.                 |
+------------------------+-----------------------------------------------------+

Either ``IdentityPoolId`` or ``IdentityId`` must be provided, but not both.

.. _aws-identity-resolvers-cognito-identity-identity-configuration-parameters:

Identity Configuration Parameters
=================================

Implementations MUST support configuration parameters to specify the Cognito
Identity Pool ID and Identity ID. Both parameters MUST be nullable/optional
strings. **One and only one of these parameters MUST be provided.**

In the priority order that the configuration values specification defines, the
keys for these parameters are:

+------------------+----------------------------------+-----------------------------+------------------+
| Source           | Identity Pool ID Key             | Identity ID Key             | Requirement      |
|                  |                                  |                             | Level            |
+==================+==================================+=============================+==================+
| Provider         | ``identityPoolId``               | ``identityId``              | MUST             |
| configuration    |                                  |                             |                  |
+------------------+----------------------------------+-----------------------------+------------------+
| JVM system       | ``aws.cognitoIdentityPoolId``    | ``aws.cognitoIdentityId``   | MUST (JVM        |
| properties       |                                  |                             | clients/tools    |
|                  |                                  |                             | only)            |
+------------------+----------------------------------+-----------------------------+------------------+
| Environment      | ``AWS_COGNITO_IDENTITY_POOL_ID`` | ``AWS_COGNITO_IDENTITY_ID`` | MAY              |
| variables        |                                  |                             |                  |
+------------------+----------------------------------+-----------------------------+------------------+
| SDK Store        | ``CognitoIdentityPoolId``        | ``CognitoIdentityId``       | SHOULD (.NET     |
|                  |                                  |                             | clients/tools    |
|                  |                                  |                             | only)            |
+------------------+----------------------------------+-----------------------------+------------------+
| Configuration    | ``cognito_identity_pool_id``     | ``cognito_identity_id``     | MAY              |
| files            |                                  |                             |                  |
+------------------+----------------------------------+-----------------------------+------------------+

- **Identity Pool ID**: Used to fetch an Identity ID from Amazon Cognito
  Identity service.
- **Identity ID**: Used to fetch identity tokens from Amazon Cognito Identity
  service.

.. _aws-identity-resolvers-cognito-identity-account-id:

Account ID
==========

A standard AWS account ID. The type of this parameter MUST be an optional
string. In the priority order that the configuration values specification
defines, the keys for this parameter are:

====================== ================== ================================
Source                 Key                Requirement level
====================== ================== ================================
Provider configuration ``accountId``      MUST
JVM system properties  ``aws.accountId``  MUST (JVM clients/tools only)
Environment variables  ``AWS_ACCOUNT_ID`` MAY
SDK Store              ``AccountId``      SHOULD (.NET clients/tools only)
Configuration files    ``account_id``     MAY
====================== ================== ================================

This parameter specifies the AWS Account where the Cognito Identity (or Identity
Pool) is located and credentials will be granted for this account. This is
optional for all Cognito Identity operations.

.. _aws-identity-resolvers-cognito-identity-cognito-identity-pool-region:

Cognito Identity Pool Region
============================

Implementations MUST support a configuration parameter to specify the AWS Region
of the Cognito Identity Pool. The type of this parameter MUST be an optional
string. In the priority order that the configuration values specification
defines, the keys for this parameter are:

+------------------------+--------------------------------------+--------------------------+
| Source                 | Key                                  | Requirement level        |
+========================+======================================+==========================+
| Provider configuration | ``identityPoolRegion``               | MUST                     |
+------------------------+--------------------------------------+--------------------------+
| JVM system properties  | ``aws.cognitoIdentityPoolRegion``    | MUST (JVM clients/tools  |
|                        |                                      | only)                    |
+------------------------+--------------------------------------+--------------------------+
| Environment variables  | ``AWS_COGNITO_IDENTITY_POOL_REGION`` | MAY                      |
+------------------------+--------------------------------------+--------------------------+
| SDK Store              | ``CognitoIdentityPoolRegion``        | SHOULD (.NET             |
|                        |                                      | clients/tools only)      |
+------------------------+--------------------------------------+--------------------------+
| Configuration files    | ``cognito_identity_pool_region``     | MAY                      |
+------------------------+--------------------------------------+--------------------------+

This parameter specifies the region where the Cognito Identity Pool is located
which may differ from an application's ``AWS_REGION`` depending on how users
distribute their resources. Implementations MUST use ``AWS_COGNITO_POOL_REGION``
if provided and fall back to using ``AWS_REGION``.

.. _aws-identity-resolvers-cognito-identity-custom-role-arn:

Custom Role ARN
===============

Implementations MUST support a configuration parameter to specify a custom IAM
role ARN to assume for credentials. The type of this parameter MUST be a
nullable/optional string. In the priority order that the configuration values
specification defines, the keys for this parameter are:

+------------------------+---------------------------------+--------------------------+
| Source                 | Key                             | Requirement level        |
+========================+=================================+==========================+
| Provider configuration | ``customRoleArn``               | MUST                     |
+------------------------+---------------------------------+--------------------------+
| JVM system properties  | ``aws.cognitoCustomRoleArn``    | MUST (JVM clients/tools  |
|                        |                                 | only)                    |
+------------------------+---------------------------------+--------------------------+
| Environment variables  | ``AWS_COGNITO_CUSTOM_ROLE_ARN`` | MAY                      |
+------------------------+---------------------------------+--------------------------+
| SDK Store              | ``CognitoCustomRoleArn``        | SHOULD (.NET             |
|                        |                                 | clients/tools only)      |
+------------------------+---------------------------------+--------------------------+
| Configuration files    | ``cognito_custom_role_arn``     | MAY                      |
+------------------------+---------------------------------+--------------------------+

.. _aws-identity-resolvers-cognito-identity-identity-provider-logins:

Identity Provider Logins
========================

Implementations MUST support a configuration parameter to specify identity
provider authentication tokens. The type of this parameter MUST be a
nullable/optional map/dictionary of strings. In the priority order that the
configuration values specification defines, the keys for this parameter are:

====================== ========== =================
Source                 Key        Requirement level
====================== ========== =================
Provider configuration ``logins`` MUST
JVM system properties  N/A        MUST NOT
Environment variables  N/A        MUST NOT
SDK Store              N/A        MUST NOT
Configuration files    N/A        MUST NOT
====================== ========== =================

This parameter contains a map of identity provider names to their corresponding
authentication tokens. Common provider names include ``accounts.google.com``,
``www.facebook.com``, ``www.amazon.com``, and ``graph.facebook.com``.
Implementors MAY make ``Logins`` a mutable property and MAY fire a public event
from the credentials provider when the identity changes.

.. _aws-identity-resolvers-cognito-identity-cognito-client:

Cognito Client
==============

Implementations MUST support an optional configuration parameter to specify a
fully initialized Cognito client. In the priority order that the configuration
values specification defines, the keys for this parameter are:

====================== ================= =================
Source                 Key               Requirement level
====================== ================= =================
Provider configuration ``cognitoClient`` MAY
JVM system properties  N/A               MUST NOT
Environment variables  N/A               MUST NOT
SDK Store              N/A               MUST NOT
Configuration files    N/A               MUST NOT
====================== ================= =================

.. _aws-identity-resolvers-cognito-identity-credentials-resolution-behavior:

Credentials Resolution Behavior
===============================

.. _aws-identity-resolvers-cognito-identity-identity-id-resolution:

Identity ID Resolution
----------------------

- Implementations MUST use the provided ``IdentityId`` if available.
- If ``IdentityId`` is not provided, implementations MUST call the Cognito
  ``GetId`` API with the provided ``IdentityPoolId`` to obtain an identity ID.
- Implementations MUST memoize the result of ``GetId`` to ensure consistent
  identity use across subsequent requests.
- If ``Logins`` is provided, implementations MUST include it in both ``GetId``
  and subsequent credentials retrieval calls.

  - When updated, implementations MUST make a new call to ``GetId`` and
    ``GetCredentialsForIdentity``.

    - The value of the ``identityId`` may remain the same, but a new call to
      ``GetId`` is required to properly associate the identity with the new
      login provider.

- If ``AccountId`` is provided, implementations MUST include it when calling
  ``GetId``.
- Implementations MUST use ``IdentityPoolRegion`` if it is provided. Otherwise,
  they MUST use the default region resolved by the client (e.g., ``AWS_REGION``
  from environment variables, ``region`` from configuration file, etc.).

.. _aws-identity-resolvers-cognito-identity-fetching-credentials:

Fetching Credentials
--------------------

- Implementations MUST call ``GetCredentialsForIdentity`` to obtain credentials.

  - If ``CustomRoleArn`` is provided, implementations MUST include it in the
    ``CustomRoleArn`` parameter when calling ``GetCredentialsForIdentity``.
  - If ``Logins`` is provided, implementations MUST include it in the ``Logins``
    parameter when calling ``GetCredentialsForIdentity``.
  - The memoized (or provided) ``IdentityId`` MUST be used in calls to
    ``GetCredentialsForIdentity`` .

- Implementations MUST check if existing credentials are expired prior to
  returning them. If they are expired new credentials MUST be fetched using the
  memoized ``IdentityId``.

  - The :doc:`credential refresh behavior
    specification </aws/identity-resolvers/credential-refresh>`
    defines how these credentials are cached and refreshed, including continuing
    to use the cached credentials when a refresh fails, and takes precedence
    over this requirement.
  - Implementations MUST debounce simultaneous credentials refreshes to ensure
    that only a single request at a time is in flight.

.. _aws-identity-resolvers-cognito-identity-miscellaneous:

Miscellaneous
-------------

- HTTP clients caching responses by default MUST disable caching behavior for
  these requests.

.. _aws-identity-resolvers-cognito-identity-error-handling:

Error Handling
--------------

- Implementations MUST define and throw clear, client-specific exceptions for
  errors encountered during credentials resolution.
- Retryable Errors:

  - Credentials retrieval failures
  - Transient service unavailability
  - Timeout errors

- Non-Retryable Errors:

  - Missing required configuration parameters
  - Invalid identity provider details
  - Invalid custom role ARN

- Client-specific errors MUST provide actionable messages to guide users in
  troubleshooting and resolution.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `cognito-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/cognito-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/cognito-tests.schema.json>`__:
  The Cognito credentials provider: how it resolves the identity ID, requests credentials, and refreshes them when they expire or when the logins change. 7 tests.
