.. _aws-client-customizations-user-agent:

==========
User agent
==========

This specification standardizes the telemetry fields of the ``User-Agent``
header that AWS SDKs send, which track how customers use the AWS SDKs and Tools.

Terms used in this specification:

- **High Level Library** - A high level library is built on top of a generated
  service client that provides a high level abstraction to access the services

  - eg: Dynamodb Mapper, S3 transfer manager

- **Utility** - A utility is served as a helper method to access the services

  - eg: paginators, waiters.

- **Feature** - This corresponds to a feature supported in the AWS SDKs. This
  could be a high level library or a utility.
- **Framework** - This corresponds to a framework that provides a platform or
  solves a problem, and it loads and uses an AWS SDK. Examples: Chalice, Spring
  Boot
- **Modular Service Client** - This applies to the service clients that are
  modular. Modular service clients might have different versions than the one in
  the core module.
- **Configuration** - This applies to an AWS SDK configuration that can be set
  via environment variables, config file, etc, eg: retry mode.

.. _aws-client-customizations-user-agent-user-agent-header:

User Agent Header
=================

AWS SDKs MUST use the following syntax for the UA string. The syntax complies
with `RFC7231 <https://www.rfc-editor.org/rfc/rfc9110#section-10.1.5>`__ and
uses an ABNF grammar (`RFC5234 <https://www.rfc-editor.org/rfc/rfc5234>`__). The
UA string is case insensitive.

::

   sdk-ua-header        = "user-agent:" OWS ua-string OWS
   ua-pair              = ua-name ["#" ua-value]
   ua-name              = token_no_hash
   ua-value             = token
   version              = token
   name                 = token
   service-id           = token
   sdk-name             = java / ruby / php / dotnet / kotlin / rust / js / cpp / go / go-v2 / swift
   special-sdk-name     = boto3 / botocore / aws-sdk-ruby3 / aws-cli / awspowershell[.common / .netcore] / aws-sdk-dotnet-( 35 / 45 / coreclr )
   os-family            = windows / linux / macos / android / ios / watchos / tvos / visionos / other
   additional-metadata  = "md/" ua-pair
   sdk-metadata         = ("aws-sdk-" sdk-name "/" version) / (special-sdk-name "/" version) *(RWS additional-metadata)
   api-metadata         = "api/" service-id "#" version
   ua-metadata          = "ua/2.1"
   os-metadata          = "os/" os-family ["#" version] *(RWS additional-metadata)
   language-metadata    = "lang/" language "#" version *(RWS additional-metadata)
   env-metadata         = "exec-env/" name
   business-metrics     = "m/" metric_id *(comma metric_id)
   metric_id            = 1*m_char
   m_char               = DIGIT / ALPHA / "+" / "-"
   comma                = ","
   framework-metadata   = "lib/" name ["#" version] *(RWS additional-metadata)
   appId                = "app/" name
   ua-string            = sdk-metadata RWS
                          ua-metadata RWS
                          [api-metadata RWS]
                          os-metadata RWS
                          language-metadata RWS
                          [env-metadata RWS]
                                 ; ordering is not strictly required in the following section
                          [business-metrics RWS]
                          [appId RWS]
                          *(framework-metadata RWS)

   # New metadata field MUST follow this format:
   prefix               = token
   metadata             = prefix "/" ua-pair

   # token, RWS and OWS are defined in [RFC 7230](https://tools.ietf.org/html/rfc7230)
   OWS                 = *( SP / HTAB )
                       ; optional whitespace
   RWS                 = 1*( SP / HTAB )
                       ; required whitespace
   token               = 1*tchar
   tchar               = "!" / "#" / "$" / "%" / "&" / "'" / "*" / "+" / "-" / "." /
                         "^" / "_" / "`" / "|" / "~" / DIGIT / ALPHA
   token_no_hash       = 1*tchar_no_hash
   tchar_no_hash       = "!" / "$" / "%" / "&" / "'" / "*" / "+" / "-" / "." /
                         "^" / "_" / "`" / "|" / "~" / DIGIT / ALPHA

Example:

::

   aws-sdk-java/2.15.2 ua/2.1 os/macos#10.13.6 lang/java#1.8.0_265 md/OpenJDK_64-Bit_Server_VM_25.265-b01 md/vendor#Amazon.com_Inc. md/http#crt md/io#async exec-env/lambda m/A,Ed

The above example can be parsed as the following json.

.. code:: json

   {
     "aws-sdk-java": "2.15.2",
     "os": {
       "macos": "10.13.6"
     },
     "lang": {
       "java": "1.8.0_265"
     },
     "md": {
       "OpenJDK_64-Bit_Server_VM_25.265-b01":"",
       "vendor":"Amazon.com_Inc.",
       "http": "crt",
       "io": "async"
     },
     "exec-env": "lambda",
     "m": "A,Ed"
   }

.. _aws-client-customizations-user-agent-sdk-cli-metadata:

SDK/CLI metadata
----------------

