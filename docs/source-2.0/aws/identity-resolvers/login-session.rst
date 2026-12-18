.. _aws-identity-resolvers-login-session:

=============
Login session
=============

This specification describes how clients and tools consume AWS credentials
vended by AWS Sign-In, which allows users to easily acquire AWS credentials for
their client tools that correspond to an AWS Console session. Interactive tools,
such as the AWS CLI, acquire these credentials initially and cache them in the
login session files that this specification describes.

The login credentials provider is a profile-based provider that clients MUST
support as part of the default credential chain. If the client follows the
:doc:`credentials provider chain search precedence
specification </aws/identity-resolvers/default-chain>`, it MUST be
inserted between ``Profile: legacy SSO`` and ``Profile: process``.

.. _aws-identity-resolvers-login-session-profile-format:

Profile format
==============

Profiles configured for the login credentials provider MUST use the following
format. If ``login_session`` is not present in the resolved profile, clients
MUST continue searching their credentials provider chain.

::

   [profile dev]
   login_session = arn:aws:iam::0123456789012:user/Admin

The tool that acquires the login credentials writes the ``login_session``
setting to the profile.

.. _aws-identity-resolvers-login-session-acquiring-aws-credentials:

Acquiring AWS Credentials
=========================

.. _aws-identity-resolvers-login-session-token-location:

Token Location
--------------

Using the value of the ``login_session`` described above, the tool MUST
construct a path in the ``/.aws/login/cache`` directory in the ``home`` or user
folder: ``~/.aws/login/cache`` directory on Linux and macOS, or
``%USERPROFILE%\.aws\login\cache`` on Windows.

The tool MUST support overriding the default directory via the
``AWS_LOGIN_CACHE_DIRECTORY`` environment variable.

The filename for a given session is the SHA256 hash of the ``login_session``
value from the profile, with .\ ``json`` appended at the end. The tool MUST
remove leading and trailing whitespace before hashing.

The Python pseudocode to generate the cached filename is as follows:

.. code:: python

   directory = os.environ.get('AWS_LOGIN_CACHE_DIRECTORY', '~/.aws/login/cache')
   login_session_bytes = utf8_encode(login_session.strip()) # Get the UTF-8 encoded bytes of the login_session name, without whitespace
   login_session_sha256 = sha256_hexdigest(login_session_bytes) # Generate the final path for the cached token on disk
   cache_token_location = directory + os.path.sep + login_session_sha256 + '.json'

.. _aws-identity-resolvers-login-session-token-format:

Token Format
------------

The login credentials provider assumes that an access token has already been
resolved and cached to disk.

If the token file does not exist for a given ``login_session``, the client MUST
throw an error, and suggest the user needs to log in again.

::

   # Sample CLI message, but clients should return an idiomatic exception/error/etc.
   ~ aws s3 ls --profile login

   Failed to load cached credentials for profile 'login', please reauthenticate.

The cached token will be a JSON file in the following format. It MAY be
minified.

.. code:: json

   {
     "accessToken": {
       "accessKeyId": "AKIAIOSFODNN7EXAMPLE",
       "secretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
       "sessionToken": "AQoEXAMPLEH4aoAH0gNCAPyJxz4BlCFFxWNE1OPTgk5TthT+FvwqnKwRcOIfrRh3c/LTo6UDdyJwOOvEVPvLXCrrrUtdnniCEXAMPLE/IvU1dYUg2RVAJBanLiHb4IgRmpRV3zrkuWJOgQs8IZZaIv2BXIa2R4OlgkBN9bkUDNCJiBeb/AXlzBBko7b15fjrBs2+cTQtpZ3CYWFXG8C5zqx37wnOE49mRl/+OtkIKGO7fAE",
       "accountId": "012345678901",
       "expiresAt": "2025-09-14T04:05:45Z",
     },
     "tokenType": "aws_sigv4",
     "refreshToken": "<opaque string>",
     "idToken": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWV9.EkN-DOsnsuRjRO6BxXemmJDm3HbxrbRzXglbN2S4sOkopdU4IsDxTI8jO19W_A4K8ZPJijNLis4EZsHeY559a4DFOd50_OqgHs3UjpbCqhpuU5K_TGOj3pY-TJXSw",
     "clientId": "arn:aws:signin:::devtools/same-device",
     "signInRegion": "us-east-1",
     "dpopKey": "-----BEGIN EC PRIVATE KEY-----\nMHcCAQEEIFDZHUzOG1Pzq+6F0mjMlOSp1syN9LRPBuHMoCFXTcXhoAoGCCqGSM49\nAwEHoUQDQgAE9qhj+KtcdHj1kVgwxWWWw++tqoh7H7UHs7oXh8jBbgF47rrYGC+t\ndjiIaHK3dBvvdE7MGj5HsepzLm3Kj91bqA==\n-----END EC PRIVATE KEY-----\n"
   }

