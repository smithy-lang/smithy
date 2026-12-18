.. _aws-identity-resolvers-imds:

================
IMDS credentials
================

This specification defines a credentials provider that retrieves credentials
from an Instance Metadata Service (IMDS) client in clients/tools using the
workflow specified in the :doc:`IMDS client behavior
specification </aws/identity-resolvers/imds>`.

This document uses `RFC 2119 <https://datatracker.ietf.org/doc/html/rfc2119>`__
terms for requirement levels such as **MUST**, **SHOULD**, **MAY**, etc.

.. _aws-identity-resolvers-imds-communication-with-imds:

Communication with IMDS
=======================

Implementations of this provider **MUST** communicate with IMDS according to the
:doc:`IMDS client behavior specification </aws/identity-resolvers/imds>`.
In particular:

- Implementations **MUST** follow the same semantics around metadata token
  retrieval and caching.
- Implementations **MUST NOT** fall back to IMDSv1 on token retrieval failures,
  unless required for backward compatibility (e.g. the client already supports
  IMDSv1 fallback). If a token cannot be acquired and no fallback is available,
  implementations **MUST** fail to retrieve credentials.

.. _aws-identity-resolvers-imds-configuration:

Configuration
=============

The following configuration options are supported for IMDS credentials
providers:

.. _aws-identity-resolvers-imds-imds-client-related-config:

IMDS client-related config
--------------------------

While the underlying IMDS client's configuration is generally separate from the
IMDS credentials provider's configuration, implementations of the credentials
provider **SHOULD** expose whichever of the following options is idiomatic for
their client/tool:

- The same set of configuration options specified in the :doc:`IMDS client behavior
  specification </aws/identity-resolvers/imds>`.
- The ability to configure an IMDS client delegate which has already been
  configured.

Regardless of the approach, implementations **MUST** support the ``endpoint``
and ``endpoint_mode`` configurations described in the :doc:`IMDS client behavior
specification </aws/identity-resolvers/imds>`.

.. _aws-identity-resolvers-imds-disable-imds-credentials-fetching:

Disable IMDS credentials fetching
---------------------------------

Implementations **MUST** support a configuration parameter to disable IMDS
credential fetching. The type of this parameter **SHOULD** be boolean where
possible (e.g., in internal representation). When parsing from strings (e.g.,
environment variables), value matching **MUST** be case-insensitive.

In priority order, the keys for this parameter are:

+-----------------------+-------------------------------+--------------------------+
| Source                | Key                           | Requirement level        |
+=======================+===============================+==========================+
| JVM system properties | ``aws.disableEc2Metadata``    | **MUST** (JVM            |
|                       |                               | clients/tools only)      |
+-----------------------+-------------------------------+--------------------------+
| Environment variables | ``AWS_EC2_METADATA_DISABLED`` | **MUST**                 |
+-----------------------+-------------------------------+--------------------------+
| SDK Store             | ``DisableEc2Metadata``        | **SHOULD** (.NET         |
|                       |                               | clients/tools only)      |
+-----------------------+-------------------------------+--------------------------+
| Configuration files   | ``disable_ec2_metadata``      | **MUST**                 |
+-----------------------+-------------------------------+--------------------------+

Setting this option to ``true`` disables the fetching of credentials from IMDS.
Implementations **MUST** respond the same as when IMDS is not available in the
local environment. The default value for this option **MUST** be ``false``.

.. _aws-identity-resolvers-imds-retrieving-credentials:

Retrieving credentials
======================

**Note**: This section presumes an implementation using a dedicated IMDS client
delegate in their credentials provider. Implementations which use an internal
IMDS client implementation **MUST** replicate the behaviors specified in the
:doc:`IMDS client behavior specification </aws/identity-resolvers/imds>`.

Credential caching, refresh, and static stability behavior are governed by the
:doc:`credential refresh
specification </aws/identity-resolvers/credential-refresh>` and apply
to this provider.

The following steps **MUST** be taken to resolve IMDS credentials:

1. The client obtains an IMDSv2 metadata token.

