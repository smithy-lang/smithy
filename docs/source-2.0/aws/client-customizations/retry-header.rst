.. _aws-client-customizations-retry-header:

=========================
Retry information headers
=========================

This specification defines headers that AWS SDKs add to all HTTP requests they
generate. These headers allow services to better understand the retry behavior
of the AWS SDKs as well as fast fail requests based on these headers.

Terms used in this specification:

- **SDK operation invocation** - This corresponds to a single logical request
  from an AWS SDK. In the low level AWS SDK clients that map directly to
  operations defined in a service model. This usually maps to a single method
  invocation from an AWS SDK client.
- **HTTP Request** - A single HTTP request sent as part of an SDK operation
  invocation. An SDK operation invocation may correspond to several HTTP
  requests if retries are necessary.

AWS SDKs include two headers in every request.

.. _aws-client-customizations-retry-header-amz-sdk-invocation-id:

amz-sdk-invocation-id
=====================

The first header is the ``amz-sdk-invocation-id`` header. This header is an
opaque string unique to every SDK operation invocation. Any additional HTTP
requests associated with an SDK operation invocation should use the same
``amz-sdk-invocation-id``.

The value of this header is a Universally Unique Identifier (UUID) as defined in
`RFC 4122 <https://tools.ietf.org/html/rfc4122>`__. This value SHOULD be a
version 4 UUID (https://tools.ietf.org/html/rfc4122#section-4.4), but any
version described in RFC 4122 is acceptable provided it is unique for every SDK
operation invocation.

.. _aws-client-customizations-retry-header-amz-sdk-request:

amz-sdk-request
===============

The second header is the ``amz-sdk-request`` header. This includes information
about each HTTP request the AWS SDK generates. This value is regenerated for
every HTTP request sent by the AWS SDK.

The syntax for this header is is defined as an ABNF grammar (`RFC
5234 <https://tools.ietf.org/html/rfc5234>`__):

::

   request-header = "amz-sdk-request:" OWS request-string OWS
   request-string = request-pair *( ";" SP request-pair )
   request-pair   = request-name "=" request-value
   request-name   = token
   request-value  = token

   # token and OWS are defined in RFC 7239, Appendix B
   OWS            = *( SP / HTAB )
   token          = 1*tchar
   tchar          = "!" / "#" / "$" / "%" / "&" / "'" / "*" / "+" / "-" / "." /
                    "^" / "_" / "`" / "|" / "~" / DIGIT / ALPHA

This specification defines the following request pairs:

::

   request-pair =/ ("ttl=" utcdate) / 
                   ("attempt=" (1*DIGIT) /
                   ("max=" (1*DIGIT)

.. _aws-client-customizations-retry-header-ttl:

ttl
===

The ``ttl`` request pair is defined as the approximate time in which the client
will stop waiting for a response from the server. A service may use this value
to discard requests with an expired ttl. This avoids wasted work on the service
side.

This is an approximate value. Each AWS SDK calculates this value based on the
restrictions and limitations of the platforms and libraries used. If this value
cannot be accurately calculated, it SHOULD be omitted. This value should be
omitted for streaming operations. Below is a recommended implementation for
calculating this value.

For any non-streaming operations, the ``ttl`` value can be calculated as
follows:

::

   ttl = current_time + socket_read_timeout + estimated_skew

The ``current_time`` is the current time of the client generating the SDK
operation invocation.

The ``socket_read_timeout`` is the configured read timeout of the underlying
socket associated with the HTTP connection used for the SDK operation
invocation.

The ``estimated_skew`` is the estimated clock skew of the server. The
``estimated_skew`` calculation is defined in the next section. Calculating this
value requires that the client has received at least one response from the
service so the ``ttl`` SHOULD be omitted for the initial request.

Once the value of the the client ``ttl`` is calculated, it's serialized as a UTC
timestamp using the same format as the ``X-Amz-Date`` header used for SigV4
signatures. This timestamp is formatted using this
`strftime <http://man7.org/linux/man-pages/man3/strftime.3.html>`__ format
string:

::

   # strftime format:
   '%Y%m%dT%H%M%SZ'

   # Also maps to this format:
   YYYYmmddTHHMMSSZ

For example, ``20190521T195215Z`` would represent May 21, 2019 at 19:52:15 UTC.

.. _aws-client-customizations-retry-header-calculating-estimated-skew:

Calculating Estimated Skew
==========================

The estimated skew factors in any clock skew from the service along with any
network latency. This provides a more accurate value for the ``ttl``, which
should represent when the client will stop waiting for a request.

Let ``ts`` be the timestamp of the ``Date`` header from an HTTP response
returned from a service. Let ``tr`` be the local timestamp that a client
received the response from a service. For a given request ``i``, the clock skew
``s`` can be calculated using:

::

   skew_i = ts_i-1 - tr_i-1

which is the difference between the ``Date`` header from the service's response
and the local time at which the client received the response. This time
represents both the time difference between the client and server due to clock
differences as well as the network latency for sending a response from the
service to the client. If we assume that the round trip time is symmetrical
(which is an assumption made by NTP), then this properly accounts for the time
from when a client has sent a request and started its read timeout compared to
when a service needs to sends its response so the client receives it before its
read timeout expires.

.. _aws-client-customizations-retry-header-attempt:

attempt
=======

The ``attempt`` value is used to denote the current attempt number associated
with the SDK operation invocation. Note that this is the (1-based) attempt
number, not the number of retries.

.. _aws-client-customizations-retry-header-max:

max
===

The ``max`` key is used to denote the max number of attempts associated with the
SDK operation invocation. There are cases where this value cannot be computed
(such as a customer using a custom retry handler). This value should be omitted
if it is not known.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `retry-header-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/retry-header-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/retry-header-tests.schema.json>`__:
  The amz-sdk-invocation-id and amz-sdk-request headers of a sequence of HTTP requests from one client. 3 tests.