- ``accessToken`` - A JSON object containing the access token and its metadata.

  - The ``accessKeyId``, ``secretAccessKey``, and ``sessionToken``, returned
    from Sign-In.
  - ``expiresAt`` - The expiration time of the ``accessToken`` as an `RFC
    3339 <https://datatracker.ietf.org/doc/html/rfc3339>`__ formatted timestamp.
  - ``accountId`` - the 12-digit number that uniquely identifies an AWS account.
    Stored as a string.

- ``tokenType`` - Returned by Sign-In, only expected to be ``aws_sigv4``
  initially.
- ``idToken`` - A JWT, containing info from Sign-In about which
  account/role/etc. the ``accessToken`` is for.
- ``refreshToken`` - An opaque string returned by Sign-In.
- ``clientId`` - The ARN of the client ID used when acquiring the token
  (``arn:aws:signin:::devtools/same-device`` OR
  ``arn:aws:signin:::devtools/cross-device``)
- ``signInRegion`` - The region the interactive tool called Sign-In's operations
  in when it acquired the token. OPTIONAL, since tokens cached by earlier tool
  versions do not contain it, and tools omit it when their Sign-In endpoint was
  overridden.
- ``dpopKey`` - PEM file contents containing the base64-encoding of the
  ``ECPrivateKey`` format defined by `RFC5915: Elliptic Curve Private Key
  Structure <https://datatracker.ietf.org/doc/html/rfc5915>`__. It MUST include
  the public key coordinates as some client languages cannot derive them without
  additional dependencies.

.. _aws-identity-resolvers-login-session-providing-the-access-token:

Providing the Access Token
--------------------------

When loading the token, the client MUST validate that the ``accessToken`` (and
its keys) ``clientId``, ``refreshToken``, ``dpopKey``, and AWS Sign-In Client
(if the client needs a separate client to call ``CreateOAuth2Token``) are
present. If any are missing, they MUST raise an exception. If the Sign-In client
is missing the exception SHOULD provide instructions or a suggestion to add it.

If the access token is valid according to the ``expiresAt`` field, the login
credentials provider MUST return the ``access_token`` and ``accountId`` values
however the client would represent temporary STS credentials (an
``AWSCredentials``, ``RefreshableAWSCredentials``, etc. object ), with the
``expiry`` timestamp set.

.. _aws-identity-resolvers-login-session-token-refresh:

Token refresh
=============

The Login credentials provider MUST NOT return expired tokens and clients MUST
attempt to refresh the access token.

To refresh the token the login credentials provider MUST first reload the token
from disk to ensure the token hasn't already been refreshed externally.

If proceeding with the refresh, the client MUST call the ``CreateOAuth2Token``
operation of the Sign-In service with the following request parameters:

1. ``tokenInput`` - A structure with the following members:

   1. ``clientId`` - The value of the token file’s ``clientId`` key.
   2. ``grantType`` - Hard-coded to ``refresh_token``
   3. ``refreshToken`` - The value of the token file’s ``refreshToken`` key.

Refresh tokens are regional and MUST be redeemed in the region they were issued
in. When the token file contains a non-empty ``signInRegion``, clients MUST use
it as the region for the ``CreateOAuth2Token`` request, in preference to the
profile, the environment, and any region configured on the client making the
original request, none of which is guaranteed to match where the login took
place.

The DPoP proof is bound to the URL the request is sent to, so the region used to
resolve the endpoint for the proof's ``htu`` MUST be the same region resolved
for the ``CreateOAuth2Token`` request. A client that computes the proof while
building the request, rather than after endpoint resolution, MUST apply
``signInRegion`` before computing it.

If ``signInRegion`` is missing or empty, which is the case for tokens cached by
tools that predate this field or written with an overridden Sign-In endpoint,
Clients MUST fall back to their existing region resolution logic. Clients MUST
NOT write ``signInRegion`` into the token file after such a refresh.

To avoid blocking customer operation calls:

1. Clients MUST follow the refresh windows of the :doc:`credential refresh
   specification </aws/identity-resolvers/credential-refresh>` to
   refresh the token before the specified expiry time. Clients MAY also eagerly
   refresh the token in the background, as the :doc:`credential refresh
   specification </aws/identity-resolvers/credential-refresh>`
   describes for proactive refresh.
