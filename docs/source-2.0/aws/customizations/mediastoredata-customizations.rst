.. _aws-mediastoredata-customizations:

============================================
AWS Elemental MediaStore Data Customizations
============================================

.. _aws-mediastoredata-customizations-services:

Services
========

+-----------------+-------------------------------------------------------------------------------------------------------------------------------------+
| SDK ID          | Service shape ID                                                                                                                    |
+=================+=====================================================================================================================================+
| MediaStore Data | `com.amazonaws.mediastoredata#MediaStoreObject_20170901 <https://github.com/aws/api-models-aws/tree/main/models/mediastore-data>`__ |
+-----------------+-------------------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-mediastoredata-customizations-service-customizations-backfill

.. _aws-mediastoredata-customizations-container-endpoint:

Container endpoint
==================

Customization ID: ``aws.mediastoredata.containerEndpoint``

MediaStore Data is served by the endpoint of each container, which the
MediaStore ``DescribeContainer`` operation returns in ``Container.Endpoint``. A
client **SHOULD** fail an operation with a client-side configuration error when
the caller has not configured an endpoint (``SDK::Endpoint``).

Test cases: ``mediastoredata-container-endpoint`` suite.

.. region-end: aws-mediastoredata-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `mediastoredata-container-endpoint-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/mediastoredata-container-endpoint-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/mediastoredata-container-endpoint-tests.schema.json>`__:
  MediaStore Data calls with and without a configured container endpoint. 9 tests.
