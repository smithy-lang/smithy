========================
Amazon S3 Customizations
========================

Services
========

+--------+-------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                          |
+========+===========================================================================================+
| S3     | `com.amazonaws.s3#AmazonS3 <https://github.com/aws/api-models-aws/tree/main/models/s3>`__ |
+--------+-------------------------------------------------------------------------------------------+

S3 Bucket Addressing
====================

Clients for Amazon S3 SHOULD expose multiple levels of configuration for bucket
addressing: environment, file, client, and operation. Settings for bucket
addressing should be resolved closest to the operation. Most bucket addressing
configuration settings compose together. The following table is a
non-exhaustive list of combinations showing the expected precedence orders for
the :ref:`s3-bucket-virtual-hosting` settings:

.. list-table::
    :header-rows: 1
    :widths: 20 20 20 20 20

    * - Environment
      - File
      - Client
      - Operation
      - Resolved
    * - virtual-host
      - unset
      - unset
      - unset
      - *virtual-host*
    * - path
      - virtual-host
      - unset
      - unset
      - *virtual-host*
    * - unset
      - unset
      - virtual-host
      - path
      - *path*
    * - path
      - virtual-host
      - unset
      - unset
      - *virtual-host*
    * - unset
      - virtual-host
      - path
      - unset
      - *path*

.. _s3-bucket-virtual-hosting:

S3 Bucket Virtual Hosting
-------------------------

A client for Amazon S3 MUST expose the option to use `virtual hosting`_ for
addressing a bucket. Configurations MUST support the default of using virtual
hosting, explicitly configuring virtual hosting, and explicitly configuring the
`path-style requests`_. When set to virtual hosting, clients MUST remove the
bucket name from the request URI and MUST prepend it to the request host. When
set to path-style, clients MUST NOT perform this action and MUST use the
modeled HTTP bindings for the request.

.. list-table::
    :header-rows: 1
    :widths: 20 60 20

    * - Style
      - Host
      - URI
    * - virtual
      - bucketname.s3.us-west-2.amazonaws.com
      - /
    * - path
      - s3.us-west-2.amazonaws.com
      - /bucketname


S3 Dual-Stack Endpoints
-----------------------

A client for Amazon S3 MUST expose the option to use `dual-stack endpoints`_
for addressing a bucket. Configurations MUST default this setting to being
disabled. When enabled, the string literal ".dualstack" is placed after S3's
:ref:`service-endpoint-prefix` of "s3" and before the region in the host for
the request. Clients MUST have the :ref:`s3-bucket-virtual-hosting` setting
resolved to "virtual" to enable this setting.

.. list-table::
    :header-rows: 1
    :widths: 20 80

    * - DualStack Setting
      - Host
    * - Disabled
      - bucketname.s3.us-west-2.amazonaws.com
    * - Enabled
      - bucketname.s3.dualstack.us-west-2.amazonaws.com


S3 Transfer Acceleration Endpoints
----------------------------------

A client for Amazon S3 MUST expose the option to use S3 `transfer acceleration`_
for addressing a bucket. Configurations MUST default this setting to being
disabled. When enabled, the string literal "s3-accelerate" MUST replace the
S3's :ref:`service-endpoint-prefix` of "s3" and MUST remove the resolved region
from the host. Clients MUST have the :ref:`s3-bucket-virtual-hosting` setting
resolved to "virtual" to enable this setting.

.. list-table::
    :header-rows: 1
    :widths: 20 80

    * - Transfer Acceleration Setting
      - Host
    * - Disabled
      - bucketname.s3.us-west-2.amazonaws.com
    * - Enabled
      - bucketname.s3-accelerate.us-west-2.amazonaws.com

*TODO: Add the other bucket addressing customizations and more.*


.. _virtual hosting: https://docs.aws.amazon.com/AmazonS3/latest/dev/VirtualHosting.html
.. _path-style requests: https://docs.aws.amazon.com/AmazonS3/latest/dev/VirtualHosting.html#path-style-access
.. _dual-stack endpoints: https://docs.aws.amazon.com/AmazonS3/latest/dev/dual-stack-endpoints.html
.. _transfer acceleration: https://docs.aws.amazon.com/AmazonS3/latest/dev/transfer-acceleration.html

S3 Traits
=========

``aws.customizations#s3UnwrappedXmlOutput`` trait
-------------------------------------------------

Summary
    Indicates the response body from S3 is not wrapped in the :ref:`aws-restxml-protocol` operation-level XML node.

Trait selector
    ``operation``

Value type
    Annotation trait

Consider the following *abridged* model of S3's ``GetBucketLocation`` operation:

.. code-block:: smithy

    $version: "2"

    use aws.customizations#s3UnwrappedXmlOutput

    @http(uri: "/GetBucketLocation", method: "GET")
    @s3UnwrappedXmlOutput
    operation GetBucketLocation {
        input: GetBucketLocationInput
        output: GetBucketLocationOutput
    }

    @output
    @xmlName("LocationConstraint")
    structure GetBucketLocationOutput {
        LocationConstraint: BucketLocationConstraint
    }

    enum BucketLocationConstraint {
        us_west_2 = "us-west-2"
    }

Since this operation is modeled with ``@s3UnwrappedXmlOutput``,
an Amazon S3 client should expect the response from S3 to be unwrapped as shown below:

.. code-block:: xml

    <LocationConstraint xmlns="http://s3.amazonaws.com/doc/2006-03-01/">us-west-2</LocationConstraint>

Without ``@s3UnwrappedXmlOutput`` on the operation, the response would be expected to be
wrapped with the :ref:`aws-restxml-protocol` operation-level XML node:

.. code-block:: xml

    <LocationConstraint xmlns="http://s3.amazonaws.com/doc/2006-03-01/">
        <LocationConstraint>us-west-2</LocationConstraint>
    </LocationConstraint>

A client for Amazon S3 MUST understand the ``@s3UnwrappedXmlOutput`` trait
in order to properly handle the output for the ``GetBucketLocation`` operation.

.. region-begin: aws-customizations-s3-customizations-s3-errors-in-http-200-replies

Errors in HTTP 200 responses
============================

Customization ID: ``aws.s3.errorIn200``