2. Clients MUST follow the concurrency requirements of the :doc:`credential refresh
   specification </aws/identity-resolvers/credential-refresh>` to
   ensure the token is refreshed without blocking customer threads.

If the refresh flow fails to generate a new token for any reason, the provider
MUST report the failure to the caching ``IdentityResolver`` rather than return
the existing token's credentials. The caching ``IdentityResolver`` continues
using the cached credentials and applies the refresh backoff, as specified for
token-backed providers in the :doc:`credential refresh
specification </aws/identity-resolvers/credential-refresh>`. Clients
MUST log failed refresh attempts.

For the following cases when the ``CreateOAuth2Token`` call returns an error,
Clients MUST raise a client exception that directs the user to reauthenticate:

1. ``AccessDeniedException`` with its ``error`` member set to ``TOKEN_EXPIRED``

   - This is the case when the refresh token has expired.
   - Suggested message: *"Your session has expired. Please reauthenticate."*

2. ``AccessDeniedException`` with its ``error`` member set to
   ``USER_CREDENTIALS_CHANGED``

   - This is the case when the user changes their password, which invalidates
     existing refresh tokens.
   - Suggested message: *"Unable to refresh credentials because of a change in
     your password. Please reauthenticate with your new password."*

3. ``AccessDeniedException`` with its ``error`` member set to
   ``INSUFFICIENT_PERMISSIONS``

   - This is the case when the user no longer has the ``CreateOAuth2Token``
     permission.
   - Suggested message: *"Unable to refresh credentials due to insufficient
     permissions. You may be missing permission for the
     'signin:CreateOAuth2Token' action."*

If the tool also provides a login command, it SHOULD include the login command
in the message: *"Please reauthenticate with 'aws login'"*.

For other errors from the ``CreateOAuth2Token`` call, the client MUST continue
raising the service exception.

.. _aws-identity-resolvers-login-session-dpop:

DPoP
----

The credentials provider MUST support `RFC 9449: OAuth 2.0 Demonstrating Proof
of Possession (DPoP) <https://datatracker.ietf.org/doc/html/rfc9449>`__. Refresh
requests MUST be signed with private key that was used when the CLI initially
acquired the access and refresh token. This allows the server to verify that
refresh requests are from the same client who initially requested the access
token, preventing attackers from using intercepted refresh tokens.

The tool MUST populate the ``DPoP`` HTTP header for ``CreateOAuth2Token``
requests with a signed JWT (`RFC 7519: JSON Web
Token <https://datatracker.ietf.org/doc/html/rfc7519>`__), which includes a JWK
(`RFC 7517: JSON Web Key <https://datatracker.ietf.org/doc/html/rfc7517>`__).

This MUST be implemented with the *ES256: ECDSA using P-256 and SHA-256*.

To generate the value for the DPoP header, the tool MUST:

1. Load the private key from the ``dpopKey`` key in the cached token.
2. Construct the header and payload as shown below.

   1. These are JSON objects per `RFC7519 Section
      3 <https://datatracker.ietf.org/doc/html/rfc7519#section-3>`__. It is not
      necessary to canonicalize or remove white-space.

3. Base64URL encode the header and payload, then combine them with a period
   separating them.

   1. Base64URL encoding is described by `RFC 4648 Section
      5 <https://www.rfc-editor.org/rfc/rfc4648#section-5>`__.

4. Sign the message from step #3 using the key from step #1.
5. Base64URL encode the signature, and append it to the existing message after
   another period.
6. Set the ``DPoP`` header with the value from step 5.

.. code:: python

   # Python code for populating the DPoP header value (with the cryptography package)


   private_key = serialization.load_pem_private_key(
       token_json['dpopKey'],
   )
   public_numbers = private_key.public_key().public_numbers()

   header = {
     "typ":"dpop+jwt", # hardcoded
     "alg":"ES256", # signing algorithm
     "jwk": {
       "kty":"EC", # key type
       "x": base64url_encode(public_numbers.x.to_bytes()), # public x coordinate
       "y": base64url_encode(public_numbers.y.to_bytes()), # public y coordinate
       "crv":"P-256" # curve name
     }
   }

   payload = {
     "jti":"d433d4c5-9882-411d-9e20-0a81c88a6fc5", # unique identifier (UUID4)
     "htm":"POST", # hardcoded
     "htu":"http://us-east-1.signin.amazon.com/v1/token", # endpoint of the CreateOAuth2Token operation, with path
     "iat":1562262616 # current UTC timestamp, specified number of seconds from 1970-01-01T00:00:00Z UTC 
   }

   message = base64url_encode(json.dumps(header)) + '.' + base64url_encode(json.dumps(payload))
   signature = private_key.sign(message, ec.ECDSA(hashes.SHA256()))
   r, s = decode_dss_signature(signature)
   signature_bytes = r.to_bytes(32, 'big') + s.to_bytes(32, 'big')
   header_value = message + '.' + base64url_encode(signature_bytes)