AWS SDKs MUST include the SDK/CLI name and version number pair following the
``sdk-metadata`` format.

Example: ``aws-sdk-java/2.15.2``

.. _aws-client-customizations-user-agent-user-agent-metadata:

User Agent Metadata
-------------------

AWS SDKs MUST version the User Agent string using the format ``ua/2.1``.

.. _aws-client-customizations-user-agent-api-metadata:

API metadata
------------

For modular service clients, API metadata MUST be included following this
format: ``api/service-id "#" version``.

The ``service-id`` field MUST be transformed from the :doc:`Service
ID </aws/aws-core>` by replacing spaces with underscores. It is case
sensitive. The version field is an opaque version number for languages that
independently version service clients within their language's dependency
modeling.

Example: ``api/api_gateway#1.2.3``

.. _aws-client-customizations-user-agent-os-metadata:

OS metadata
-----------

OS metadata MUST be added to the ``User-Agent`` header. AWS SDKs SHOULD retrieve
the OS name from the environment, map it to the standardized OS names and use
the mapped name as the OS name except for the following scenarios:

- If introspection of host OS is not possible, "os/other" SHOULD be used
- If the host OS cannot be mapped to the standard list, "os/other" SHOULD be
  used and the original name should be added as the additional metadata

Example

- ``os/macos#10.13.6``
- ``os/linux`` (OS version cannot be introspected)
- ``os/other`` (host OS cannot be introspected)
- ``os/other md/foobar#1.2.3`` (host OS cannot be mapped)
- ``os/linux md/arch#x86_64``

Only OS name and version should be included. AWS SDKs SHOULD include
architecture as metadata. AWS SDKs MUST NOT add sensitive information such as
the host IP. Simulator OS MUST be mapped to ``other`` with additional metadata
attached.

.. _aws-client-customizations-user-agent-language-metadata:

Language metadata
-----------------

AWS SDKs MUST include the language and version following the format of
``"lang/" language "#" version``. Some AWS SDKs might have additional language
metadata that are worth tracking. For example, in the AWS Java SDK, JDK name and
vendor can help identify the scope of a particular issue and are useful for
troubleshooting. AWS SDKs SHOULD include such information in this header if
applicable.

Example:

::

   lang/java_1.8.0_265 md/OpenJDK_64-Bit_Server_VM_25.265-b01 md/vendor#Amazon.com_Inc.

.. _aws-client-customizations-user-agent-execution-environment-metadata:

Execution environment metadata
------------------------------

Execution environment name can be retrieved from the environment variable
``AWS_EXECUTION_ENV``. The AWS SDK MUST include this in the header if present.

Example: ``exec-env/lambda``

.. _aws-client-customizations-user-agent-framework-metadata:

Framework metadata
------------------

For frameworks owned by the AWS SDKs, framework metadata MUST be included in the
header following this format: ``"lib" / name ["#" version]``. Additional
metadata MAY be appended.

Note that frameworks are NOT features. Some relevant AWS SDK frameworks include
Rails (Ruby) or Chalice.

Example: ``lib/chalice#1.2.3``

.. _aws-client-customizations-user-agent-opaque-client-app-id:

Opaque client app ID
--------------------

Customers can opt-in to provide an App ID that is intended to identify their
applications. App ID can be obtained from environment variable and config file.
Defaults to null. AWS SDKs MUST include it in the header if present. The format
is ``"app/" name``.

The value SHOULD have a maximum length of 50. The AWS SDK must log a warning
message to indicate that the application ID provided exceeds the recommended
maximum length. The warning message MUST be only logged once when the
configuration is resolved.

.. _aws-client-customizations-user-agent-configuration-precedence:

Configuration Precedence
~~~~~~~~~~~~~~~~~~~~~~~~

- client configuration
- environment variables. ``AWS_SDK_UA_APP_ID``
- shared ~/.aws/config file. ``sdk_ua_app_id``

Additional AWS SDK-specific sources of configuration MAY be added. Examples
include Java system properties and .NET App.config.

.. region-begin: aws-client-customizations-user-agent-business-metrics under User Agent Header

.. _aws-client-customizations-user-agent-business-metrics:

Business metrics
----------------

A business metric informs how the AWS SDK business is doing or helps determine
future business direction. For example, the adoption level of a high level
library or the level of usage of a deprecated feature fall under these
categories. These metrics are used at an aggregate level across customers.
Business metrics do not include operational metrics like the number of retries
used in a request or the latency of different modules in the request creation
pipeline.

Metrics are collected until the point of sending the request to AWS services, so
they do not cover the response deserialization path of the AWS SDKs.

The business metrics are sent in the ``m/`` section of the ``User-Agent``
header, using the ``business-metrics`` syntax of the :doc:`User Agent
specification </aws/client-customizations/user-agent>`.

.. _aws-client-customizations-user-agent-business-metrics-metrics-identifiers:

Metrics Identifiers
~~~~~~~~~~~~~~~~~~~