2. Resolve ``profileName``:

   1. If a client is using a supplied profile name (e.g. supplied by customer),
      or if it has already stored the profile name, skip directly to step 3.

   2. Otherwise, make a ``GET`` request to
      ``/latest/meta-data/iam/security-credentials/``. The request **MUST**
      include the IMDSv2 token header. Example IMDS response:

      ::

         HTTP/1.1 200 OK
         Content-Type: text/plain

         my-profile-name

      The client **MUST** store the profile name to be used with subsequent
      invocations of this workflow to refresh credentials.

3. Make a ``GET`` request to
   ``/latest/meta-data/iam/security-credentials/{profileName}``. The request
   **MUST** include:

   - The IMDSv2 token header: ``X-aws-ec2-metadata-token: <token>``
   - The extended credentials header: ``X-amzn-extended: 1``

   Example request:

   ::

      GET /latest/meta-data/iam/security-credentials/my-profile-name HTTP/1.1
      Host: 169.254.169.254
      X-aws-ec2-metadata-token: <token>
      X-amzn-extended: 1

   Example IMDS response (with AccountId):

   ::

      HTTP/1.1 200 OK
      Content-Type: text/plain

      {
        "Code" : "Success",
        "LastUpdated" : "2026-08-19T18:00:00Z",
        "Type" : "AWS-HMAC",
        "AccessKeyId" : "ASIAIOSFODNN7EXAMPLE",
        "SecretAccessKey" : "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "Token" : "AQoEXAMPLEH4aoAH0gNCAPyJxz4BlCFFxWNE1OPTgk5TthT+FvwqnKw...(truncated)",
        "Expiration" : "2026-08-19T19:00:00Z",
        "AccountId" : "123456789012"
      }

   Example IMDS response (without AccountId — legacy/unsupported IMDS):

   ::

      HTTP/1.1 200 OK
      Content-Type: text/plain

      {
        "Code" : "Success",
        "LastUpdated" : "2026-08-19T18:00:00Z",
        "Type" : "AWS-HMAC",
        "AccessKeyId" : "ASIAIOSFODNN7EXAMPLE",
        "SecretAccessKey" : "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "Token" : "AQoEXAMPLEH4aoAH0gNCAPyJxz4BlCFFxWNE1OPTgk5TthT+FvwqnKw...(truncated)",
        "Expiration" : "2026-08-19T19:00:00Z"
      }

4. Parse the fields ``AccessKeyId``, ``SecretAccessKey``, ``Token``,
   ``Expiration``, and ``AccountId`` (if present) into credentials and return
   them.

   1. ``AccessKeyId`` and ``SecretAccessKey`` **MUST** be present; fail if
      absent.
   2. ``Token`` and ``Expiration`` are optional; handle gracefully if absent.
   3. ``AccountId`` is optional. If present, it **MUST** be attached to the
      resolved credentials/identity. If absent, credentials **MUST** still be
      returned successfully with account ID set to ``null``/absent.
   4. Parsing **MUST NOT** fail in the presence of unexpected fields in
      otherwise well-formed JSON. In particular, the addition of new fields not
      detailed in this specification should be ignored or otherwise handled
      gracefully.

.. _aws-identity-resolvers-imds-extended-credentials-header:

Extended credentials header
---------------------------

The ``X-amzn-extended: 1`` header signals IMDS to return an enriched credentials
response that includes the ``AccountId`` field. The following rules apply:

- Implementations **MUST** always send this header on the credential GET request
  (step 3 above).
- Implementations **MUST** send the header name as ``X-amzn-extended`` with
  value ``1``. HTTP headers are case-insensitive per RFC 7230, but
  implementations **SHOULD** use this exact casing for consistency.
- Implementations **MUST NOT** send this header on:

  - ``PUT /latest/api/token`` (token retrieval)
  - ``GET /latest/meta-data/iam/security-credentials/`` (profile name discovery)
  - Any other IMDS path

- If IMDS does not recognize the header (old instances, mocks, proxies), it
  returns the standard response without ``AccountId``. This is not an error
  condition.
- There is no configuration option to disable sending this header. It is always
  sent.

.. _aws-identity-resolvers-imds-attaching-account-id-to-credentials:

Attaching account ID to credentials
-----------------------------------

