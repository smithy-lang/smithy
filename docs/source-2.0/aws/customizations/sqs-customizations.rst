.. _aws-sqs-customizations:

======================
AWS SQS Customizations
======================

.. _aws-sqs-customizations-services:

Services
========

+--------+----------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                             |
+========+==============================================================================================+
| SQS    | `com.amazonaws.sqs#AmazonSQS <https://github.com/aws/api-models-aws/tree/main/models/sqs>`__ |
+--------+----------------------------------------------------------------------------------------------+

.. region-begin: aws-sqs-customizations-retry-behavior

.. _aws-sqs-customizations-long-polling-operations:

Long-polling operations
=======================

Customization ID: ``aws.sqs.longPolling``

AWS SDKs **SHOULD** treat the ``ReceiveMessage`` operation as a long-polling
operation, whether or not it has the ``smithy.api#longPoll`` trait, unless it
requires significant wasted effort to do so. The generic rule treats an
operation as long-polling only if it has the ``smithy.api#longPoll`` trait.

.. region-end: aws-sqs-customizations-retry-behavior

.. region-begin: aws-sqs-customizations-service-customizations-backfill

.. _aws-sqs-customizations-message-md5-checksums:

Message MD5 checksums
=====================

Customization ID: ``aws.sqs.md5Checksums``

SQS returns the MD5 digest of message bodies and message attributes. A client
**SHOULD** validate them, and if it does, it **MUST** validate them as follows:

- ``SendMessage``: the MD5 of the UTF-8 bytes of the input ``MessageBody``
  against ``MD5OfMessageBody``. If the input has ``MessageAttributes``, their
  attribute digest against ``MD5OfMessageAttributes``.
- ``SendMessageBatch``: the same for each entry of ``Successful``, compared with
  the request entry that has the same ``Id``.
- ``ReceiveMessage``: for each ``Message``, the MD5 of the UTF-8 bytes of
  ``Body`` against ``MD5OfBody``. If ``MessageAttributes`` is not empty, their
  attribute digest against ``MD5OfMessageAttributes``. When the request names
  only some attributes in ``MessageAttributeNames``, SQS computes
  ``MD5OfMessageAttributes`` over the attributes it returns, so the client
  computes the digest over ``MessageAttributes`` as received.

A client **MAY** also compare ``MD5OfMessageSystemAttributes`` of a
``SendMessage`` response, and of each ``SendMessageBatch`` result entry, with
the attribute digest of the input ``MessageSystemAttributes`` (such as
``AWSTraceHeader``), computed in the same way.

The client skips a comparison when the response does not have the digest member.
Digests are lowercase hexadecimal. A client MAY compare them case-insensitively.

The attribute digest is the MD5 of the following bytes, for each attribute in
ascending byte order of the UTF-8 attribute names:

1. The length of the UTF-8 name as a 4-byte big-endian integer, then the name.
2. The length of the UTF-8 ``DataType`` as a 4-byte big-endian integer, then the
   ``DataType``, including any custom suffix such as ``String.LN``.
3. One transport type byte: ``1`` if the attribute has a ``StringValue``, ``2``
   if it has a ``BinaryValue``.
4. The length of the value as a 4-byte big-endian integer, then the value: the
   UTF-8 bytes of ``StringValue``, or the bytes of ``BinaryValue``.

For example, the attribute ``Name`` of type ``String`` and value ``Bob`` is the
following bytes, and its attribute digest is
``0408bb33aa149494a6a4683d58a7133f``:

::

   00 00 00 04 4e 61 6d 65  00 00 00 06 53 74 72 69 6e 67  01  00 00 00 03 42 6f 62

If a digest does not match, the client **MUST** fail the operation with a
client-side error that names the ``MessageId`` of each message that failed. It
**MUST NOT** retry the request: SQS has already accepted a message that a send
operation returned. A client **SHOULD** provide an option that disables the
validation, for example for environments where MD5 is not available.

Without this customization, the digests are returned to the caller as strings
and not checked.

Test cases: ``sqs-md5-checksums`` suite.

.. region-end: aws-sqs-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `sqs-md5-checksums-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/sqs-md5-checksums-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/sqs-md5-checksums-tests.schema.json>`__:
  How a client validates the MD5 digests of SQS messages. 15 tests.

