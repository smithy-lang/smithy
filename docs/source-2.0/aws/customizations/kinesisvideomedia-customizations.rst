.. _aws-kinesisvideomedia-customizations:

=========================================
Amazon Kinesis Video Media Customizations
=========================================

.. _aws-kinesisvideomedia-customizations-services:

Services
========

+---------------------+----------------------------------------------------------------------------------------------------------------------------------------+
| SDK ID              | Service shape ID                                                                                                                       |
+=====================+========================================================================================================================================+
| Kinesis Video Media | `com.amazonaws.kinesisvideomedia#AWSAcuityInletService <https://github.com/aws/api-models-aws/tree/main/models/kinesis-video-media>`__ |
+---------------------+----------------------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-kinesisvideomedia-customizations-service-customizations-backfill

.. _aws-kinesisvideomedia-customizations-data-endpoint:

Data endpoint
=============

Customization ID: ``aws.kinesisvideomedia.dataEndpoint``

``GetMedia`` is served by a per-stream data endpoint, which the Kinesis Video
``GetDataEndpoint`` operation returns for the API name ``GET_MEDIA``. The host
that the endpoint rule set resolves from a Region does not serve it. A client
**SHOULD** fail an operation with a client-side configuration error when the
caller has not configured an endpoint (``SDK::Endpoint``).

Test cases: ``kinesisvideomedia-data-endpoint`` suite.

.. region-end: aws-kinesisvideomedia-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `kinesisvideomedia-data-endpoint-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/kinesisvideomedia-data-endpoint-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/kinesisvideomedia-data-endpoint-tests.schema.json>`__:
  Kinesis Video Media GetMedia calls with and without a configured data endpoint. 5 tests.
