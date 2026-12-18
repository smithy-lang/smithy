=============================
Amazon Glacier Customizations
=============================

--------------------------------
``X-Amz-Glacier-Version`` header
--------------------------------

A client for Amazon Glacier MUST set the ``X-Amz-Glacier-Version`` header to
the value of the service shape's ``version`` property for all requests.


---------------------------
Default value for accountId
---------------------------

Many operations in Amazon Glacier have an ``accountId`` member that is bound
to the URI. Customers can specify the string "-" to indicate that the
account making the request should be used. Since this is what customers
usually want, clients SHOULD set this value by default.


---------------------------
Default checksum generation
---------------------------

When uploading an archive as part of the `UploadArchive`_ or `UploadMultipartPart`_
operations, the ``X-Amz-Content-Sha256`` and ``X-Amz-Sha256-Tree-Hash``
headers MUST be set. Since the logic for computing these headers is static,
clients SHOULD populate them by default. See `computing checksums`_ for details
on how to calculate the values for these headers.

.. region-begin: aws-customizations-glacier-customizations-service-customizations-backfill

----------------------------
X-Amz-Glacier-Version header
----------------------------

Customization ID: ``aws.glacier.apiVersionHeader``

A client for Amazon Glacier MUST set the ``X-Amz-Glacier-Version`` header to the
value of the service shape's ``version`` property for all requests. No generic
rule sends the service version in a header.

Protocol test: ``GlacierVersionHeader``.

---------------------------
Default value for accountId
---------------------------

Customization ID: ``aws.glacier.defaultAccountId``

Many operations in Amazon Glacier have an ``accountId`` member that is bound to
the URI. Customers can specify the string "-" to indicate that the account
making the request should be used. Since this is what customers usually want,
clients SHOULD set this value by default. The model marks the member
``@required`` and gives it no default.

Protocol test: ``GlacierAccountId``.

---------------------------
Default checksum generation
---------------------------

Customization ID: ``aws.glacier.treeHash``

When uploading an archive as part of the
`UploadArchive <https://docs.aws.amazon.com/amazonglacier/latest/dev/api-archive-post.html>`__
or
`UploadMultipartPart <https://docs.aws.amazon.com/amazonglacier/latest/dev/api-upload-part.html>`__
operations, the ``X-Amz-Content-Sha256`` and ``X-Amz-Sha256-Tree-Hash`` headers
MUST be set. Since the logic for computing these headers is static, clients
SHOULD populate them by default. See `computing
checksums <https://docs.aws.amazon.com/amazonglacier/latest/dev/checksum-calculations.html>`__
for details on how to calculate the values for these headers. The model binds
``X-Amz-Sha256-Tree-Hash`` to the optional ``checksum`` input member and does
not model ``X-Amz-Content-Sha256``.

Protocol tests: ``GlacierChecksums``, ``GlacierMultipartChecksums``.

--------------
Payload length
--------------

Customization ID: ``aws.glacier.requiresLength``

``UploadArchive`` and ``UploadMultipartPart`` bind their payload to the
``com.amazonaws.glacier#Stream`` shape, which has ``@streaming`` but not
``@requiresLength``. Glacier needs the length of the archive before it accepts
it.

A client **MUST** send these operations with a ``Content-Length`` header that
gives the length of the payload. It **MUST NOT** send the payload with
``Transfer-Encoding: chunked``. When it neither knows the length of the payload
nor can read the payload before it sends the request (by seeking or by buffering
it), it **MUST** fail the operation with a client-side error, as the :doc:`streaming
request payload rules </spec/streaming>` specify for members with
``@requiresLength``. A client **MAY** apply the trait to the ``Stream`` shape
when it loads the model.

Computing the tree hash of ``aws.glacier.treeHash`` reads the whole payload, so
a client that implements that customization knows the length.

Without this customization, a client may stream a payload of unknown length with
``Transfer-Encoding: chunked``, which Glacier rejects.

Test cases: ``glacier-requires-length`` suite.

.. region-end: aws-customizations-glacier-customizations-service-customizations-backfill

.. _UploadArchive: https://docs.aws.amazon.com/amazonglacier/latest/dev/api-archive-post.html
.. _UploadMultipartPart: https://docs.aws.amazon.com/amazonglacier/latest/dev/api-upload-part.html
.. _computing checksums: https://docs.aws.amazon.com/amazonglacier/latest/dev/checksum-calculations.html

----------
Test cases
----------

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `glacier-requires-length-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/glacier-requires-length-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/glacier-requires-length-tests.schema.json>`__:
  Glacier UploadArchive and UploadMultipartPart requests with payloads of known and unknown length. 6 tests.

