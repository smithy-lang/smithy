.. _retry-strategies:

================
Retry strategies
================

This specification defines how clients retry failed requests. A client retries
with exponential backoff and jitter, and a retry quota limits the number of
failed retries. The ``adaptive`` retry mode adds congestion control that
responds to throttling.

The specification is broken down into several components:

- The retry algorithms
- Configuration of the retry algorithms
- Traits for modeling retryable errors

Terms used in this specification:

- **Client operation invocation** - This corresponds to a single logical request
  from a client. In the low level clients that map directly to operations
  defined in a service model. This usually maps to a single method invocation
  from a client.
- **HTTP Request** - A single HTTP request sent as part of a client operation
  invocation. A client operation invocation may correspond to several HTTP
  requests if retries are necessary.
- **Retry Request** - Any request besides the first HTTP request that is part of
  a single client operation invocation. This request is semantically equivalent
  to previous HTTP requests for a single client operation invocation, but may
  have different serialization (different request headers, different request
  signatures, etc.).
- **Successful client operation invocation** - A client operation invocation
  where the last associated HTTP request has a status code greater than or equal
  to 200 and less than 300 (i.e any 2xx status code). This must also include any
  existing special cases clients have for checking for successful client
  operation invocations. This is referenced in the pseudocode of this
  specification through the ``IsSuccess()`` function.

The requests associated with a client operation invocation are numbered
(0-based). Below is a diagram of all of these terms:

::

   client.ExampleOperation()   (Client Operation Invocation)
   |
   | --- HTTP Request ---> i=0
   | <--  Failure  ----
   |
   | --- Retry Request --> i=1
   | <--  Failure   ----
   |
   | --- Retry Request --> i=2
   | <--   Success   ----

In the sections that include pseudocode, the notation ``a ^ b`` denotes ``a``
raised to tbe ``b`` power.

In the sections that contain pseudocode the following naming convention is used:

- ``CamelCaseName`` - Used to denote main components of the retry process.
- ``_LeadingUnderscore`` - Used to help organize a main component into smaller
  pieces. These are scoped to a single section in this specification.
- ``snake_case_name`` - Used to denote language or platform specific
  functionality such as ``time()`` or ``sleep()``.
- ``UPPER_SNAKE_CASE`` - Used to denote constants that are specified in this
  specification. Clients can allow users to modify these values, but they should
  default to the values specified in this specification.
- ``_leading_underscore_snake`` - Use to denote locally scoped private variables
  used in calculations internal for a given section.

All of the pseudocode snippets that use ``time()`` and ``sleep()`` use seconds.
``time()`` is a float that returns the current time as fractional seconds, and
``sleep()`` is the total amount of time to wait in seconds. Clients should use
their language specific equivalents.

.. _retry-strategies-retry-strategies:

Retry Strategies
================

There are two retry modes:

- standard - A fully specified retry strategy that behaves the same in every
  client.
- adaptive - A retry strategy that builds on the ``standard`` strategy and adds
  congestion control through client side rate limiting.

All clients **MUST** use ``standard`` as the default behavior. ``adaptive`` is
opt-in. If a client does not support a specified retry mode, it **SHOULD** raise
a configuration error during client construction, unless doing so would break
existing callers.

Below is the pseudocode for the retry modes. Both the ``standard`` and the
``adaptive`` retry modes have the same high level structure. Some of the
functions such as ``GetSendToken()`` and ``RequestBookkeeping()`` have different
implementations in ``standard`` and ``adaptive`` modes. The number of retry
attempts must be scoped to a single client operation invocation. In the example
below, the attempts count must be a local variable that is set to zero for each
client operation invocation.

::

   MakeSDKRequest() {
     attempts = 0
     loop {
       GetSendToken()
       response = SendHTTPRequest()
       RequestBookkeeping(response)
       if not Retryable(response)
         return response
       attempts += 1
       if attempts >= MAX_ATTEMPTS:
         return response
       if not HasRetryQuota(response)
         if IsLongPollingOperation():
           sleep(ExponentialBackoff(attempts - 1))
         return response
       sleep(ExponentialBackoff(attempts - 1))
     }
   }