AWS SDKs MUST add a customization to their S3 client to handle HTTP OK replies
with an error specified in the XML payload. AWS SDKs MUST NOT perform this check
for any other service. A root XML element named ``Error`` replaces a service
modeled payload XML root element. Without this customization, a client treats an
HTTP 200 response as a successful response, as the ``restXml`` protocol does for
every other service.

S3 Operations to apply the customization
----------------------------------------

This customization MUST be applied to all S3 operations with a structured XML
response. The response MUST NOT have a streaming binary payload or event-stream.
In the modeling language, this means all S3 operations with a response that does
not contain a member with an ``@httpPayload`` of either

- ``@streaming blob``,
- ``@streaming union``,
- ``string``.

These are the operations that match the following selector:

::

   // Operations that do not
   operation :not(:test(
       // have output structures
       -[output]-> structure
       // with @httpPayload members
       > member[trait|httpPayload]
       // that target either
       > :is(
           // streaming shapes (raw object data, event streams, etc.)
           [trait|streaming],
           // plain text unstructured information (bucket policies, etc.)
           string)))

Logic for HTTP 200-with-error response handling
-----------------------------------------------

AWS SDKs that receive an HTTP 200 OK response for S3 MUST check to see if the
response contains a root element named ``Error``. If the root XML element in the
200 response is not named ``Error``, the AWS SDK MUST continue regular AWS SDK
response handling and MUST NOT apply the logic described below.

If the ``Code`` child element of the root ``Error`` XML element is either
``SlowDown`` or ``InternalError``, the AWS SDK MUST deserialize this XML element
to the same object that would be used by the AWS SDK for a generic 5XX error
response. The AWS SDK SHOULD handle any other value in the ``Code`` element as
an unknown error.

After deserializing a 200-with-error response to an error object, the AWS SDK
MUST handle such error in a way how the AWS SDK normally handles errors,
including retrying the request where applicable.

The handling MUST NOT be applied to XML replies where an error is modeled as a
part of the reply structure, such as the ``Error`` elements of a
``DeleteResult`` or the asynchronous errors of an S3 Control
``DescribeMultiRegionAccessPointOperation`` result. In those replies ``Error``
is not the root element.

Forward compatibility with model updates
----------------------------------------

If the AWS SDK attempts to deserialize the error element to a code generated S3
error type from the service model, the AWS SDK SHOULD ensure forward
compatibility with future service model updates.

The AWS SDK MUST NOT hard-code the list of operations where this customization
applies, instead the list of operations MUST be generated using the selector
above.

Response parsing runtime safety
-------------------------------

The AWS SDK MUST NOT fail the request and MUST NOT crash if the attempt to parse
the response fails. Instead, a regular response handling MUST continue.
Different programming techniques are RECOMMENDED to be used to avoid
unintentional failures during the response handling, such as:

- use a regular expression to test if the response represents an XML document;
- or check if bytes at the beginning of the response payload resembles an XML
  document;
- use try/catch blocks.

Response parsing security
-------------------------

If an XML library is used, the AWS SDK owner MUST check if the library has any
known issues, such as reported security issues, and MUST take into a
consideration common XML parsing pitfalls, such as but not limited to:

- Xml External Entity (XXE) Processing;
- Jumbo Payloads;
- Schema Poisoning;
- XML Entity Expansion.

Response parsing performance
----------------------------

AWS SDKs SHOULD NOT parse the response twice to implement this customization.

Test cases: ``internal-error-in-200``, ``slow-down-in-200``,
``modeled-error-element-is-not-an-error``,
``streaming-response-is-not-checked``.

.. region-end: aws-customizations-s3-customizations-s3-errors-in-http-200-replies

.. region-begin: aws-customizations-s3-customizations-s3-express-one-zone

S3 Express One Zone
===================

Customization ID: ``aws.s3.express``

S3 Express buckets are zonal, and their bucket names follow a format that the S3
endpoint rule set uses to route requests to S3 Express. S3 Express operations
are split into Control (CreateBucket, etc...) and Data (Object operations, like
Get/PutObject) planes, with different endpoints. Data plane operations use an S3
Express specific auth scheme, ``sigv4-s3express``, which establishes bucket
level sessions and reuses those session credentials for subsequent calls. Both
planes use CRC32 for S3 Express calls whenever AWS SDKs compute MD5 for S3. The
S3 Control service has no S3 Express specific customizations.

To support S3 Express, an AWS SDK:

1. Integrates with the S3 Express endpoint rules ('Endpoint rule set
   integration' section)
2. Overrides checksum defaults ('Checksum defaults' section)
3. (Data Plane Only) Executes requests against S3 Express endpoints using a
   custom auth flow ('Session auth' and following sections)

Without this customization, a client sends S3 Express requests with the checksum
defaults of S3, and signs them with the configured SigV4 credentials.

Endpoint rule set integration
-----------------------------

S3 Express requires customers to create buckets using a specific naming format.
The AWS SDK routes requests to either regular s3 or to S3 Express based on that
naming, through the S3 endpoint rule set. From the AWS SDK perspective, the rule
set provides the following information:

- endpoint - endpoint to route to, either control or data S3 Express endpoint if
  its S3 Express request or regular s3 endpoint if its not a S3 Express request
- backend (top level field in endpoint properties) - value of S3Express
  indicates that S3 Express customizations should be applied as described in
  following sections. Note: This field is specified for S3 Express and is not
  present for any other type of bucket.
- auth scheme name - sigv4-s3express is used for S3 Express. Note: value can be
  sigv4 for S3 Express in cases where session auth is disabled and should be
  treated as regular SigV4 auth.

The AWS SDK should perform endpoint resolution early enough in the request chain
that request defaults for flexible checksums can be modified, check the above
mentioned properties from endpoint resolution and perform additional steps as
described below if necessary.

Checksum defaults
-----------------

S3 Express does not support all S3 features, for example MD5 checksums and
Object Tagging.

For unsupported features, the service throws an unsupported exception and AWS
SDKs MUST NOT be aware which features S3 Express does or does not support.
However, there are cases where S3 Express changes the default behavior used by
the AWS SDK on purpose, which requires the AWS SDK to use a different default.
Those cases are listed below. To make a determination whether the AWS SDK should
use a different value, the AWS SDK must check the backend field in the resolved
endpoint properties and if it equals to S3Express then the following
customizations apply.

For checksums, there are 2 cases for regular s3 where AWS SDKs automatically
compute MD5 checksum if one is not provided by the user either through
contentMD5 field or through usage of flexible checksums:

- Operations that have httpRequestChecksum required field set to true in the
  model
- AWS SDK specific customizations for operations like PutObject/UploadPart

For S3 Express AWS SDKs MUST automatically compute CRC32 for any operation where
AWS SDKs compute MD5 for regular S3 (i.e. cases noted above), with the exception
of UploadPart operation, which should not compute any checksum by default for S3
Express. For any AWS SDKs that have customizations that use separate field to
compute checksum for some Operations (ex. computeChecksum field for PutObject),
AWS SDKs must switch to computing CRC32 for S3 Express when that field is set
unless the field name explicitly mentions MD5.

Test cases: the ``s3-express-checksum-defaults`` suite.

Session auth
------------

S3 Express auth is an opt out feature. S3 model defines contextParameter
DisableS3ExpressSessionAuth that controls whether session auth is disabled. The
AWS SDK MUST support the ability for the customer to override
DisableS3ExpressSessionAuth parameter via the
AWS_S3_DISABLE_EXPRESS_SESSION_AUTH environment variable,
s3_disable_express_session_auth shared config file option or through
disableS3ExpressSessionAuth in s3 options on the client. Flag is boolean with
only acceptable values of true and false, with any other value resulting in an
error. Default value is false, and overrides should be considered in the
following order of precedence starting with highest: s3 options, env variable,
shared config variable. The AWS SDKs MUST pass this parameter to Endpoint
Resolver and let resolver figure out which auth scheme should be used.

To support S3 Express auth AWS SDKs MUST support the following changes to the
client. S3 Express auth departs from the typical AWS SDK auth flow of signing
the request using a configured credential provider. Instead, it requires AWS
SDKs to use configured credentials to perform an additional operation to obtain
a bucket-specific, but cacheable, set of credentials, called an
S3ExpressIdentity. Note: that for AWS SDKs that support request level credential
override, request level credentials MUST be used to derive S3 Express Session
credentials in the same way as client level credentials.

S3ExpressIdentity can be defined as follows

::

   interface S3ExpressIdentity {
       String accessKeyId();
       String secretAccessKey();
       String sessionToken();
       Date expiration();
   }

An S3ExpressIdentityProvider interface retrieves an S3ExpressIdentity by using
the configured credentials, similar to the following Java example.

::

   interface S3ExpressIdentityProvider {
       CompletableFuture<S3ExpressIdentity> getS3ExpressIdentity(
                                               AwsCredentials awsIdentity,
                                               PropertyBag identityProperties);
   }

AWS SDKs can implement either the interfaces described above or the identity
interfaces of the `identity and auth client
guidance <https://smithy.io/2.0/guides/client-guidance/identity-auth.html>`__.

AWS SDKs that already provide a way to override credential providers MUST
support user overriding the default implementation of S3ExpressIdentityProvider.
Since S3ExpressIdentityProvider is its own entity, override for it MUST be a
separate configuration option, but AWS SDKs are free to choose preferred way to
implement it that align with existing overrides. AWS SDKs that do not support
credential provider override, MAY support override for
S3ExpressIdentityProvider. Override behavior should be similar to how AWS SDKs
override credential providers at the client construction.

If the feature is enabled and the user didn’t override the provider
implementation, the client must construct a default implementation (described in
“Default S3 Express Identity Provider” section below) at init time. Clients MUST
also implement S3 Express signing flow as specified in following sections, but
its up to AWS SDKs whether to introduce separate signer type or to use existing
signers.

At high level, S3 Express auth flow is as follows:

- Endpoint rules can be used determine whether auth type is S3 Express or
  another type.
- If auth type is S3 Express, then the AWS SDK MUST call S3 Express Identity
  Provider to obtain S3 Express identity for this request.
- S3 Express Identity must be passed to S3 Express signer.

Note: the S3 Express identity provider is specific to s3 only and should not be
used for any other services.

Test cases: the ``s3-express-signing`` suite.

CreateSession API
-----------------

S3 Express Data Plane provides a CreateSession API. This is a public API and
uses SigV4 auth. Primary usecase is for AWS SDKs to call it internally, but
customers can also call it themselves and implement their own credentials
caching.

The API returns the following fields

- AccessKeyId/SecretAccessKey - SigV4 credentials.
- SessionToken - S3 Express session token. Value is opaque to clients and client
  must not try to interpret it in any way.
- Expiration - when will the credentials expire.

Even through CreateSession is a Data plane API, it does not require any special
handling from AWS SDKs other than generating a S3 Express-specific endpoint
based on the bucket name.

Default S3 Express Identity Provider
------------------------------------

Prior to making the request, the client must call CreateSession API on S3
Express data plane, which returns credentials that can be used for all other S3
Express data plane calls. The default S3 Express Identity provider must
implement a caching mechanism for S3 Express identities as specified in “S3
Express identity caching and refreshing“ section below for Identities retrieved
from CreateSession.

S3 Express Signer
-----------------

S3 Express Signer is basically an S3 SigV4 signer (Note: S3 Express inherited
all existing S3 modifications to regular SigV4 signer) with a twist that an
additional header MUST be added to the request prior to signing it with SigV4
credentials in the S3ExpressIdentity. The signer must first add sessionToken as
``x-amz-s3session-token`` header to the request. Then the Request must be signed
with SigV4 using access key and secret key from S3 Express Identity. Note: S3
Express SessionToken is different from STS SessionToken and
``X-Amz-Security-Token`` MUST NOT be set for S3 Express requests when S3 Express
Session Credentials are used.

Note: while S3 Express is a zonal service, signing MUST rely on the region
specified during construction of the client. S3 Express does not support any
redirect features of regular S3, and the AWS SDK SHOULD NOT support S3 Express
sending redirect.

S3 Express identity caching and refreshing
------------------------------------------

The default S3 Express Identity Provider implementation MUST cache the S3
Express identity. AWS SDKs should also provide ability to refresh those
identities asynchronously, unless there are technical limitations in doing that,
in which case the AWS SDK can fallback to a sync refresh. Approach is similar to
STS credential refresh in the background but is complicated by credentials being
bucket or access point specific.

Exact details on how to structure cache is left up to each AWS SDK to decide.
However, AWS SDKs MUST include the following info in the cache key in some way -
bucket name, access key id and secret key of the credentials used to obtain S3
Express identity. Bucket name must be included since S3 Express identity is tied
to each bucket. And access key id and secret key from credentials used to obtain
S3 Express session must be included to prevent possibility of confused deputy
attack vector on the cache. Note: confused deputy attack vector is only possible
for AWS SDKs that support request level credential override and AWS SDKs that do
not support that may skip including credential info as part of the key.
Recommended format for the cache key is
``sha256hmac(random_key, access_key_id + secret_key) + bucket_name``, where
random_key is random 64 bytes generated during cache construction.

AWS SDKs cache MUST provide a way to refresh identity, either async (preferred)
or sync. Expiration for identity is specified in output of the create session
call. Default cache implementations MUST provide an automated way to remove
expired credentials from cache - for AWS SDKs that support background refresh
this can be achieved by removing credentials from cache if it has not been used
since last refresh and for AWS SDKs that do not support that alternative is to
prune the cache at predetermined intervals (ex. when another credential is
pulled from cache). Outside of those requirements, AWS SDKs are free to reuse
existing cache implementations.

Recommended cache approach is to use an LRU cache with max size and with
eviction policy for identities that have not been used since the last refresh.
First use of a bucket or an access point adds the identity to the cache.
Identities can be evicted when max size is reached and another access point is
used, or, when a particular Identity was not used since last refresh. Max size
of a cache SHOULD be a fairly high number - 100 max size covers the majority of
S3 Express use cases.

For cases where customer is actively switching between regular and S3 Express
buckets, AWS SDKs must continue to refresh credentials in the background (if
supported), and the only way for credentials to leave the cache is through time
based eviction. Recommended approach for time based eviction is to evict expired
credential if it has not been accessed, since last refresh. To keep track of
credential access AWS SDKs may use a per credential flag that gets set when
credential is refreshed and unset when it is accessed (eviction process can then
remove any expired credentials with the flag set instead of refreshing them).

AWS SDKs should not expose any options to control cache behavior. Customers are
able to modify default caching mechanism either by disabling S3 Express flow
altogether or by providing custom S3 Express Identity Provider implementation.

Presigned URLs
--------------

Presigned URLs follow existing presigned URL rules.

AWS SDKs MUST evaluate endpoint rules and use resolved endpoint and auth scheme.
If resolved auth scheme is S3 Express then S3 Express Identity Credentials MUST
be used and otherwise normal presigned URL generation flow is used. AccessKey
and SecretKey from S3 Express Identity are used for signing and SessionToken is
passed as a separate header (serialized to a query param as
X-Amz-S3session-Token) as specified in Signing section. AWS SDKs MUST support S3
Express for all presigned url APIs in each AWS SDK, and S3 Express fails service
side if particular API is not supported.

Note: Similar to other ephemeral credentials, presigned url expiry is min of
user provided expiry value and credential expiry. AWS SDKs should follow same
policy when retrieving S3 Express session credentials for generating presigned
urls as for when generating normal requests. In practice that means that
presigned URLs generated using S3 Express session credentials have expiry
between lower value at which credentials should be refreshed and max credentials
lifetime (likely range of around 1 to 5 min).

Test cases: the ``s3-express-presigned-urls`` suite.

.. region-end: aws-customizations-s3-customizations-s3-express-one-zone

.. region-begin: aws-customizations-s3-customizations-service-customizations-backfill

Bucket path stripping
=====================

Customization ID: ``aws.s3.bucketPathStripping``

S3 models ``Bucket`` as an ``@httpLabel`` in the path of most of its operations,
and also binds it to the ``Bucket`` endpoint parameter with ``@contextParam``.
When ``Bucket`` is set, every endpoint that the S3 endpoint rule set returns
already places the bucket: in the host
(``https://mybucket.s3.us-west-2.amazonaws.com``), in the endpoint path for
path-style addressing (``https://s3.us-west-2.amazonaws.com/mybucket``), or in a
host derived from an access point or Outposts ARN.

A client that resolves S3 endpoints with the S3 endpoint rule set **MUST**
remove the ``{Bucket}`` label from the ``uri`` of an operation's ``@http`` trait
when all of the following hold:

- The input ``Bucket`` member has both ``@httpLabel`` and ``@contextParam``.
- ``{Bucket}`` is the first segment of the ``uri``.

The leftover ``/`` is removed as follows:

- ``/{Bucket}`` becomes ``/``.
- ``/{Bucket}/etc`` becomes ``/etc``.
- ``/{Bucket}?query`` becomes ``/?query``.

The client **MUST** still treat ``Bucket`` as a required input member, and
**MUST** still bind it to the ``Bucket`` endpoint parameter. The decision
depends only on the model, not on the resolved endpoint.

The client joins the request path to the path of the resolved endpoint. A
request path of ``/`` adds nothing to the endpoint path
(``https://s3.us-west-2.amazonaws.com/mybucket`` stays ``/mybucket``), and any
other request path is joined with one ``/`` (``/mybucket`` and ``/key`` give
``/mybucket/key``).

If a client sends an S3 request to an endpoint that it did not resolve with the
rule set, it **MUST NOT** remove the label.

Without this customization, the bucket is in the path as well as in the
endpoint: ``PutObject`` to bucket ``photos`` with key ``a.jpg`` sends
``PUT /photos/a.jpg`` to ``photos.s3.us-west-2.amazonaws.com``, which writes the
key ``photos/a.jpg``.

Protocol tests: ``S3DefaultAddressing``, ``S3VirtualHostAddressing``,
``S3PathAddressing``, ``S3VirtualHostDualstackAddressing``,
``S3VirtualHostAccelerateAddressing``,
``S3VirtualHostDualstackAccelerateAddressing``,
``S3OperationAddressingPreferred``, ``S3EscapePathObjectKeyInUriLabel``. Test
cases: ``s3-bucket-path-stripping`` suite.

Region redirects
================

Customization ID: ``aws.s3.regionRedirect``

When a request for a bucket goes to a Region other than the bucket's, S3 rejects
it with a 301 ``PermanentRedirect``, or a 400 error such as
``AuthorizationHeaderMalformed``, and names the bucket's Region in the
``x-amz-bucket-region`` header.

A client **MAY** retry such a request in the bucket's Region. A client that does
**SHOULD** do it only when the caller enables it in the client configuration,
because the request is then signed for, and sent to, a Region that the caller
did not configure. When it is enabled:

- The client **MUST** treat a response as a region redirect when the ``Bucket``
  is not an ARN, the endpoint is not an S3 Express endpoint (an endpoint whose
  ``backend`` property is ``S3Express``), and one of these holds:

  - The status is 301.
  - The status is 307 and the response has an ``x-amz-bucket-region`` header.
  - The status is 400, the error code is ``AuthorizationHeaderMalformed`` or
    ``IllegalLocationConstraintException``, and the response names a Region in
    the ``x-amz-bucket-region`` header or the ``Region`` element of the error.
  - The request is a ``HeadObject`` or ``HeadBucket`` request and the status is
    400. A response to a ``HEAD`` request has no body, so it has no error code.
    ``HeadBucket`` responses carry ``x-amz-bucket-region``; ``HeadObject``
    responses do not.

- The bucket's Region is the value of the ``x-amz-bucket-region`` header, or
  else of the ``Region`` element of the error. If the response has neither, the
  client **MAY** send ``HeadBucket`` for the bucket in the Region that the
  client is configured with, and take the Region from the
  ``x-amz-bucket-region`` header of its response, whether that response is a
  success or an error. If the Region is still unknown, the client **MUST**
  return the original error.
- The client **MUST** resolve the endpoint again with the ``Region`` parameter
  set to the bucket's Region and ``UseGlobalEndpoint`` set to ``false``, sign
  the request again, and send it once more. If that request also fails with a
  region redirect, the client **MUST** return that error.
- The client **MUST NOT** follow the ``Location`` header of the response without
  signing the request again.
- The client **SHOULD** remember the Region of each bucket that it has been
  redirected for, and send later requests for that bucket to that Region. When a
  later redirect names a different Region, the client **MUST** replace the
  remembered Region.
- The client **SHOULD** record the user agent feature ID ``S3_REGION_REDIRECT``
  (``Ah``) on the request that it sends to the bucket's Region.

Without this customization, the client returns the 301 or 400 response as an
error.

Test cases: ``s3-region-redirect`` suite.

Expect: 100-continue
====================

Customization ID: ``aws.s3.expectContinue``

A client **SHOULD** send the header ``Expect: 100-continue`` on ``PutObject``
and ``UploadPart`` requests whose payload length is unknown, or at least
2,097,152 bytes (2 MiB). The length compared is the length of the payload before
any ``aws-chunked`` encoding (the ``x-amz-decoded-content-length`` value when
that encoding is used).

- The client **MUST NOT** send the header when the payload is known to be empty.
- The client **MUST NOT** include the ``Expect`` header in the SigV4 signature.
- The client **SHOULD** let the caller change the threshold and turn the header
  off.
- An HTTP client that cannot wait for a ``100 Continue`` response **MAY** omit
  the header.

The header lets S3 reject a request, for example with a redirect or an
authorization error, before the client sends the payload. Without this
customization, no ``Expect`` header is sent, and the client sends the whole
payload before it reads the response.

Test cases: ``s3-expect-continue`` suite.

Payload hash header
===================

Customization ID: ``aws.s3.contentSha256Header``

S3 requires the ``x-amz-content-sha256`` header on every request that is
authenticated with an ``Authorization`` header, and rejects a request without
it:

.. code:: xml

   <Error><Code>InvalidRequest</Code><Message>Missing required header for this request: x-amz-content-sha256</Message>...</Error>

When a client signs an S3 request with SigV4 or SigV4a in the ``Authorization``
header, it **MUST** set ``x-amz-content-sha256`` to the payload hash that it
uses in the canonical request, and **MUST** include the header in the signed
headers. The value is the lowercase hexadecimal SHA-256 of the payload (of the
empty string when there is no payload), ``UNSIGNED-PAYLOAD``, or a streaming
value of data streaming or of SigV4a:
``STREAMING-AWS4-HMAC-SHA256-PAYLOAD[-TRAILER]``,
``STREAMING-AWS4-ECDSA-P256-SHA256-PAYLOAD[-TRAILER]`` or
``STREAMING-UNSIGNED-PAYLOAD-TRAILER``. This applies to every S3 operation,
including those without a payload, such as ``ListObjectsV2``.

The :doc:`S3 Control
customizations </aws/customizations/s3control-customizations>` state
the same rule for S3 Control. Without this customization, a generic SigV4 signer
does not send the header, and S3 returns 400.

Test cases: ``s3-content-sha256-header`` suite.

Canonical URI
=============

Customization ID: ``aws.s3.disableNormalizePath``

S3 signs the path as the client sends it. When a client builds the canonical URI
of a SigV4 or SigV4a signature for S3, it **MUST NOT** normalize the path: it
keeps ``.`` and ``..`` segments, repeated ``/`` and the leading ``/`` of an
object key. The canonical URI is the request path encoded once, as the auth
schemes of the S3 rule set specify with ``disableDoubleEncoding``. The rule set
does not set ``disableNormalizePath``, so a client that takes signing properties
only from the rule set normalizes the path unless it implements this
customization.

For example, ``GetObject`` for the key ``x/../y`` sends ``GET /x/../y``. A
signature over ``/x/../y`` is accepted; a signature over ``/y`` gets
``403 SignatureDoesNotMatch``. The same holds for the key ``/lead``, sent as
``//lead``, and for ``a//b``.

Without this customization, every request for a key with a dot segment or a
repeated ``/`` fails with ``SignatureDoesNotMatch``.

Test cases: ``s3-disable-normalize-path`` suite.

Object key paths
================

Customization ID: ``aws.s3.keyPathPreservation``

The ``Key`` member of S3 operations is a greedy label (``{Key+}``). A client
**MUST** send it as given: it percent-encodes each segment and keeps ``/``, and
it **MUST NOT** remove ``.`` or ``..`` segments, collapse repeated ``/``, or
remove a leading ``/``. With ``aws.s3.bucketPathStripping``, the key ``/a``
gives the path ``//a``. A client whose HTTP stack or URI type resolves dot
segments **MUST** bypass it for S3 requests.

Protocol tests: ``S3EscapeObjectKeyInUriLabel``,
``S3EscapePathObjectKeyInUriLabel``, ``S3PreservesLeadingDotSegmentInUriLabel``,
``S3PreservesEmbeddedDotSegmentInUriLabel``.

Unsigned streaming payloads
===========================

Customization ID: ``aws.s3.unsignedStreamingPayload``

S3 accepts ``UNSIGNED-PAYLOAD``, and ``STREAMING-UNSIGNED-PAYLOAD-TRAILER`` with
``aws-chunked`` encoding, on every operation when the request is sent over TLS,
although the model marks only ``WriteGetObjectResponse`` with
``@unsignedPayload``.

- For ``PutObject`` and ``UploadPart`` sent over HTTPS, a client **SHOULD** use
  an unsigned payload, so that it does not read the payload twice to sign it.
  When it also sends a trailing checksum, the payload hash is
  ``STREAMING-UNSIGNED-PAYLOAD-TRAILER``.
- Over plain HTTP, a client **MUST** sign the payload of ``PutObject`` and
  ``UploadPart``: the SHA-256 of the payload, or
  ``STREAMING-AWS4-HMAC-SHA256-PAYLOAD[-TRAILER]`` with ``aws-chunked``.
- Other operations sign their payload as their model and the data streaming
  rules say.
- A client **SHOULD** let the caller turn payload signing on for HTTPS requests.

Without this customization, a client signs the hash of the whole payload, which
needs a payload that it can read twice or buffer.

Test cases: ``s3-unsigned-streaming-payload`` suite.

aws-chunked opt-out
===================

Customization ID: ``aws.s3.awsChunkedOptOut``

Some S3-compatible stores reject ``aws-chunked`` encoding. A client **SHOULD**
provide an option that turns off ``aws-chunked`` encoding for S3 requests. When
it is off, the client **MUST NOT** use ``aws-chunked`` or a trailing checksum.
It sends a request checksum, when :doc:`Flexible
Checksums </aws/aws-core>` calls for one, as a header that it
computes before it sends the request. If it cannot read the payload before
sending it, it sends no default checksum, and it fails the operation with a
client-side error when the caller chose a checksum algorithm. By default,
``aws-chunked`` stays on.

Test cases: ``s3-aws-chunked-opt-out`` suite.

Payload length
==============

Customization ID: ``aws.s3.requiresLength``

``PutObject`` and ``UploadPart`` bind their payload to
``com.amazonaws.s3#StreamingBlob``, which has ``@streaming`` but not
``@requiresLength``. S3 needs the length of an object before it accepts it, and
rejects ``Transfer-Encoding: chunked``:

.. code:: xml

   <Error><Code>NotImplemented</Code><Message>A header you provided implies functionality that is not implemented</Message><Header>Transfer-Encoding</Header>...</Error>

Without ``aws-chunked`` encoding, a client **MUST** send these operations with a
``Content-Length`` header and **MUST NOT** use ``Transfer-Encoding: chunked``.
With ``aws-chunked`` encoding, it **MUST** send an
``x-amz-decoded-content-length`` header with the length of the payload before
encoding, taken from the ``ContentLength`` member when the caller sets it; its
other framing headers follow the data streaming rules. When it cannot determine
the length of the payload before it sends the request, it **MUST** fail the
operation with a client-side error, as the :doc:`streaming request payload
rules </spec/streaming>` specify. A client **MAY** apply
``@requiresLength`` to the ``StreamingBlob`` shape of these operations when it
loads the model.

Without this customization, a client streams a payload of unknown length with
``Transfer-Encoding: chunked``, and S3 returns 501.

Test cases: ``s3-requires-length`` suite.

Errors without a body
=====================

Customization IDs: ``aws.s3.headNotFound`` and ``aws.s3.headClockSkew``, defined
below.

S3 answers ``HEAD`` requests with no body, so an error response to
``HeadObject`` or ``HeadBucket`` has no error code.

Customization ID: ``aws.s3.headNotFound``

When an S3 error response to any operation has status 404 and no body, a client
**MUST** use the error code ``NotFound``, and so deserialize it as the modeled
``com.amazonaws.s3#NotFound`` error of ``HeadObject`` and ``HeadBucket``.
``NotFound`` has no ``@httpError`` trait, and the ``restXml`` rules find no code
in an empty body. For an empty-bodied error with another status, a client
**SHOULD** use the standard reason phrase of the status code (`RFC 9110 §
15 <https://www.rfc-editor.org/rfc/rfc9110#section-15>`__) with spaces removed
as the code, such as ``Forbidden`` for 403 or ``MovedPermanently`` for 301, and
**MAY** use the reason phrase as the message. The :doc:`error unmarshalling
rules </aws/protocols/aws-restjson1-protocol>` say only that the
client infers the error from the status.

The ``ObjectExists`` and ``BucketExists`` waiters depend on this customization:
they match the ``NotFound`` error. Without it, a missing object is an unknown
error.

Customization ID: ``aws.s3.headClockSkew``

S3 answers a ``HEAD`` request whose signing time is skewed with a body-less 403.
A client **SHOULD** treat an S3 ``HEAD`` error response with status 403 and no
body as a possible clock skew error, whatever code it gives the error under
``aws.s3.headNotFound``, under the :doc:`clock skew
correction </aws/client-customizations/clock-skew>` rules: it
corrects the clock offset from the ``Date`` header of the response, and retries
only when that header shows a skew above the threshold of those rules. Without
this customization, the clock skew rules match error codes only, and a skewed
client's ``HEAD`` requests keep failing with 403.

Test cases: ``s3-errors-without-body`` suite.

Request IDs
===========

Customization ID: ``aws.s3.extendedRequestId``

S3 returns its request ID in the ``x-amz-request-id`` header, not
``x-amzn-RequestId``, and a second ID, the host ID, in ``x-amz-id-2``. Error
bodies repeat them as ``RequestId`` and ``HostId``. A client **MUST** read the
request ID of an S3 response from ``x-amz-request-id``, and **SHOULD** expose
the value of ``x-amz-id-2`` to the caller, as the extended request ID or host
ID, on successful responses and on errors. AWS Support needs both to trace a
request. Without this customization, a client reads no request ID from S3
responses.

Test cases: ``s3-request-ids`` suite.

Paginators that end on IsTruncated
==================================

Customization ID: ``aws.s3.isTruncatedPagination``

S3 returns ``NextPartNumberMarker`` in the last page of ``ListParts``, so the
output token alone does not end the pagination that the ``@paginated`` trait
describes.

For an S3 operation that has ``@paginated`` and whose output has an
``IsTruncated`` member (``ListParts`` and ``ListObjectsV2``), a paginator
**MUST** stop when ``IsTruncated`` is ``false`` or absent, whatever the output
token. When ``IsTruncated`` is ``true``, it continues with the output token as
the ``@paginated`` trait specifies, and stops if the output has no output token.
Without this customization, a ``ListParts`` paginator sends one more request
after the last page.

Test cases: ``s3-is-truncated-pagination`` suite.

CreateBucket location constraint
================================

Customization ID: ``aws.s3.createBucketLocationConstraint``

``CreateBucket`` creates the bucket in the Region named by
``CreateBucketConfiguration.LocationConstraint``, and in us-east-1 when there is
none. A request to a Region other than us-east-1 without a constraint fails with
``IllegalLocationConstraintException``.

When the caller has set neither ``CreateBucketConfiguration.LocationConstraint``
nor ``CreateBucketConfiguration.Location``, and the client's Region is not
``us-east-1`` or ``aws-global``, a client **SHOULD** set ``LocationConstraint``
to the client's Region. It **MUST NOT** set a constraint in us-east-1, and
**MUST NOT** change a constraint that the caller set.

Test cases: ``s3-create-bucket-location-constraint`` suite.

SSE-C key MD5
=============

Customization ID: ``aws.s3.sseCustomerKey``

With server-side encryption with customer-provided keys (SSE-C), the
``x-amz-server-side-encryption-customer-key`` header holds the base64 of the
256-bit key, and ``x-amz-server-side-encryption-customer-key-MD5`` the base64 of
the MD5 of the key bytes. S3 rejects a request whose MD5 header is missing or
wrong.

When the caller sets ``SSECustomerKey`` and not ``SSECustomerKeyMD5``, a client
**SHOULD** set ``SSECustomerKeyMD5`` to the base64 of the MD5 of the key bytes,
the base64-decoded value of ``SSECustomerKey``. The same applies to
``CopySourceSSECustomerKey`` and ``CopySourceSSECustomerKeyMD5``. A client
**MAY** accept the raw key bytes from the caller, through a separate input or by
treating a value that is not the base64 of 32 bytes as raw bytes, and
base64-encode them. It **MUST NOT** encode a value that is the base64 of 32
bytes. A client **MUST NOT** change an MD5 value that the caller set.

Test cases: ``s3-sse-customer-key`` suite.

Copy source
===========

Customization ID: ``aws.s3.copySource``

``CopyObject`` and ``UploadPartCopy`` name the source object in the
``x-amz-copy-source`` header, as ``{bucket}/{key}`` with an optional
``?versionId={versionId}``. The key is percent-encoded; an unencoded ``+`` or
``%`` makes S3 copy a different object. For an access point, the bucket is the
access point ARN, followed by ``/object/`` and the key.

A client **MAY** provide input members for the source bucket, key and version
ID. If it does, it **MUST** build the header from them: the key percent-encoded
as in an ``@httpLabel`` greedy label (keeping ``/``), the version ID as a
``versionId`` query parameter percent-encoded as an ``@httpQuery`` value, and
``/object/`` between an access point ARN and the key. It **MUST** reject a
request that sets both ``CopySource`` and a separate source member. A client
**MUST NOT** encode the value of the modeled ``CopySource`` member, which the
caller encodes.

Test cases: ``s3-copy-source`` suite.

Content encoding of responses
=============================

Customization ID: ``aws.s3.acceptEncodingIdentity``

S3 returns an object with the ``Content-Encoding`` it was stored with, such as
``gzip``. Its checksums and ``Content-Length`` describe the stored bytes. A
client **MUST NOT** decode the content of an S3 response before it returns it to
the caller or validates its checksum. A client whose HTTP stack asks for and
decodes compressed responses by itself **SHOULD** send
``Accept-Encoding: identity`` on S3 requests. Without this customization, an
HTTP stack that decodes ``gzip`` by itself returns bytes that fail checksum
validation.

Test cases: ``s3-accept-encoding-identity`` suite.

Truncated response bodies
=========================

Customization ID: ``aws.s3.truncatedBody``

When the body of a successful S3 response to a request other than ``HEAD`` ends
before the number of bytes in its ``Content-Length`` header, a client **SHOULD**
fail the operation, or the caller's read of its streaming body, with a
client-side error instead of returning the shorter body. It **MAY** retry.
Without this customization, a connection that closes during the body of
``GetObject`` can return a shorter object as if it were complete, unless a
checksum is validated.

Test cases: ``s3-truncated-body`` suite.

URL encoding of list responses
==============================

Customization ID: ``aws.s3.listUrlEncoding``

``ListObjects``, ``ListObjectsV2``, ``ListObjectVersions`` and
``ListMultipartUploads`` take an ``EncodingType`` member. With ``url``, S3
URL-encodes the keys and prefixes in the response, so that a key with a
character that XML 1.0 cannot represent can be returned.

When the caller has not set ``EncodingType``, a client **MAY** send
``encoding-type=url``. If it does, it **MUST** URL-decode the following output
members before it returns them, by percent-decoding: ``Delimiter``, ``Marker``,
``NextMarker``, ``Prefix``, ``StartAfter``, ``KeyMarker``, ``NextKeyMarker``,
every ``Key``, and every ``CommonPrefixes[].Prefix``. It **MUST NOT** decode
other output members, such as ``NextContinuationToken``, ``VersionIdMarker`` and
``UploadIdMarker``, and **MUST NOT** decode any member when the caller set
``EncodingType``.

Test cases: ``s3-list-url-encoding`` suite.

GetBucketLocation values
========================

Customization ID: ``aws.s3.getBucketLocationRegion``

``GetBucketLocation`` returns an empty ``LocationConstraint`` for a bucket in
us-east-1, and ``EU`` for some buckets in eu-west-1. A client **MAY** return
``us-east-1`` for an empty value and ``eu-west-1`` for ``EU``. A client **MAY**
send ``GetBucketLocation`` with path-style addressing to the endpoint of the
client's Region, because the caller usually does not know the bucket's Region.

Test cases: ``s3-get-bucket-location-region`` suite.

.. region-end: aws-customizations-s3-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `s3-error-in-200-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-error-in-200-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-error-in-200-tests.schema.json>`__:
  Which S3 responses whose body contains an Error element are errors. 4 tests.
* `s3-express-checksum-defaults-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-express-checksum-defaults-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-express-checksum-defaults-tests.schema.json>`__:
  The default checksum of a request to an S3 Express bucket, compared with a request to a regular S3 bucket, when the user does not specify a checksum through the Content-MD5 header or flexible checksums. 12 tests.
* `s3-express-presigned-urls-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-express-presigned-urls-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-express-presigned-urls-tests.schema.json>`__:
  The endpoint and the query parameters of presigned URLs for S3 Express buckets. 2 tests.
* `s3-express-signing-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-express-signing-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-express-signing-tests.schema.json>`__:
  The endpoint and the session header of signed S3 data plane requests. 4 tests.
* `s3-accept-encoding-identity-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-accept-encoding-identity-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-accept-encoding-identity-tests.schema.json>`__:
  S3 responses for objects stored with Content-Encoding gzip: the client returns and validates the stored bytes, and a client whose HTTP stack decodes responses sends Accept-Encoding identity. 8 tests.
* `s3-aws-chunked-opt-out-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-aws-chunked-opt-out-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-aws-chunked-opt-out-tests.schema.json>`__:
  S3 PutObject and UploadPart requests with aws-chunked encoding on, its default, and off, and where their request checksums go. 10 tests.
* `s3-bucket-path-stripping-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-bucket-path-stripping-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-bucket-path-stripping-tests.schema.json>`__:
  Request URLs of S3 operations whose Bucket the endpoint rule set places. 5 tests.
* `s3-content-sha256-header-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-content-sha256-header-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-content-sha256-header-tests.schema.json>`__:
  The x-amz-content-sha256 header of S3 requests signed with SigV4 or SigV4a in the Authorization header, and the payload hash of their canonical request. 12 tests.
* `s3-copy-source-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-copy-source-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-copy-source-tests.schema.json>`__:
  The x-amz-copy-source header that CopyObject and UploadPartCopy send, from the modeled CopySource member and from separate source members. 12 tests.
* `s3-create-bucket-location-constraint-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-create-bucket-location-constraint-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-create-bucket-location-constraint-tests.schema.json>`__:
  The location constraint a client sets on CreateBucket requests, by client Region and caller input. 10 tests.
* `s3-disable-normalize-path-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-disable-normalize-path-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-disable-normalize-path-tests.schema.json>`__:
  Canonical URIs of S3 SigV4 and SigV4a signatures for object keys with dot segments, repeated slashes, leading slashes and percent-encoded characters. 12 tests.
* `s3-errors-without-body-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-errors-without-body-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-errors-without-body-tests.schema.json>`__:
  The error codes a client gives S3 error responses that have no body, and when an empty-bodied 403 to a HEAD request is retried as a clock skew error. 15 tests.
* `s3-expect-continue-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-expect-continue-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-expect-continue-tests.schema.json>`__:
  When a client sends Expect: 100-continue on S3 uploads. 11 tests.
* `s3-get-bucket-location-region-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-get-bucket-location-region-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-get-bucket-location-region-tests.schema.json>`__:
  The LocationConstraint values a client returns from GetBucketLocation, and where it may send the request. 6 tests.
* `s3-is-truncated-pagination-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-is-truncated-pagination-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-is-truncated-pagination-tests.schema.json>`__:
  When S3 paginators stop: a paginator for an operation whose output has IsTruncated stops when it is false or absent, whatever the output token. 8 tests.
* `s3-list-url-encoding-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-list-url-encoding-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-list-url-encoding-tests.schema.json>`__:
  When a client sends encoding-type=url on S3 list operations, and which output members it URL-decodes. 8 tests.
* `s3-region-redirect-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-region-redirect-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-region-redirect-tests.schema.json>`__:
  When a client sends an S3 request again in the bucket's Region. 14 tests.
* `s3-request-ids-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-request-ids-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-request-ids-tests.schema.json>`__:
  The request ID and host ID a client reads from S3 responses, from the x-amz-request-id and x-amz-id-2 headers. 7 tests.
* `s3-requires-length-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-requires-length-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-requires-length-tests.schema.json>`__:
  S3 PutObject and UploadPart requests with payloads of known and unknown length, with and without aws-chunked encoding. 10 tests.
* `s3-sse-customer-key-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-sse-customer-key-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-sse-customer-key-tests.schema.json>`__:
  The SSE-C key and key MD5 headers a client sends for SSECustomerKey and CopySourceSSECustomerKey. 9 tests.
* `s3-truncated-body-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-truncated-body-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-truncated-body-tests.schema.json>`__:
  What a client does when the body of a successful S3 response ends before its Content-Length. 9 tests.
* `s3-unsigned-streaming-payload-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-unsigned-streaming-payload-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3-unsigned-streaming-payload-tests.schema.json>`__:
  Payload hashes of S3 PutObject and UploadPart requests over HTTPS and plain HTTP, with and without aws-chunked encoding and a caller's payload signing option. 11 tests.