When ``AccountId`` is present in the response, implementations **MUST** attach
it to the resolved credentials identity in the same manner as other credential
providers that supply account ID (e.g., profile credentials, process
credentials, environment variable credentials).

The account ID **MUST** be made available for endpoint resolution via the same
mechanism specified in the :doc:`account ID for endpoint resolution
specification </aws/rules-engine/built-ins>`.

.. _aws-identity-resolvers-imds-pseudocode-implementation:

Pseudocode implementation
=========================

The following snippet is pseudocode for the steps of retrieving credentials
outlined above:

::

   // Internal implementation/state fields
   val imdsClient = ...

   fun resolve() {
       val profileName = imdsClient.get(
           "/latest/meta-data/iam/security-credentials/",
           headers = mapOf("X-aws-ec2-metadata-token" to imdsClient.getToken())
       )

       val json = imdsClient.get(
           "/latest/meta-data/iam/security-credentials/" + profileName,
           headers = mapOf(
               "X-aws-ec2-metadata-token" to imdsClient.getToken(),
               "X-amzn-extended" to "1"
           )
       )

       return parseCredentials(json)
   }

   fun parseCredentials(json) {
       val accessKeyId = json["AccessKeyId"]       // MUST be present
       val secretAccessKey = json["SecretAccessKey"] // MUST be present
       val token = json["Token"]                    // optional
       val expiration = json["Expiration"]          // optional
       val accountId = json["AccountId"]            // optional

       return Credentials(
           accessKeyId = accessKeyId,
           secretAccessKey = secretAccessKey,
           sessionToken = token,
           expiration = expiration,
           accountId = accountId   // null if not present
       )
   }

Thread safety is not shown here but **MUST** be provided in whatever manner is
idiomatic to the client/tool.

.. region-begin: aws-identity-resolvers-imds-configured-imds-endpoint

.. _aws-identity-resolvers-imds-configured-imds-endpoint:

Configured IMDS endpoint
========================

Clients get the endpoint for accessing IMDS from an environment variable. If
customers set the endpoint via environment variable, clients **MUST** connect to
the configured endpoint to access the EC2 instance metadata. If the environment
variable is not set, clients **MUST** continue to connect to the default address
for IMDS.

Clients have different implementations of accessing the EC2 instance metadata.
The way discussed by this specification is via a generic IMDS client. Each
client can have a different implementation, but the way of getting the endpoint
for IMDS **MUST** be the same among clients.

.. _aws-identity-resolvers-imds-configured-imds-endpoint-imds-connect-with-the-configurable-endpoint:

IMDS connect with the configurable endpoint
-------------------------------------------

Customers can configure the endpoint for IMDS via environment variable,
``AWS_EC2_METADATA_SERVICE_ENDPOINT`` . The algorithm for clients to access IMDS
via configured endpoint can be simple as the pseudo code described below.

.. code:: c

   endpoint = GetEnvironmentVariable("AWS_EC2_METADATA_SERVICE_ENDPOINT");
   if endpoint is NULL:
       endpoint = DefaultEndpoint;
   IMDSClientInit(endpoint);

**GetEnvironmentVariable**

Function to get the environment variable from system by the name of it. In this
use case, if the ``AWS_EC2_METADATA_SERVICE_ENDPOINT`` is set, the function will
return the value of that environment variable. If it's not set, the function
will return ``NULL`` .

**DefaultEndpoint**

The hard coded default endpoint. Clients can set it to the link-local IPv4
address, http://169.254.169.254/. In case, the customers haven't set the
endpoint via environment variable, clients can still attempt to connect to the
default address and get the EC2 instance metadata from there.

**IMDSClientInit**

A simplified initialization function for IMDS client to access EC2 instance
metadata, taking the endpoint as an parameter. The function used here only focus
on the endpoint for IMDS client to connect.

.. _aws-identity-resolvers-imds-configured-imds-endpoint-error-classifications:

Error Classifications
---------------------

The configured endpoint from customer can cause several possible error cases.
Clients **SHOULD** handle them properly.

**Invalid endpoint**

If the endpoint form environment variable is an invalid URI. Clients will detect
this kind of failure while making HTTP connections to the endpoint. In this
case, Clients **MUST** inform customers about the invalid endpoint based on the
connection error.