In each of the cases where the response is returned, clients should update any
request context to indicate the reason for not retrying, whether that's because
the max attempts was reached or there was insufficient retry quota available.
Each step is explained in more detail below. Unless otherwise stated, each step
is used in both the ``standard`` and ``adaptive`` mode.

.. _retry-strategies-getsendtoken:

GetSendToken
------------

**This function is a noop in ``standard`` mode. This is only used in
``adaptive`` mode.**

This method uses a token bucket to enforce the maximum sending rate.

If a token is not available from the token bucket, the client can either fast
fail the request or block until a token becomes available. This behavior must be
configurable in the client.

Clients have a maximum rate at which they can send requests. Initially, this
value is unset, which means that clients can send requests at whatever speed
they want. This value remains unset until a throttled response is seen. As a
result, client side rate limiting does not take effect until the client receives
at least one throttle response from a service.

This algorithm is described in the "Client Side Rate Limiting" section.

.. _retry-strategies-sendhttprequest:

SendHTTPRequest
---------------

This step is where the client hands off a request to an underlying HTTP library.
Most clients use an HTTP library that utilizes connection pools which allow you
to reuse an existing connection when making an HTTP request. Connection pooling
behavior is out of scope for this specification. Below is general guidance for
retry behavior with respect to connection pooling.

To prevent load balancer overload during outages, clients **SHOULD NOT** close a
connection based on HTTP response code or response status. Services may force
connection closure by returning a ``Connection: close`` header, which clients
**MUST** honor.

When establishing a new connection in order to retry a request that also
included a ``Connection: close`` header, a client **SHOULD** use a new IP
address if possible. This can be done by cycling through IP addresses from the
last DNS query (assuming there were multivalue answers in the DNS response and
that your client can support multivalue answers) or by re-resolving DNS for the
provided endpoint. This gives an opportunity for the client to be routed to a
different host.

Clients **SHOULD** re-sign the HTTP request when retrying a request.

.. _retry-strategies-requestbookkeeping:

RequestBookkeeping
------------------

When a response is received, the client must update several state variables.

- The ``maxsendrate`` is updated based on the type of response received. This
  state variable only applies to the ``adaptive`` retry mode.
- The retry quota should be updated if the request is successful. This state
  variable applies to both the ``standard`` and ``adaptive`` retry modes.

The retry quota details are in the "Retry Quota" section, and the updates to the
``maxsendrate`` are specified in the "Client Side Rate Limiting" section below.

.. _retry-strategies-retryable:

Retryable
---------

This step determines whether a response is retryable. This step only takes
properties of the response into account when determining if a response is
retryable.

A response can be retryable based on various attributes:

- Connection errors, defined as any error received by the client in which the
  client was unable to receive an HTTP response from the service.
- The HTTP status code.
- The error code returned from the service.

A response is retryable if it is classified as retryable in the "Error
Classifications" section.

.. _retry-strategies-hasretryquota:

HasRetryQuota
-------------

This step attempts to check out a token from the retry quota bucket. If there
are no retry token available, the client MUST NOT retry the request. The details
are specified in the "Retry Quotas" section below.

.. _retry-strategies-islongpollingoperation:

IsLongPollingOperation
----------------------

This step determines whether the service operation in use is a long-polling
operation. Long-polling operations **MUST** always back off when ``Retryable``
is true, even if ``HasRetryQuota`` is false.

An operation is considered long-polling if it includes the
``smithy.api#longPoll`` Smithy trait.

.. _retry-strategies-exponentialbackoff:

ExponentialBackoff
------------------

For a retryably error, the retry delay is calculated using truncated exponential
backoff. The amount of time to sleep, in seconds, for a response for request
``i`` is defined as:

::

   b = random number within the range of: 0 <= b <= 1 (jitter)
   r = 2
   x = a number dependent on the the last failure observed and the service
   t_i = b * min(x * r^i, MAX_BACKOFF)

Prevent off-by-one errors: When backing off after the first failure, ``i``
**MUST** be ``0``.

The clients **MUST** use truncated binary exponential backoff with jitter.

