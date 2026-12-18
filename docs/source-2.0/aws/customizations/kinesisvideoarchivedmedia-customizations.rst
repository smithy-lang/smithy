.. _aws-kinesisvideoarchivedmedia-customizations:

==================================================
Amazon Kinesis Video Archived Media Customizations
==================================================

.. _aws-kinesisvideoarchivedmedia-customizations-services:

Services
========

+------------------------------+---------------------------------------------------------------------------------------------------------------------------------------------------+
| SDK ID                       | Service shape ID                                                                                                                                  |
+==============================+===================================================================================================================================================+
| Kinesis Video Archived Media | `com.amazonaws.kinesisvideoarchivedmedia#AWSAcuityReader <https://github.com/aws/api-models-aws/tree/main/models/kinesis-video-archived-media>`__ |
+------------------------------+---------------------------------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-kinesisvideoarchivedmedia-customizations-service-customizations-backfill

.. _aws-kinesisvideoarchivedmedia-customizations-data-endpoint:

Data endpoint
=============

Customization ID: ``aws.kinesisvideoarchivedmedia.dataEndpoint``

The operations of Kinesis Video Archived Media are served by a per-stream data
endpoint, which ``GetDataEndpoint`` returns for the API name of each operation
(for example ``GET_HLS_STREAMING_SESSION_URL``). A client **SHOULD** fail an
operation with a client-side configuration error when the caller has not
configured an endpoint (``SDK::Endpoint``).

Test cases: ``kinesisvideoarchivedmedia-data-endpoint`` suite.

.. region-end: aws-kinesisvideoarchivedmedia-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `kinesisvideoarchivedmedia-data-endpoint-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/kinesisvideoarchivedmedia-data-endpoint-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/kinesisvideoarchivedmedia-data-endpoint-tests.schema.json>`__:
  Kinesis Video Archived Media calls with and without a configured data endpoint. 10 tests.