Note: An ECDSA P-256 signature can be represented by an (EC) point (R, S), where
R and S are unsigned integers. JSON Web Signatures (JWS) requires you to first
concatenate the 32-byte representation of the integers as a 64-byte byte array,
then ``base64url_encode`` that array. If your signer returns a different format,
such as an ASN.1 signature, you may need to extract the R and S values. Refer to
the `example <https://datatracker.ietf.org/doc/html/rfc7515#appendix-A.3>`__ in
RFC 7515.

Since one of the inputs is the URL that the request will be sent to, it is
helpful to defer the DPoP calculation until after endpoint resolution has run.
If the tool needs to compute the DPoP value while building the request, it
SHOULD use the same endpoint resolution as it would for the actual request. This
may be accomplished by calling their endpoint provider directly, or by
simulating a request.

Clients SHOULD avoid reading the cached token file again for the ``dpopKey``
value, since another process may have updated it between the client's decision
to refresh credentials and calculating the DPoP proof.

.. _aws-identity-resolvers-login-session-updating-the-refreshed-token:

Updating the refreshed token
----------------------------

Upon successfully refreshing the token via the ``CreateOAuth2Token`` API the
client MUST write the updated token to the on disk cache in the format described
in `Token Format <#token-format>`__.

The client MUST update the following token fields using the corresponding values
in the response output, preserving the rest of the original token values:

1. Within ``accessToken``:

   1. The ``accessKeyId``, ``secretAccessKey``, and ``sessionToken``, returned
      from Sign-In.
   2. ``expiresAt`` - ``CreateOAuth2Token`` returns ``expiresIn`` specified in a
      number of seconds. The client MUST transform this to an `RFC
      3339 <https://datatracker.ietf.org/doc/html/rfc3339>`__ formatted
      timestamp based on the current time as close as possible to when the
      response was received.

2. ``refreshToken``

.. region-begin: aws-identity-resolvers-login-session-login-session-files

.. _aws-identity-resolvers-login-session-login-session-files:

Login session files
===================

For a tool or client that creates the cached token file or its directory, if
possible, on UNIX platforms (Linux and Mac):

- File permissions for the cached token file MUST be ``0600``

- Directory permissions for the cache directory ``~/.aws/login/cache`` MUST be
  ``0700`` (directories need the execute bit).

- Permissions MUST be set only for newly created cache file and directory. For
  existing cache file and directory, the permissions MUST NOT be changed as
  users may have set it to any value.

- Setting permissions MUST be an atomic operation. If setting of permissions
  fails, throw an exception and do not continue. For clients that do not support
  setting permissions in the same create API call, a best-effort attempt should
  be made to delete the cache file and/or directory.

- Clients SHOULD implement an opt-out flag to preserve the behavior of not
  explicitly setting permissions.

  - **Env var:** ``AWS_RESTRICT_FILE_PERMISSIONS``
  - **JVM sys prop:** ``aws.restrictFilePermissions`` (Java and Kotlin clients
    only)
  - **SDK store/AWSConfigs:** ``RestrictFilePermissions`` (.NET SDK only)

  This is an enum flag with the following possible values (case-insensitive):

  - **USER_READ_WRITE**: *This is the default value.* Sets file permissions to
    owner read/write only (``0600``) and directory permissions to owner only
    (``0700``) when creating new cache files and directories. Existing files and
    directories are not modified.
  - **UNRESTRICTED**: Does not set any file or directory permissions, relying on
    the system's default umask.

- For non-UNIX platforms, clients MUST NOT attempt to set the permissions.

.. region-end: aws-identity-resolvers-login-session-login-session-files

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `login-provider-test-cases.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/login-provider-test-cases.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/login-provider-test-cases.schema.json>`__:
  How the login credentials provider reads a cached login session file and refreshes it: which files are valid, which are rejected, the CreateOAuth2Token request the provider sends, and the credentials and cache contents it produces. 13 tests.