``MAX_BACKOFF`` **MUST** be 20 seconds, and the ``MAX_BACKOFF`` **MUST** be
applied **before** jitter.

Some clients are vulnerable to overflow during the calculation of ``r^i``. It is
essential for those clients to handle this exceptional case and gracefully
fallback to ``MAX_BACKOFF``.

``x`` **MUST** be:

- ``1`` (1,000 ms) if the last failure observed was a throttling error (see
  Error Classifications below)
- ``0.05`` (50 ms) if the last failure observed was a non-throttling error

.. _retry-strategies-backoff-header-x-amz-retry-after:

Backoff Header: ``x-amz-retry-after``
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

If the service response included the header ``x-amz-retry-after``, the client
**MUST** incorporate it into its backoff calculation.

``x-amz-retry-after`` is an integer (``[0-9]+``) representing the number of
milliseconds to use as the backoff. ``x-amz-retry-after: 20`` indicates a 20
millisecond backoff. Clients **MUST NOT** jitter this value, as it should be
jittered on the service-side.

If ``x-amz-retry-after`` is less than ``t_i``, the client **MUST** use the
``t_i`` duration. If the ``x-amz-retry-after`` exceeds ``5 + t_i`` the client
**MUST** use ``5 + t_i`` (seconds).

.. code:: py

   min_retry_after_duration = t_i # Jittered minimum backoff duration (seconds)
   max_retry_after_duration = 5 + t_i # Jittered maximum backoff duration (seconds)

   backoff_duration = ms_to_seconds(header['x-amz-retry-after'])
   backoff_duration = max(min_retry_after_duration, backoff_duration)
   backoff_duration = min(max_retry_after_duration, backoff_duration)

Invalid values specified in ``x-amz-retry-after`` (e.g. invalid format, exceeds
integer limit) **MUST** be ignored (fall back to exponential backoff) and not
cause a call failure. Clients **SHOULD** log the parse failure at a high-detail
level that is not typically enabled by default (e.g. ``DEBUG``). The
``MAX_BACKOFF`` value **MUST NOT** be applied to this backoff duration.

.. _retry-strategies-error-classifications:

Error Classifications
=====================

The retry behavior, and any associated delay calculations, depend on the type of
error received. Clients need to use a fixed list of retryable errors as well as
which errors are throttling errors.

.. _retry-strategies-throttling-errors:

Throttling Errors
-----------------

Below is a list of all known throttling errors. Some of these error codes are
emitted by specific services, but to simplify implementations, only the Error
Code should be used to determine if an error is a throttling error, except for
429 responses as described below.

=========== ======================================
Status Code Error Code
=========== ======================================
400         Throttling
400         ThrottlingException
400         ThrottledException
400         RequestThrottledException
400         TooManyRequestsException
400         ProvisionedThroughputExceededException
400         TransactionInProgressException
503         RequestLimitExceeded
509         BandwidthLimitExceeded
400         LimitExceededException
403         RequestThrottled
503         SlowDown
400         PriorRequestNotComplete
502         EC2ThrottledException
=========== ======================================

A response with a 503 status code and the ``SlowDown`` error code should be
considered a throttling error and not a transient error.

A response with a 429 status code whose error is not a modeled error of the
operation is a throttling error. A modeled error with a 429 status code is a
throttling error only if its error code is in the list above or its error is
modeled as a throttling error.

.. _retry-strategies-transient-errors:

Transient Errors
----------------

A transient error is defined as:

- Any IO (socket) level error where the client is unable to read an HTTP
  response. This can occur due to connect timeouts, read timeouts, or the server
  closing the connection without sending a response.
- Any HTTP response with an HTTP status code of 500, 502, 503, or 504.
- Any response with the following error codes:

=========== ======================= =======
Status Code Error Code              Service
=========== ======================= =======
400         RequestTimeout          s3
200         InternalError           s3
408         RequestTimeoutException glacier
=========== ======================= =======

Note that only the "Error Code" column should be used when attempting to match
error codes corresponding to transient errors. The "Status Code" and the
"Service" column in the transient error code table is only informational.

