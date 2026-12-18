.. _aws-cloudwatchlogs-customizations:

=====================================
Amazon CloudWatch Logs Customizations
=====================================

.. _aws-cloudwatchlogs-customizations-services:

Services
========

+-----------------+-------------------------------------------------------------------------------------------------------------------------+
| SDK ID          | Service shape ID                                                                                                        |
+=================+=========================================================================================================================+
| CloudWatch Logs | `com.amazonaws.cloudwatchlogs#Logs_20140328 <https://github.com/aws/api-models-aws/tree/main/models/cloudwatch-logs>`__ |
+-----------------+-------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-cloudwatchlogs-customizations-service-customizations-backfill

.. _aws-cloudwatchlogs-customizations-getlogevents-pagination:

GetLogEvents pagination
=======================

Customization ID: ``aws.cloudwatchlogs.getLogEventsTokenRepeat``

``GetLogEvents`` has ``@paginated`` with ``nextToken`` as the input token and
``nextForwardToken`` as the output token. The service always returns
``nextForwardToken``. At the end of the stream, it returns the token that the
request sent:

+----------------------------------------------+--------+----------------------------------------------+
| Request ``nextToken``                        | Events | Response ``nextForwardToken``                |
+==============================================+========+==============================================+
| (none, ``startFromHead``)                    | 1      | ``f/40086038096149208741098637209102985375`` |
+----------------------------------------------+--------+----------------------------------------------+
| ``f/40086038096149208741098637209102985375`` | 1      | ``f/40086038096171509486297167832244521094`` |
+----------------------------------------------+--------+----------------------------------------------+
| ``f/40086038096171509486297167832244521094`` | 0      | ``f/40086038096182659856723364662305901515`` |
+----------------------------------------------+--------+----------------------------------------------+
| ``f/40086038096182659856723364662305901515`` | 0      | ``f/40086038096182659856723364662305901515`` |
+----------------------------------------------+--------+----------------------------------------------+

A ``GetLogEvents`` paginator **MUST** stop when the ``nextForwardToken`` of a
response equals the ``nextToken`` of its request, after it returns that page to
the caller. It **MUST NOT** stop on a page with no events alone: the third page
above has none, and the stream can have later events. The ``@paginated`` trait
allows a client to stop on a repeated token; this customization requires it.
Without it, a paginator never ends.

Test cases: ``cloudwatchlogs-get-log-events-pagination`` suite.

.. region-end: aws-cloudwatchlogs-customizations-service-customizations-backfill

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `cloudwatchlogs-get-log-events-pagination-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/cloudwatchlogs-get-log-events-pagination-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/cloudwatchlogs-get-log-events-pagination-tests.schema.json>`__:
  When a GetLogEvents paginator sends another request and when it stops. 6 tests.
