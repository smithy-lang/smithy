.. _aws-client-customizations-clock-skew:

=====================
Clock skew correction
=====================

AWS SDKs adjust request signing timestamps to compensate for clock drift between
the caller and the service. This specification defines clock skew correction:
how skew is detected, how the signing timestamp is adjusted on retry, how the
skew value persists across operations on a client, and which error codes trigger
skew-based retries.

.. _aws-client-customizations-clock-skew-definitions:

Definitions
===========

- **Skew detection threshold**: the minimum absolute skew value the AWS SDK
  considers meaningful when deciding whether an error is clock-skew-related.
  This specification sets the skew detection threshold to **4 minutes**.
- **Maximum trusted request duration**: the longest a request can take before
  the AWS SDK discards the skew measurement from that response. If a request's
  round-trip time exceeds **15 minutes**, the computed skew is discarded, not
  because the skew is too large, but because a slow request makes the
  measurement unreliable. A client whose clock is off by hours or days will
  still be corrected, as long as the response arrives promptly.

.. _aws-client-customizations-clock-skew-clientskew:

ClientSkew
==========

Service clients **MUST** have a thread-safe state variable to hold the observed
difference between the service's clock and the client's clock. This will be
referred to as ``ClientSkew`` throughout this specification.

``ClientSkew`` **MUST** be initialized to an effective "duration" of zero.

.. _aws-client-customizations-clock-skew-attemptskew:

AttemptSkew
===========

At the start of each operation, the AWS SDK **MUST** seed a local
``AttemptSkew`` from ``ClientSkew``. ``AttemptSkew`` is scoped to the
operation's retry loop and is not shared across operations.

On every attempt within the retry loop:

- The AWS SDK **MUST** sign the request using ``now() + AttemptSkew``.

- After receiving the response, the AWS SDK **MUST** compute a new candidate
  skew from the ``Date`` response header:

  ::

     elapsed = timeResponseReceived - timeRequestSent
     candidateSkew = serverTime - timeResponseReceived

  Where ``serverTime`` is the value of the ``Date`` header,
  ``timeResponseReceived`` is the client's raw local time (without any skew
  adjustment) at the point the response headers are received, and
  ``timeRequestSent`` is the client's raw local time at the point the request
  was sent. If the ``Date`` header is absent or unparseable, there is no
  candidate.

  The ``Date`` header represents the time the response originated (`RFC 9110
  §6.6.1 <https://www.rfc-editor.org/rfc/rfc9110#section-6.6.1>`__), so it is
  compared to the client time when that response is received. This excludes
  outbound transit and server processing time from the candidate. Response
  latency is still attributed to clock drift because an HTTP response does not
  provide enough timestamps to measure it independently.

  The AWS SDK **MUST NOT** use the request midpoint for this calculation. A
  midpoint assumes the server generated ``Date`` halfway through the request
  round trip. For long-running operations, this incorrectly attributes half of
  the server processing time to clock skew and can poison ``ClientSkew``.

- If ``elapsed`` exceeds the **maximum trusted request duration** (15 minutes),
  the candidate **MUST** be discarded. A false skew from a delayed response is
  only dangerous if applying it would push the signing timestamp outside the
  SigV4 validity window.

- If the response contains an ``Age`` header, the candidate **MUST** be
  discarded. The ``Age`` header (`RFC 7234
  §5.1 <https://datatracker.ietf.org/doc/html/rfc7234#section-5.1>`__) indicates
  the response was served from an intermediate cache. Caching proxies (including
  CloudFront) preserve the original ``Date`` header from when the response was
  first generated, which may be arbitrarily far in the past. A skew value
  derived from a stale ``Date`` header does not reflect actual clock drift
  between the client and the service.

- If the candidate was not discarded, set ``AttemptSkew`` to the candidate and
  set ``ClientSkew`` to ``AttemptSkew``.

The full per-attempt logic in pseudocode:

.. code:: text

   on each attempt within the retry loop:

       # 1. sign using the current attempt skew
       signingTime = now() + AttemptSkew
       send the request signed at signingTime
       # timeRequestSent and timeResponseReceived are raw client time
       # (no skew applied) at send and at response-header receipt

       # 2. compute a candidate skew from the Date header
       if Date header is absent or unparseable:
           candidate = NONE
       else:
           elapsed   = timeResponseReceived - timeRequestSent
           candidate = serverTime - timeResponseReceived

       # 3. discard if the request was too slow to trust the measurement
       if candidate != NONE and elapsed > 15 minutes:
           candidate = NONE

       # 4. discard if the response was served from a cache
       if Age header is present:
           candidate = NONE

       # 5. record the candidate if one survived
       if candidate != NONE:
           AttemptSkew = candidate
           ClientSkew  = candidate

.. _aws-client-customizations-clock-skew-retryable-errors:

Retryable errors
================

See the :doc:`clock skew errors of the retry behavior
specification </additional-specs/retry-strategies/index>`.

.. _aws-client-customizations-clock-skew-configuration:

Configuration
=============

AWS SDKs **MUST** support a configuration option to disable clock skew
correction. The option **MUST** be sourced from the following locations, in
order of precedence:

- Programmatic client configuration
- Environment variable: ``AWS_DISABLE_CLOCK_SKEW_CORRECTION=true``
- Shared config profile: ``disable_clock_skew_correction=true``

When clock skew correction is disabled:

- The AWS SDK **MUST NOT** apply ``AttemptSkew`` to the signing timestamp.
- The AWS SDK **MUST NOT** update ``ClientSkew`` or ``AttemptSkew`` from
  response headers.
- The AWS SDK **MUST NOT** treat clock skew error codes as retry candidates.

Clock skew correction is enabled by default.

.. _aws-client-customizations-clock-skew-interaction-with-retries:

Interaction with retries
========================

Clock skew retries consume retry quota and respect the max attempts
configuration as defined in the :doc:`retry behavior
specification </additional-specs/retry-strategies/index>`. The error
classification and detection threshold logic is specified in the :doc:`clock skew
errors </additional-specs/retry-strategies/index>` section of that
specification. This specification governs the timestamp adjustment applied
before retrying.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `clock-skew-test-cases.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/clock-skew-test-cases.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/clock-skew-test-cases.schema.json>`__:
  Test cases for clock skew correction. 12 tests.
