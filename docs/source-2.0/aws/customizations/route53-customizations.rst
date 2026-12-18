.. _aws-route53-customizations:

===========================
AWS Route 53 Customizations
===========================

.. _aws-route53-customizations-services:

Services
========

+----------+-------------------------------------------------------------------------------------------------------------+
| SDK ID   | Service shape ID                                                                                            |
+==========+=============================================================================================================+
| Route 53 | `com.amazonaws.route53#AWSDnsV20130401 <https://github.com/aws/api-models-aws/tree/main/models/route-53>`__ |
+----------+-------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-route53-customizations-service-customizations-backfill

.. _aws-route53-customizations-resource-id-prefixes:

Resource ID prefixes
====================

Customization ID: ``aws.route53.idPrefixStripping``

Route 53 returns resource IDs with a prefix that names the resource type, such
as ``/hostedzone/Z1PA6795UKMFR9`` and ``/change/C1PA6795UKMFR9``. Its request
URIs take the ID without the prefix, as in ``GET /2013-04-01/hostedzone/{Id}``.

Before it serializes a request, a client **MUST** remove a leading
``/hostedzone/``, ``/change/`` or ``/delegationset/`` from the value of every
top-level input member that targets ``com.amazonaws.route53#ResourceId`` or
``com.amazonaws.route53#ChangeId``:

- The leading ``/`` of the prefix is optional: ``hostedzone/Z1PA6795UKMFR9``
  becomes ``Z1PA6795UKMFR9``.
- The client removes at most one prefix, and matches it case-sensitively. A
  value that does not start with one of the prefixes is sent unchanged.
- The rule applies to every such member of the input, whatever its HTTP binding:
  ``@httpLabel``, ``@httpQuery`` or the request body.

A client **MAY** apply the same rule to the
``ChangeBatch.Changes[*].ResourceRecordSet.AliasTarget.HostedZoneId`` member of
``ChangeResourceRecordSets``. A client **SHOULD NOT** remove the prefixes from
response members: the caller receives the IDs as Route 53 returns them, and can
pass them back to a later request.

Without this customization, an ``@httpLabel`` value is percent-encoded, so
``GetHostedZone`` with ``Id`` ``/hostedzone/Z1PA6795UKMFR9`` sends
``GET /2013-04-01/hostedzone/%2Fhostedzone%2FZ1PA6795UKMFR9``, and
``@httpQuery`` and body values are sent as given.

Test cases: ``route53-id-prefix-stripping`` suite.

.. _aws-route53-customizations-invalidchangebatch-errors:

InvalidChangeBatch errors
=========================

Customization ID: ``aws.route53.invalidChangeBatch``

``ChangeResourceRecordSets`` has returned ``InvalidChangeBatch`` errors whose
root element is ``InvalidChangeBatch`` instead of the ``ErrorResponse`` element
of the ``restXml`` protocol:

.. code:: xml

   <?xml version="1.0" encoding="UTF-8"?>
   <InvalidChangeBatch xmlns="https://route53.amazonaws.com/doc/2013-04-01/">
     <Messages>
       <Message>Tried to create resource record set duplicate.example.com. type A, but it already exists</Message>
     </Messages>
     <RequestId>b25f48e8-84fd-11e6-80d9-574e0c4664cb</RequestId>
   </InvalidChangeBatch>

When the root element of an error response to ``ChangeResourceRecordSets`` has
the local name ``InvalidChangeBatch``, a client **SHOULD** deserialize it as the
modeled ``com.amazonaws.route53#InvalidChangeBatch`` error:

- ``messages`` is the text of each ``Messages/Message`` element, in document
  order.
- The request ID is the text of the ``RequestId`` element. If it is absent, the
  request ID comes from the ``x-amzn-RequestId`` header.
- ``message`` is absent, or a message that the client chooses.

An error response with any other root element **MUST** be deserialized by the
``restXml`` error rules. Route 53 now returns ``InvalidChangeBatch`` in the
``ErrorResponse`` form, which the ``restXml`` rules handle: the code is
``InvalidChangeBatch`` and ``message`` is the text of ``Error/Message``.

Without this customization, a client finds no ``ErrorResponse/Error/Code`` in an
``InvalidChangeBatch`` root element and returns an unknown error.

Test cases: ``route53-invalid-change-batch`` suite.

.. region-end: aws-route53-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `route53-id-prefix-stripping-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/route53-id-prefix-stripping-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/route53-id-prefix-stripping-tests.schema.json>`__:
  Which Route 53 input members lose their /hostedzone/, /change/ or /delegationset/ prefix. 10 tests.
* `route53-invalid-change-batch-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/route53-invalid-change-batch-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/route53-invalid-change-batch-tests.schema.json>`__:
  How a client deserializes ChangeResourceRecordSets error responses. 5 tests.