.. _retry-strategies-clock-skew-errors:

Clock Skew Errors
-----------------

A clock skew error is an error whose code indicates a possible signing timestamp
problem. These errors are retryable **only** when the client implements the
:doc:`clock skew correction
specification </aws/client-customizations/clock-skew>` and the
absolute value of the skew computed from that response (per that specification)
exceeds the skew detection threshold (4 minutes). If the skew detection
threshold is not exceeded, or if no skew could be computed for the response, the
error is not retryable through this classification.

The following error codes are clock skew errors:

============================= ===============================
Error Code                    Notes
============================= ===============================
``InvalidSignatureException`` modern ARS path (most services)
``SignatureDoesNotMatch``     observed in awsquery services
``AuthFailure``               EC2
``RequestTimeTooSkewed``      S3
``AccessDeniedException``     a handful of services
============================= ===============================

When a clock skew error is identified as retryable, the client adjusts the
signing timestamp as specified in the clock skew correction specification before
retrying. Clock skew retries consume retry quota (``RETRY_COST``) and count
toward ``MAX_ATTEMPTS``.

.. _retry-strategies-invalid-credential-errors:

Invalid Credential Errors
-------------------------

Several clients maintain a set of errors that could indicate expired
credentials. When this is detected some clients attempt to refresh temporary
credentials (if being used) and then retry the request. Clients that have this
behavior **MUST** continue to preserve this behavior, except for modeled errors
as described below.

The following error codes are invalid credential errors. To simplify
implementations, only the Error Code should be used to determine if an error is
an invalid credential error. The HTTP status code varies by service and should
not be used for matching.

========================= ===========
Error Code                Status Code
========================= ===========
``ExpiredToken``          403, 400
``ExpiredTokenException`` 403, 400
========================= ===========

An error with one of these codes is an invalid credential error only when the
operation that was called does not model it. Clients that cannot determine this
per operation **MUST** treat the error as modeled if the service models it for
any operation. This matches the invalidation trigger in the :doc:`credential refresh
behavior specification </aws/identity-resolvers/credential-refresh>`.
A client that already refreshes credentials and retries on these errors **MUST
NOT** do so for a modeled error.

Clients **SHOULD** retry these errors only when they support both credential
invalidation as specified in the :doc:`credential refresh behavior
specification </aws/identity-resolvers/credential-refresh>` and
per-attempt identity resolution, rather than reusing the identity from the first
attempt. Otherwise the retry would always be signed with the same rejected
credentials and could not succeed.

.. _retry-strategies-modeled-retries:

Modeled Retries
---------------

In addition to the error codes mentioned above, a service can mark exceptions as
retryable using the ``retryable`` trait. This trait indicates that a client
should retry this exception. In addition, this trait can also apply a
``throttling`` property on the trait that denotes that the error is a throttling
error, and subject to the congestion control throttling, in addition to being a
retryable error.

.. _retry-strategies-smithy:

Smithy
~~~~~~

The ``retryable`` trait is part of the Smithy spec:
https://smithy.io/2.0/spec/behavior-traits.html#retryable-trait

Below is an example of a Smithy error that is modeled as retryable:

::

   @error("server")
   @retryable
   @httpError(503)
   structure ServiceUnavailableError {}

   @error("client")
   @retryable(throttling: true)
   @httpError(429)
   structure ThrottlingError {}

.. _retry-strategies-retry-quotas:

Retry Quotas
============

Retry quotas are mechanism to prevent retries that are unlikely to succeed. This
specification does not specify the scope of the retry quota. For some clients,
each client has its own retry quota, and some clients have a retry quota per
each service endpoint. The scope of the retry quota is dependent on each
client's best practices.

The retry quota starts with a number of retry tokens, ``INITIAL_RETRY_TOKENS``.
The number of retry tokens can never exceed ``INITIAL_RETRY_TOKENS``. Whenever a
client attempts a retry, for any reason, it retrieves a retry token from the
quota. Retrieving a retry token decrements the total amount of retry tokens by
``RETRY_COST``. Once a retry token has been retrieved the client is allowed to
retry the request (after the appropriate delays previously specified). If the
tokens available is less than the amount the client is attempting to retrieve,
then the client is not able to retrieve a retry token, and **MUST NOT** retry
the request. Note that the retry quota does not affect the initial HTTP request,
only subsequent retry requests.

