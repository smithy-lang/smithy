=================================
Amazon API Gateway Customizations
=================================

--------------------------------
``Accept`` header
--------------------------------

A client for Amazon API Gateway MUST set the ``Accept`` header to the string
literal value of "application/json" for all requests.

.. region-begin: aws-customizations-apigateway-customizations-service-customizations-backfill

-------------
Accept header
-------------

Customization ID: ``aws.apigateway.acceptJson``

A client for Amazon API Gateway MUST set the ``Accept`` header to the string
literal value of "application/json" for all requests. The ``restJson1`` protocol
does not set an ``Accept`` header.

The client **MUST NOT** replace an ``Accept`` header that a modeled input member
sets. ``GetExport`` binds its ``accepts`` member to ``Accept``, and the caller
sets it to ``application/yaml`` to get the export as YAML.

Protocol test: ``ApiGatewayAccept``. Test cases: ``apigateway-accept`` suite.

.. region-end: aws-customizations-apigateway-customizations-service-customizations-backfill

----------
Test cases
----------

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `apigateway-accept-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/apigateway-accept-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/apigateway-accept-tests.schema.json>`__:
  The Accept header of API Gateway requests, with and without the GetExport accepts member. 9 tests.

