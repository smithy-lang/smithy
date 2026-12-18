.. _aws-ec2-customizations:

=========================
Amazon EC2 Customizations
=========================

.. _aws-ec2-customizations-services:

Services
========

+--------+----------------------------------------------------------------------------------------------+
| SDK ID | Service shape ID                                                                             |
+========+==============================================================================================+
| EC2    | `com.amazonaws.ec2#AmazonEC2 <https://github.com/aws/api-models-aws/tree/main/models/ec2>`__ |
+--------+----------------------------------------------------------------------------------------------+

.. region-begin: aws-ec2-customizations-service-customizations-backfill

.. _aws-ec2-customizations-spot-fleet-timestamps:

Spot Fleet timestamps
=====================

Customization ID: ``aws.ec2.spotFleetTimestamps``

The ``ec2Query`` protocol serializes timestamps as ``date-time``, which allows
fractional seconds. EC2 rejects fractional seconds, including ``.000``, in these
members:

- ``DescribeSpotFleetRequestHistory``: ``StartTime``.
- ``RequestSpotFleet``: ``SpotFleetRequestConfig.ValidFrom`` and
  ``SpotFleetRequestConfig.ValidUntil``.

.. code:: xml

   <Response><Errors><Error><Code>InvalidParameter</Code><Message>Parameter: StartTime is invalid.</Message></Error></Errors>...</Response>

A client **MUST** serialize these members as ``date-time`` without fractional
seconds, truncating any fraction, for example ``2026-12-01T00:00:00Z``. Other
EC2 timestamp members, such as the ``StartTime`` of
``DescribeSpotPriceHistory``, accept fractional seconds.

Test cases: ``ec2-spot-fleet-timestamps`` suite.

.. region-end: aws-ec2-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `ec2-spot-fleet-timestamps-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/ec2-spot-fleet-timestamps-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/ec2-spot-fleet-timestamps-tests.schema.json>`__:
  How a client serializes the Spot Fleet timestamp members that EC2 rejects with fractional seconds. 7 tests.
