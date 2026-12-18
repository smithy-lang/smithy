.. _aws-identity-resolvers-http-credentials:

================
HTTP credentials
================

This specification defines a provider that supports retrieval of AWS credentials
from an arbitrary HTTP(S) endpoint specified by the environment. The provider is
restricted to communication over loopback and allowlisted link-local interfaces
unless the target endpoint is over HTTPS. The credentials request can also
include an authentication token loaded through the environment.

Implementations **MUST** perform the credentials request using the HTTP ``GET``
method.

.. _aws-identity-resolvers-http-credentials-uri-resolution:

URI Resolution
==============

A provider implementation **MUST** respect the following sources, in order of
priority, to determine the request URI:

- If ``AWS_CONTAINER_CREDENTIALS_RELATIVE_URI`` is set, its value is appended to
  the default link-local host of ``169.254.170.2``.
- If ``AWS_CONTAINER_CREDENTIALS_FULL_URI`` is set, its value is taken as-is.

If none of the above sources yield a value, the provider **MUST** fail to
resolve indicating as such. The provider **MAY** choose to assert syntactical
validity of the resulting URI and fail to resolve if noncompliant (such as per
`RFC 3986 <https://datatracker.ietf.org/doc/html/rfc3986>`__).

.. _aws-identity-resolvers-http-credentials-uri-validation:

URI validation
==============

Implementations **SHOULD** support DNS lookup for URIs provided as a hostname,
but if they do not, **MUST** fail to resolve if the resolved URI host is not
given as an IP address and does not have an HTTPS scheme.

If the resolved URI’s scheme is HTTPS, its hostname may be used in the request.
Otherwise, implementations **MUST** fail to resolve when the URI hostname does
not satisfy any of the following conditions:

- is within the loopback CIDR (IPv4 ``127.0.0.0/8``, IPv6 ``::1/128``)
- is the ECS container host ``169.254.170.2``
- is the EKS container host (IPv4 ``169.254.170.23``, IPv6 ``fd00:ec2::23``)

.. _aws-identity-resolvers-http-credentials-authorization:

Authorization
=============

If a token source is present, implementations **MUST** present authorization via
an ``Authorization`` header of the following form:

::

   Authorization: %s

Where ``%s`` is the value read from one of the sources described below.
Implementations **MUST** verify that the resolved value does not contain the
``\r\n`` newline sequence that would otherwise break the resulting HTTP request.

Implementations **MAY** choose to validate syntactical validity of the token
value, verifying that it conforms to the format of ``<scheme> <value>``.

A provider implementation **MUST** respect the following sources, in order of
priority, to determine how to present authentication in the request:

- ``AWS_CONTAINER_AUTHORIZATION_TOKEN_FILE``
- ``AWS_CONTAINER_AUTHORIZATION_TOKEN``

If none of the above sources are set, the request **MUST NOT** contain an
``Authorization`` header.

The following sections describe how each of these environment settings are
handled.

.. _aws-identity-resolvers-http-credentials-aws-container-authorization-token-file:

``AWS_CONTAINER_AUTHORIZATION_TOKEN_FILE``
------------------------------------------

Contains an **absolute** file path, the contents of which contain the
authorization token in plain text. Implementations **MUST NOT** attempt to
perform any massaging, expansion, or normalization of the path value, it must be
taken as-is when attempting to access the file it points to.

The provider implementation **MUST** re-read the contents of the file every time
it makes a credentials request.

If ``AWS_CONTAINER_AUTHORIZATION_TOKEN_FILE`` is set, and the file cannot be
opened or read for any reason (doesn’t exist, no permissions, invalid bytes,
etc.), implementations **MUST** fail to resolve. Implementations **SHOULD** be
specific about the particular reason for failure in this case.

.. _aws-identity-resolvers-http-credentials-aws-container-authorization-token:

``AWS_CONTAINER_AUTHORIZATION_TOKEN``
-------------------------------------

Contains a static value, the contents of which are used directly as the
authorization token.

.. _aws-identity-resolvers-http-credentials-response-handling:

**Response handling**
=====================

.. _aws-identity-resolvers-http-credentials-success:

Success
-------

If the response received contains a ``200`` status code, implementations
**MUST** attempt to treat the response as a JSON document and deserialize the
following information from it:

=============== =============== ==================================
name            type            description
=============== =============== ==================================
AccessKeyId     string          AWS credentials: access key ID
SecretAccessKey string          AWS credentials: secret access key
Token           string          AWS credentials: session token
AccountId       string          AWS credentials: AWS account ID
Expiration      string(rfc3339) expiration time of the credentials
=============== =============== ==================================

The information in these fields is returned as retrieved credentials.

Implementations **MUST NOT** fail to resolve if additional fields are present in
the response body that are not listed above.

.. _aws-identity-resolvers-http-credentials-error:

Error
-----

If the received response contains a non-``200`` status code, the implementation
**MUST** fail to resolve. Implementations **SHOULD** include the HTTP status
code as client-specific error metadata.

If the body of an error response happens to be a JSON document, implementations
**MAY** attempt to deserialize the following information from the response
document to be returned as client-specific error metadata.

======= ====== ============================
name    type   description
======= ====== ============================
Code    string human-readable error code
Message string human-readable error message
======= ====== ============================

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `http-credentials-request-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/http-credentials-request-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/http-credentials-request-tests.schema.json>`__:
  The request the HTTP credentials provider constructs for the environment variables of the process. 11 tests.
* `http-credentials-response-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/http-credentials-response-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/http-credentials-response-tests.schema.json>`__:
  The credentials or the error the HTTP credentials provider returns for the response of the endpoint. 5 tests.