Each business metric SHALL have a human-readable name and a unique identifier
(id).

The metrics ids are in a base64 system with the following characters in the
character set (in the order listed): ``A-Z``, ``a-z``, ``0-9``, ``+``, ``-``. A
metric SHALL be assigned the smallest id that is available next in the base64
numbering system starting from an initial id of ``A`` for the first metric. The
64th metric has identifier ``-``, followed by the 65th metric with identifier
``AA`` and the 66th metric with identifier ``AB``.

The max id supported SHALL be capped at ``Ed`` (350 ids). This prevents the size
of the metrics after encoding from going over 1KiB (1024 bytes) in the worst
case. The encoding format is covered in a later
`section <#metrics-list-encoding>`__.

.. _aws-client-customizations-user-agent-business-metrics-metrics-list:

Metrics List
~~~~~~~~~~~~

Metrics MUST be captured by their metric ids. Only boolean metric types MUST be
captured. If the event associated with a metric occurs then the corresponding
metric id MUST be added to a comma separated list. Absence of the metric id in
the list could either mean the associated event didn't occur or the particular
version of the AWS SDK or AWS SDK plugin hasn't started capturing the metric
yet.

As an example if a request references S3 Express bucket ("A") and the request is
a retry using Adaptive Retry strategy ("B") then the metrics list SHOULD
logically look like below (order of the elements in the list do not matter)

::

   "A", "B"

.. _aws-client-customizations-user-agent-business-metrics-metrics-list-encoding:

Metrics List Encoding
~~~~~~~~~~~~~~~~~~~~~

The metrics list MUST be encoded as a comma separated list of feature ids
without any spaces around commas and spaces or quotes around feature ids. For
the running example, this looks as follows: ``A,B``

The comma separated list MUST be less than or equal to 1KiB (1024 bytes) in size
to limit the number of bytes sent to capture business metrics. There SHOULD be a
check that this is the case and if not the string MUST be truncated to be less
than or equal to 1KiB in size. The truncation MUST happen all the way back to
the character before the last comma. For example in order to truncate
``A,10BC,E`` to be less than or equal to 5 characters long, the partial digits
of 10BC which could fit in the 5 characters limit are also dropped. The result
is ``A`` rather than ``A,10B``.

.. _aws-client-customizations-user-agent-business-metrics-sending-metrics-list-to-aws:

Sending Metrics List to AWS
~~~~~~~~~~~~~~~~~~~~~~~~~~~

The encoded metrics list MUST be sent as part of the ``User-Agent`` header. The
encoded string MUST be added to the header under the section ``m/`` (metrics).
The ``User-Agent`` version should be set to at least 2.1 when this section is
set. The code setting the ``User-Agent`` string MUST be exercised right before
sending the request to AWS so that metrics are recorded right until that point.
As a note, the ``User-Agent`` header is not part of the SigV4 signed headers and
can be modified even after the request is signed.

For example, ``User-Agent`` string with metrics list ``["A", "B"]`` encoded
looks as follows.

::

   aws-sdk-php/3.218.1 ua/2.1 os/linux#4.14.294-220.533.AMZN2.X86_64 lang/php#8.0.13 exec-env/aws_ecs_fargate m/A,B

.. region-end: aws-client-customizations-user-agent-business-metrics

.. _aws-client-customizations-user-agent-validation:

Validation
==========

.. _aws-client-customizations-user-agent-allowed-characters:

Allowed characters
------------------

The allowed characters are:

::

   "!" / "#" / "$" / "%" / "&" / "'" / "*" / "+" / "-" / "." /
   "^" / "_" / "`" / "|" / "~" / DIGIT / ALPHA / "/"

AWS SDKs MUST validate the UA string and sanitize illegal characters by
substituting them with a hyphen.

For example: ``Java_HotSpot_(TM)_64-Bit_Server_VM`` contains ``(`` and ``)``,
which are illegal characters. It should be sanitized to
``Java_HotSpot_-TM-_64-Bit_Server_VM``.

.. _aws-client-customizations-user-agent-recommended-user-agent-implementation:

Recommended User Agent Implementation
=====================================

AWS SDKs SHOULD expose a configuration setting to allow users and third-party
libraries to easily add UA suffix.

AWS SDKs MUST NOT expose settings to allow users to override the entire UA
string directly.

The AWS SDK should compile the SDK UA string first and then append metadata
configured on the request.

.. _aws-client-customizations-user-agent-ua-string-length:

UA String Length
================

This specification does not define a length limit of the AWS SDK UA string. A
large UA string may have performance implications, which can negatively impact
latency sensitive applications. AWS SDKs SHOULD ensure that the UA header does
not grow too large. The product identifiers for additional metadata SHOULD be
brief and concise, and AWS SDKs SHOULD limit generated metadata to what is
necessary to identify the product.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `user-agent-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/user-agent-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/user-agent-tests.schema.json>`__:
  The User-Agent header that AWS SDKs send: its format, including the business metrics section, and where the app ID comes from. 5 tests.