**EC2 instance metadata not correctly allocated**

If the clients successfully connect to the endpoint, but the EC2 instance
metadata is not correctly allocated there. The clients will detect the error
when the response is received. Clients **MUST** consider any response with
non-200 response status code as an error case. In order to inform user about the
error, this specification recommends that clients have information like the
response status code, information about the status code and the full endpoint
plus query and path of the request for customers to find the error and differ
from other possible errors.

.. _aws-identity-resolvers-imds-configured-imds-endpoint-endpoint-configuration:

Endpoint Configuration
----------------------

To configure the endpoint for accessing IMDS via clients, customers will need to
set configuration as below, or clients will still connect to the hard coded
default IPv4 endpoint to access the EC2 instance metadata.

===================================== ======== ===========
Env Var                               Default  Values
===================================== ======== ===========
``AWS_EC2_METADATA_SERVICE_ENDPOINT`` ``NULL`` string type
===================================== ======== ===========

The ``AWS_EC2_METADATA_SERVICE_ENDPOINT`` specifies the endpoint to connect for
getting the EC2 instance metadata. If it's not set, it will stay as ``NULL`` .

.. region-end: aws-identity-resolvers-imds-configured-imds-endpoint

.. region-begin: aws-identity-resolvers-imds-imds-client-behavior

.. _aws-identity-resolvers-imds-imds-client-behavior:

IMDS client behavior
====================

IMDSv2 uses ``PUT`` requests for fetching session tokens. The session token is
used in ``GET`` requests to fetch metadata. The `EC2 IMDS
documentation <https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-instance-metadata.html>`__
describes IMDS.

The IMDS credentials provider specification states which of these rules apply to
the credentials provider.

Clients that have already implemented an IMDS client need to use discretion when
following this section. A requirement defined as a **MUST** can be disregarded
if it is not backwards compatible.

.. _aws-identity-resolvers-imds-imds-client-behavior-client-configuration:

Client Configuration
--------------------

The following client options **MUST** be supported:

- ``retries`` - The number of retry attempts for any failed request, defaulting
  to 3.
- ``endpoint`` - The endpoint of IMDS. The ``endpoint`` option **MUST** take a
  valid URI scheme. If the endpoint does not have a valid URI scheme, client
  creation **MUST** fail and return an error to the customer. Clients that
  already support ``endpoint`` configuration **MUST** not change their parsing
  and validation behavior.

  - If this option is not specified, the client **MAY** check
    ``AWS_EC2_METADATA_SERVICE_ENDPOINT`` environment variable. This is not
    recommended.
  - If ``AWS_EC2_METADATA_SERVICE_ENDPOINT`` environment variable is not
    specified, the client **MAY** check ``ec2_metadata_service_endpoint`` in
    ``~/.aws/config``
  - ``ec2_metadata_service_endpoint`` in ``~/.aws/config`` is not specified,
    default to ``http://169.254.169.254``.

- ``port`` - The port for the endpoint, default to 80.
- ``token_ttl`` - The TTL of the token, defaulting to 21,600 seconds (6 hours,
  the maximum time allowed).

The following client options **SHOULD** be supported:

- ``endpoint_mode`` - The endpoint mode of IMDS. Supported values include
  ``IPv4`` and ``IPv6``. If the ``endpoint_mode`` value is not ``IPv4`` or
  ``IPv6``, the client **SHOULD** fail and raise an error.

  - If this option is not specified, the client **MAY** check
    ``AWS_EC2_METADATA_SERVICE_ENDPOINT_MODE`` environment variable. This is not
    recommended.
  - If ``AWS_EC2_METADATA_SERVICE_ENDPOINT_MODE`` environment variable is not
    specified, the client **MAY** check ``ec2_metadata_service_endpoint_mode``
    in ``~/.aws/config``
  - ``ec2_metadata_service_endpoint_mode`` in ``~/.aws/config`` is not
    specified, default to ``IPv4``.

The following client options **SHOULD** be supported and **MAY** be named
differently:

- ``http_open_timeout`` - The number of seconds to wait for the connection to
  open, defaulting to 1 second.
