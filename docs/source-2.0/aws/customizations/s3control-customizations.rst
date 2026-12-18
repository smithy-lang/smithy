.. _aws-s3control-customizations:

=============================
AWS S3 Control Customizations
=============================

.. _aws-s3control-customizations-services:

Services
========

+------------+------------------------------------------------------------------------------------------------------------------------------+
| SDK ID     | Service shape ID                                                                                                             |
+============+==============================================================================================================================+
| S3 Control | `com.amazonaws.s3control#AWSS3ControlServiceV20180820 <https://github.com/aws/api-models-aws/tree/main/models/s3-control>`__ |
+------------+------------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-s3control-customizations-s3-control-service-customizations

.. _aws-s3control-customizations-content-sha-256-header:

Content SHA-256 header
======================

Customization ID: ``aws.s3control.contentSha256Header``

S3 Control service only supports the
`s3v4 <https://docs.aws.amazon.com/AmazonS3/latest/API/sig-v4-authenticating-requests.html>`__
request signer. The ``s3v4`` signer is the same as the `sig
v4 <https://docs.aws.amazon.com/general/latest/gr/sigv4_signing.html>`__ signer
with the exception that the canonical string's URI is not double encoded. This
means the request signer used by the S3 Control client is the same v4 signer
used by the S3 client. AWS SDKs must also include the ``X-Amz-Content-Sha256``
header in S3 Control API request signatures. The ``X-Amz-Content-Sha256`` header
is a required component of the ``s3v4`` signature. The generic
``aws.auth#sigv4`` signing rules do not add this header.

.. _aws-s3control-customizations-request-ids:

Request IDs
===========

Customization ID: ``aws.s3control.requestIds``

Like the S3 service the S3 Control service's HTTP responses include the
``X-Amz-Request-Id`` and ``X-Amz-Id-2`` headers. These two header values exactly
match those of the exception message fields ``RequestId`` and ``HostId``.

AWS SDKs must provide customer's with access to the request ID and host ID
values. For simplicity, the AWS SDK should use the value from the
``X-Amz-Request-Id`` header since it is present in all HTTP responses. The XML
version of the values are only available from exception messages.

.. region-end: aws-s3control-customizations-s3-control-service-customizations

.. region-begin: aws-s3control-customizations-service-customizations-backfill

.. _aws-s3control-customizations-account-id-host-prefix:

Account ID host prefix
======================

Customization ID: ``aws.s3control.accountIdHostPrefix``

Most S3 Control operations have the ``@endpoint`` trait with the host prefix
``{AccountId}.``. The S3 Control endpoint rule set puts the account ID in the
host itself: it adds it when ``RequiresAccountId`` is ``true`` and ``AccountId``
is set, and leaves it out for Outposts, S3 Express and ARN-routed requests.

A client that resolves S3 Control endpoints with the S3 Control endpoint rule
set **MUST NOT** apply the ``{AccountId}.`` host prefix of any S3 Control
operation, whatever host the rule set resolves. The client **MUST** still
serialize ``AccountId`` to its ``x-amz-account-id`` header, and **MUST** still
bind it to the ``AccountId`` endpoint parameter. A client **MAY** do this by
removing the ``@endpoint`` trait from these operations when it loads the model.
Other host prefixes, such as ``{RequestRoute}.`` of the S3
``WriteGetObjectResponse`` operation, are still applied after endpoint
resolution.

Without this customization, the client prefixes the resolved host with the
account ID, which gives
``123456789012.123456789012.s3-control.us-west-2.amazonaws.com``, or
``123456789012.s3-outposts.us-west-2.amazonaws.com`` for an Outposts access
point.

Test cases: ``s3control-account-id-host-prefix`` suite.

.. _aws-s3control-customizations-account-id-from-an-outposts-arn:

Account ID from an Outposts ARN
===============================

Customization ID: ``aws.s3control.outpostsAccountId``

S3 Control operations that act on an Outposts bucket or access point take its
ARN,
``arn:{partition}:s3-outposts:{region}:{accountId}:outpost:{outpostId}:bucket:{name}``
or ``...:accesspoint:{name}``, in the ``Name`` or ``Bucket`` member. They also
have an ``AccountId`` member, which the model marks ``@required``, although the
ARN holds the account ID.

When the ARN member holds an Outposts ARN and the caller has not set
``AccountId``, a client **MUST** set ``AccountId`` to the account ID of the ARN
before it validates the input, serializes ``x-amz-account-id`` and binds the
``AccountId`` endpoint parameter. A client **MAY** instead treat ``AccountId``
as optional in these operations and let the endpoint rule set supply
``x-amz-account-id`` as an endpoint header, but it **MUST NOT** then send the
header twice. When the caller sets an ``AccountId`` that differs from the ARN's,
the rule set fails, and the client **MUST** return that error.

Without this customization, a client that validates required members rejects a
call that gives only the ARN, which is how the S3 documentation addresses an
Outposts bucket.

Test cases: ``s3control-outposts-account-id`` suite.

.. region-end: aws-s3control-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `s3control-account-id-host-prefix-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3control-account-id-host-prefix-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3control-account-id-host-prefix-tests.schema.json>`__:
  S3 Control request hosts, which the endpoint rule set builds without the {AccountId}. 5 tests.
* `s3control-outposts-account-id-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3control-outposts-account-id-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/s3control-outposts-account-id-tests.schema.json>`__:
  S3 Control calls on Outposts buckets and access points that give the account ID only in the ARN, or give an AccountId that differs from the ARN's. 7 tests.

