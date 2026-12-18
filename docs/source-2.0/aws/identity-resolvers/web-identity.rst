.. _aws-identity-resolvers-web-identity:

============
Web identity
============

This specification defines a credential provider that allows customers to
configure their client to retrieve temporary credentials from the Security Token
Service (STS) using an OpenID Connect (OIDC) token generated or obtained via
some external mechanism. Such a credential provider is useful in environments
where the primary mechanism for authentication is OpenID, and customers wish to
reuse similar mechanisms for authenticating with AWS.

In principle, this credential provider functions similarly to the container
credential provider.

.. _aws-identity-resolvers-web-identity-configuration-properties:

Configuration Properties
========================

The credential provider shall take as input two required values:

- The location of a file on disk which contains the OIDC token
- The ARN of the IAM role to be assumed

The credential provider must also allow the user to optionally provide a name to
identify the session.

The credential provider shall first attempt to load these values from the
process environment. If this attempt fails (i.e. at least one of the required
properties is not defined), it must then attempt to load them from the shared
config file for the currently active profile.

+-----------------------------+--------------+---------------------------------+
| **Environment Variable**    | **Required** | **Description**                 |
+=============================+==============+=================================+
| AWS_WEB_IDENTITY_TOKEN_FILE | yes          | Path to the file on disk        |
|                             |              | containing OIDC token           |
+-----------------------------+--------------+---------------------------------+
| AWS_ROLE_ARN                | yes          | The IAM role to be assumed      |
+-----------------------------+--------------+---------------------------------+
| AWS_ROLE_SESSION_NAME       | no           | The IAM session name used to    |
|                             |              | distinguish session             |
+-----------------------------+--------------+---------------------------------+

+----------------------------+--------------+----------------------------------+
| **Shared Config Variable** | **Required** | **Description**                  |
+============================+==============+==================================+
| web_identity_token_file    | yes          | Path to the file on disk         |
|                            |              | containing OIDC token            |
+----------------------------+--------------+----------------------------------+
| role_arn                   | yes          | The IAM role to be assumed       |
+----------------------------+--------------+----------------------------------+
| role_session_name          | no           | The IAM session name used to     |
|                            |              | distinguish session              |
+----------------------------+--------------+----------------------------------+

If a value for the ``AWS_ROLE_SESSION_NAME``/``role_session_name`` variable is
not provided, the client must generate a suitable one on behalf of the customer.
This generated value must remain constant for the lifetime of the process, and
must be the same value used by all instances of this credential provider within
the same process.

.. _aws-identity-resolvers-web-identity-assuming-the-role:

Assuming the Role
=================

The credential provider must perform two basic steps in order obtain the
temporary credentials:

1. Load the OIDC token from disk
2. Using the resolved input parameters and the loaded OIDC token, call the
   ``AssumeRoleWithWebIdentity`` operation

Before each call to STS, the credential provider must first load the current
token from the given location on disk.

To obtain the temporary credentials, the client shall invoke the
``AssumeRoleWithWebIdentity`` STS operation using the resolved values of the
configuration properties as input to the operation:

.. code:: text

   {
       "RoleArn" : <role_arn>,
       "WebIdentityToken": <web_identity_token>,
       "RoleSessionName": <role_session_name>
       ...
   }

Clients must ensure that the credentials are not expired before using them to
sign and send a request. To reduce the number of service calls to STS and disk
reads, clients may choose to cache the result of the
``AssumeRoleWithWebIdentity`` and perform the steps to assume the role again
only when the credentials are near their expiration time.

The :doc:`credential refresh behavior
specification </aws/identity-resolvers/credential-refresh>` defines
how these credentials are cached and refreshed, including continuing to use the
cached credentials when a refresh fails, and takes precedence over this
requirement.

.. _aws-identity-resolvers-web-identity-default-credential-provider-chain:

Default Credential Provider Chain
=================================

For clients that support a default credential provider chain, this provider must
be placed before EC2 instance credential provider to ensure that this provider
has a chance to execute first and supply valid credentials before deferring to
the instance credentials provided by the EC2 host.

.. _aws-identity-resolvers-web-identity-errors-and-retry:

Errors and Retry
================

Loading the OIDC token and calling ``AssumeRoleWithWebIdentity`` may each fail
for a variety of reasons. The client must treat a subset of these failures as
retryable and retry the process.

Any error when attempting to load the contents of the OIDC token must be treated
as retryable.

For the ``AssumeRoleWithWebIdentity`` operation, the following exceptions from
STS must be retried:

- ``ExpiredToken``

  This indicates that the OIDC token is expired, so the credential provider must
  load the OIDC token and call ``AssumeRoleWithWebIdentity`` again.

- ``IDPCommunicationError``

  This indicates an error when communicating with the identity provider that
  generated the token. In this case, the client should call
  ``AssumeRoleWithWebIdentity`` again without loading the OIDC token again.

  STS clients also retry ``IDPCommunicationError`` as a transient error, as the
  :doc:`retry strategies
  specification </additional-specs/retry-strategies/index>` defines
  in ``aws.sts.idpCommunicationErrorRetry``.

Both exceptions have a status code of 400.

All other errors must be treated as non-retryable.

The exact retry strategy used is at the discretion of each client. One possible
retry strategy would be to retry the process at most 3 times, resulting in at
most 4 attempts, and using exponential backoff to add delay between attempts.

.. _aws-identity-resolvers-web-identity-oidc-token-loading:

OIDC Token Loading
==================

The clients shall assume that some external process, such as Kubernetes, is
responsible for placing this file on disk, and it refreshes this file at regular
intervals. The details of its generation are outside the scope of this document.

If the path provided for the
``AWS_WEB_IDENTITY_TOKEN_FILE``/``web_identity_token_file`` property is not an
absolute path, then it must be treated as relative to the process' working
directory.

Clients shall assume that the file contains the encoded OIDC token and that the
characters are ``ASCII`` encoded\*.

It is guaranteed that the file, if it exists, is complete. In other words,
implementations may assume that updates to the file are atomic and do not need
to account for partial files.

To load the token, the file is opened for reading, and its full contents are
read and decoded as a ``ASCII`` string. The token is completely read when
end-of-file has been reached.

Clients may optimize this process. For example, if the client is able to
reliably determine that a file is unchanged from the last time it was read, it
may choose not to reopen the file and instead use the previously read value.
Another option, if the OS and filesystem supports it, is to add a file watcher
so the credential provider can be notified when the file is updated.

*\*OIDC tokens are JSON Web Tokens (JWT). JWT's are 3 base64 encoded strings
joined by the '``.``' character.*

.. _aws-identity-resolvers-web-identity-session-name-generation:

Session Name Generation
=======================

This generated value must conform to the constraints placed on
``RoleSessionName`` input parameter by STS:

- Its length must be in the range [2, 64]
- It must match the following regex: ``[\w+=,.@-]*``

A suitable possible generation scheme would be to use a random UUID in its
encoded form.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `assume-role-web-identity-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/assume-role-web-identity-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/assume-role-web-identity-tests.schema.json>`__:
  Resolution of the assume role with web identity credential provider's configuration, its AssumeRoleWithWebIdentity input, its retries and its generated session name. 7 tests.