- ``http_read_timeout`` - The number of seconds for one chunk of data to be
  read, defaulting to 1 second.

.. _aws-identity-resolvers-imds-imds-client-behavior-endpoint-resolution:

Endpoint Resolution
-------------------

If ``endpoint`` is specified, the client **MUST** use the explicitly provided
endpoint.

If ``endpoint_mode`` is supported and ``endpoint`` is unspecified

- If set to ``IPv4``, use ``http://169.254.169.254``
- If set to ``IPv6``, use ``http://[fd00:ec2::254]``

.. _aws-identity-resolvers-imds-imds-client-behavior-fetching-tokens:

Fetching Tokens
---------------

Before sending a request for metadata, the client **MUST** attempt to fetch a
token using a ``PUT`` request if it does not have one or if the token it does
have is expired. A ``PUT`` request **MUST** be made against the configured
endpoint with the ``/latest/api/token`` path. The request **MUST** include the
following headers:

- ``x-aws-ec2-metadata-token-ttl-seconds``, with the value to be the
  ``token_ttl`` seconds.
- ``User-Agent``, with the value to be what is currently used for any other
  service client in the client.

A successful response will have a status code of 200, with the response body
containing the token value and the ``x-aws-ec2-metadata-token-ttl-seconds``
header containing the TTL seconds. The client **MUST** store both the token
value and the TTL seconds value returned from the response.

A ``PUT`` request may respond with ``400 - Missing or Invalid Parameters`` or
``403 - Forbidden``. Errors with 400 or 403 status codes **MUST NOT** be
retried. A 400 status code occurs when the ``PUT`` request is not valid; For
clients that correctly implement the IMDSv2 specification, this error will only
occur if the user provided ``token_ttl`` is not an integer represented as a
string. Clients **MAY** validate ``token_ttl`` as an Integer and convert it to a
string. A 403 status code will be thrown if IMDS was turned off or not allowed
through permissions.

The logic around fetching a token **SHOULD** be thread safe.

**Token expiry**

A client **MAY** manage tokens with a token object. A token object **SHOULD**
take the token's ``value`` and ``ttl`` as initialization parameters. On
initialization, it **SHOULD** store the current time as the ``created_time``. It
**SHOULD** have a method for checking the expiration of the token. A token is
expired if the number of seconds from the current time minus the
``created_time`` is greater than the ``ttl`` value.

.. _aws-identity-resolvers-imds-imds-client-behavior-getting-metadata:

Getting Metadata
----------------

Fetching metadata uses ``GET`` requests. A ``GET`` request **MUST** be made
against the configured endpoint with the ``path`` of the metadata to fetch. The
request **MUST** include the following headers:

- ``x-aws-ec2-metadata-token``, with the value set to the token’s value.
- ``User-Agent``, with the value to be what is currently used for any other
  service client in the client.

A successful response will have a status code of 200, with the response body
containing the metadata. The client **MUST** return this response body to its
caller.

A ``GET`` request may respond with ``401 - Unauthorized`` or
``404 - Not Found``. A 401 status code will be raised if the token has expired.
A 404 status code will be thrown if a path that IMDS does not support has been
provided. A 401 status code error **MUST** be retried and a 404 status code
error **MUST NOT** be retried.

.. _aws-identity-resolvers-imds-imds-client-behavior-retrying:

Retrying
--------

At a minimum, clients **MUST** implement an exponential backoff retry mechanism
for any failed requests, including failed requests for session token retrieval.
A retry attempt **MUST** perform the entire operation of fetching a token, if
needed, and getting metadata again, which means it **MUST** fetch a new session
token if the current session token has expired.

.. region-end: aws-identity-resolvers-imds-imds-client-behavior

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `imds-v22-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/imds-v22-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/imds-v22-tests.schema.json>`__:
  The IMDS credentials provider: the disable setting, credential retrieval with and without an account ID, and the extended credentials header. 3 tests.
* `imds-client-endpoint-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/imds-client-endpoint-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/imds-client-endpoint-tests.schema.json>`__:
  How the IMDS client chooses its endpoint mode and its endpoint from the client configuration, environment variables and the shared configuration file. 11 tests.