If the client operation invocation is successful, then the original amount of
quota acquired from the last retry is returned back to the quota. If the client
operation invocation is not successful, then no retry tokens are returned back
to the quota.

In the event of a throttling error, the client **MUST** attempt to retrieve
``THROTTLING_RETRY_COST`` instead of ``RETRY_COST``. It subsequently returns
``THROTTLING_RETRY_COST`` when the client operation invocation succeeds.

If a client operation invocation succeeds without requiring a retry request,
then the retry token balance is incremented by ``NO_RETRY_INCREMENT``.

Any attempts to return tokens back to the retry quota that would result in
exceeding ``INITIAL_RETRY_TOKENS`` must be truncated to ensure this value is not
exceeded.

The retry quota **MUST** use these default values:

- ``INITIAL_RETRY_TOKENS`` - 500
- ``RETRY_COST`` - 14
- ``NO_RETRY_INCREMENT`` - 1
- ``THROTTLING_RETRY_COST`` - 5

The following is pseudocode for acquiring from the retry quota:

::

   _RetryQuotaInitialize()
     max_capacity = INITIAL_RETRY_TOKENS
     available_capacity = INITIAL_RETRY_TOKENS


   # Acquiring tokens from the retry quota
   HasRetryQuota(response)
     if is_throttle_error(response)
       capacity_amount = THROTTLING_RETRY_COST
     else
       capacity_amount = RETRY_COST

     if capacity_amount > available_capacity
       # Unable to acquire capacity.
       return false
     available_capacity = available_capacity - capacity_amount
     # You must also store the value of capacity_amount so it
     # can be given back to the retry quota in the case of success.
     return true


   # Releasing tokens back to the retry quota

   _RetryQuotaRelease(response)
      # capacity_amount refers to the amount of capacity requested from
      # the last retry.  It can either be RETRY_COST, THROTTLING_RETRY_COST,
      # or unset.
      if IsSuccess(response)
        if capacity_amount is unset
          available_capacity = available_capacity + NO_RETRY_INCREMENT
        else
          available_capacity = available_capacity + capacity_amount

``_RetryQuotaRelease()`` is called during the ``RequestBookkeeping()`` stage.

.. _retry-strategies-client-side-rate-limiting:

Client Side Rate Limiting
=========================

**The section is only relevant for the ``adaptive`` retry mode.**

Client side rate limiting allows clients to slow down the rate at which requests
are sent in order to better accommodate the capacity of services.

The client side rate limiting can delay both the initial request in a client
operation invocation as well as subsequent retry requests. State is kept across
client operation invocations in order to accurately adjust and measure the
sending rate of a client.

The client side rate limiting is injected into two parts of the request
lifecycle. From the high level overview in ``MakeSDKRequest()``, the relevant
steps are:

::

   GetSendToken()
   response = SendHTTPRequest()
   RequestBookkeeping(response)

In ``adaptive`` mode, the complete ``RequestBookkeeping()`` step is defined as:

::

   RequestBookkeeping()
     _RetryQuotaRelease()
     _UpdateClientSendingRate()

and ``GetSendToken()`` is defined as:

::

   GetSendToken()
     _TokenBucketAcquire(1)

The implementation of the client side rate limiting is through a token bucket
with a dynamically changing fill rate and capacity. First, when a client wants
to send a request, the client retrieves a send token. If there is sufficient
capacity (tokens) available, ``GetSendToken()`` immediately returns. If there is
not sufficient capacity, ``GetSendToken()`` either sleeps a certain amount of
time until the rate limiter can retrieve a token from its token bucket or raises
an exception indicating there is insufficient capacity.

Next, whenever a response is received, the client updates the rate limiter based
on whether the response was successful or not. This bookkeeping affects the
capacity available for the sending token bucket. Conceptually if the response
was successful, the capacity and fill rate are increased. If the response was a
throttling response, the capacity and fill rate are decreased. Transient errors
do not affect the rate limiter.

The client side rate limiter has these state variables:

- ``fill_rate`` - The rate at which token are replenished.
- ``max_capacity`` - The maximum capacity allowed in the token bucket.
- ``current_capacity`` - The current capacity of the token bucket.
- ``last_timestamp`` - The last time the token bucket was refilled.
- ``measured_tx_rate`` - The smoothed rate which tokens are being retrieved.
- ``last_tx_rate_bucket`` - The last half second time bucket used.
- ``request_count`` - The number of requests seen within the current time
  bucket.
- ``enabled`` - Boolean indicating if the token bucket is enabled.
- ``last_max_rate`` - The maximum rate when the client was last throttled.
- ``last_throttle_time`` - The last time when the client was throttled.

A token bucket is initialized as follows:

::

   _ClientRateLimitingInitialize()
     fill_rate = unset
     max_capacity = unset
     current_capacity = 0
     last_timestamp = unset
     enabled = false
     measured_tx_rate = 0
     last_tx_rate_bucket = floor(time())
     request_count = 0
     last_max_rate = 0
     last_throttle_time = time()

where ``time()`` is defined a timestamp representing the current time in
seconds, and should include sub second resolution. ``floor()`` is defined as the
mathematical floor or a number, e.g. ``floor(1.2) == 1``.

The token bucket uses these default values:

- ``MIN_FILL_RATE`` - 0.5.
- ``MIN_CAPACITY`` - 1.

Tokens can be retrieved via the token bucket's acquire method. This method is
implemented as follows:

::


   _TokenBucketAcquire(amount)
     # Client side throttling is not enabled until we see a throttling error.
     if not enabled
       return

     _TokenBucketRefill()
     # Next see if we have enough capacity for the requested amount.
     if amount <= current_capacity
       current_capacity = current_capacity - amount
     else
       sleep((amount - current_capacity) / fill_rate)
       current_capacity = current_capacity - amount
     return


   _TokenBucketRefill()
     timestamp = time()
     if last_timestamp is unset
       last_timestamp = timestamp
       return
     fill_amount = (timestamp - last_timestamp) * fill_rate
     current_capacity = min(max_capacity, current_capacity + fill_amount)
     last_timestamp = timestamp

The pseudocode above assumes that a single thread is accessing the token bucket
at a time. For clients that support multithreaded use, they must ensure that the
capacity is never less than zero, potentially checking the capacity again after
sleeping. This is implementation specific depending on how the clients decide to
manage their thread safety.

The client side rate limiter needs to adjust the fill rate (and as a result the
max capacity) of the token bucket based on responses received from a service.
The token bucket can update its state variables as follows:

::

   _TokenBucketUpdateRate(new_rps)
     # Refill based on our current rate before we update to the new fill rate.
     _TokenBucketRefill()
     fill_rate = max(new_rps, MIN_FILL_RATE)
     max_capacity = max(new_rps, MIN_CAPACITY)
     # When we scale down we can't have a current capacity that exceeds our
     # max_capacity.
     current_capacity = min(current_capacity, max_capacity)

The token bucket is initially disabled. When a throttling error is encountered
it is enabled.

::

   _TokenBucketEnable()
     enabled = true

The token bucket slows down a request if needed. ``GetSendToken()`` invokes
``_TokenBucketAcquire(REQUEST_COST)`` with a ``REQUEST_COST`` of 1.

The client also updates the token bucket's fill rate when it receives a response
from the service. The update amount depends on whether the response is a
throttling response. This process relies on being able to measure the current
request rate. The request rate is measured using an exponentially smoothed
average, with the rate being updated in half second buckets.

::

   _UpdateMeasuredRate()
     t = time()
     time_bucket = floor(t * 2) / 2
     request_count = request_count + 1
     if time_bucket > last_tx_rate_bucket
       current_rate = request_count / (time_bucket - last_tx_rate_bucket)
       measured_tx_rate = (current_rate * SMOOTH) + (measured_tx_rate * (1 - SMOOTH))
       request_count = 0
       last_tx_rate_bucket = time_bucket

``SMOOTH`` has a default value of ``0.8``.

Using the measured request rate from the client, the process of updating the max
sending rate uses a modified CUBIC algorithm.

In addition, there are two constants used to control the throttling updates:

- ``BETA`` - How much to scale back after receiving a throttling response
- ``SCALE_CONSTANT`` - Controls how aggressively the client scales up after
  being throttled.

The default values for ``BETA`` is 0.7 and the default value for
``SCALE_CONSTANT`` is 0.4.

The client rate limiter is updated during the request bookkeeping process as
follows.

::

   _UpdateClientSendingRate(response)
     _UpdateMeasuredRate()

     if IsThrottlingError(response)
       if not enabled
         rate_to_use = measured_tx_rate
       else
         rate_to_use = min(measured_tx_rate, fill_rate)

       # The fill_rate is from the token bucket.
       last_max_rate = rate_to_use
       _CalculateTimeWindow()
       last_throttle_time = time()
       calculated_rate = _CUBICThrottle(rate_to_use)
       TokenBucketEnable()
     else
       _CalculateTimeWindow()
       calculated_rate = _CUBICSuccess(time())

     new_rate = min(calculated_rate, 2 * measured_tx_rate)
     _TokenBucketUpdateRate(new_rate)

   _CalculateTimeWindow()
     # This is broken out into a separate calculation because it only
     # gets updated when last_max_rate change so it can be cached.
     _time_window = ((last_max_rate * (1 - BETA)) / SCALE_CONSTANT) ^ (1 / 3)

   _CUBICSuccess(timestamp)
     dt = timestamp - last_throttle_time
     calculated_rate = (SCALE_CONSTANT * ((dt - _time_window) ^ 3)) + last_max_rate
     return calculated_rate

   _CUBICThrottle(rate_to_use)
     calculated_rate = rate_to_use * BETA
     return calculated_rate

From the calculation above, whenever the client is throttled, its maximum
sending rate is reduced by 0.7, or 70%. For a successful response, the client
increases its send rate according to the cubic function above. The rate passed
to the token bucket (``new_rate``) is capped at twice the client's measured send
rate.

.. _retry-strategies-retry-configuration:

Retry Configuration
===================

Clients support two retry configuration values: max attempts and the retry mode.

The max attempts value specifies how many HTTP requests a client should make for
a single client operation invocation before giving up. This configuration value
is independent of the retry mode and is supported in every mode. It is a
positive integer. If this value is not provided, then it has the following
default values:

- ``standard`` - 3
- ``adaptive`` - 3

The retry mode specifies which retry algorithm to use. The ``standard`` and
``adaptive`` mode are defined in this specification.

.. _retry-strategies-configuration-precedence:

Configuration Precedence
------------------------

Several clients support customers providing their own retry handlers. A custom
retry handler has the highest precedence.

Clients allow for configuration that can be specified when configuring a client.
Both the client configuration mechanism and the naming of the client
configuration is not consistent. This specification does not require any
specific naming for client configuration, but clients should allow for both the
retry mode and the max attempts values to be specified through client
configuration.

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `retry-adaptive-cubic-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/retry-strategies/tests/retry-adaptive-cubic-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/retry-strategies/tests/retry-adaptive-cubic-tests.schema.json>`__:
  The CUBIC calculations of the adaptive retry mode, as inputs and outputs of _CUBICSuccess() and _CUBICThrottle() with BETA = 0.7 and SCALE_CONSTANT = 0.4. 2 tests.
* `retry-adaptive-sending-rate-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/retry-strategies/tests/retry-adaptive-sending-rate-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/retry-strategies/tests/retry-adaptive-sending-rate-tests.schema.json>`__:
  The client sending rate of the adaptive retry mode, as the results of _UpdateClientSendingRate() for a sequence of responses. 1 test.
* `retry-standard-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/retry-strategies/tests/retry-standard-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/retry-strategies/tests/retry-standard-tests.schema.json>`__:
  Retry behavior of the standard retry mode for a sequence of responses to one client: retry decisions, delays, the retry quota and long-polling backoff. 21 tests.
