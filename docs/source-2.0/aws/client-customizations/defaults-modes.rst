.. _aws-client-customizations-defaults-modes:

==============
Defaults modes
==============

This specification defines defaults modes: predefined recommended defaults for
AWS SDK configuration, tailored to common usage patterns. A defaults mode
configuration determines how the defaults are resolved.

The specification is broken down into five sections:

1. **Defaults Mode Configuration** - This section describes the configuration
   for the smart defaults.
2. **AWS SDK Defaults Resolution** - This section describes the resolved default
   values for each defaults mode.
3. **Auto Mode** - This section describes how the AWS SDKs should discover the
   environment and apply the defaults.
4. **Backwards Compatibility** - This sections explains the backwards
   compatibility of the default values.
5. **AWS SDK Configuration Precedence** - This section describes the priorities
   of the configuration values specified from different places.

.. _aws-client-customizations-defaults-modes-defaults-mode-configuration:

Defaults Mode Configuration
===========================

Based on the provided defaults mode, the AWS SDK chooses the optimized AWS SDK
default configuration. The supported modes are listed below. It is recommended
to retrieve the supported modes from a shared JSON file (see AWS SDK Defaults
Resolution section) instead of hard-coding it.

- **standard -** It provides the enhanced standard defaults without execution
  environment optimization.
- **cross-region** - It is used for applications which call AWS services in a
  different region.
- **in-region** - It is used for applications which call AWS services from
  within the same AWS region.
- **mobile** - It is used for mobile applications
- **auto** - It is an experimental mode that builds on the ``standard`` mode. It
  provides the recommended defaults with optimal settings specific to the
  execution environment auto detected by the AWS SDK.

**Configuration Location**

================= ============= ======== ==================================
Env Var           Config File   Default  Values
================= ============= ======== ==================================
AWS_DEFAULTS_MODE defaults_mode standard see sdk-default-configuration.json
================= ============= ======== ==================================

The values of the defaults mode options are case insensitive. The AWS SDK MUST
fail and provide an error if the provided value is not supported.

**Configuration Precedence**

The standard config precedence used in the AWS SDKs applies to these config
values:

- In code client configuration
- Environment variables
- Shared config/credential file

Additional AWS SDK-specific sources of configuration MAY be added. Examples
include Java system properties and .NET App.config.

.. _aws-client-customizations-defaults-modes-aws-sdk-defaults-resolution:

AWS SDK Defaults Resolution
===========================

This section describes the resolved default for the individual configuration
option.

The AWS SDKs use a JSON file (sdk-default-configuration.json) to resolve the
default values. This file is shared across all AWS SDKs. The AWS SDKs SHOULD
load this file at build time, build the mapping and generate it into static
code. This file SHOULD NOT be accessible to customers. There must be no
supported way for customers to provide alternatives, nor modify.

For any unspecified configuration option, the AWS SDKs MUST continue to use the
existing defaults. If a specific option is not supported in a given AWS SDK, it
MUST be omitted.

**sdk-default-configuration.json schema**

**version** (string, required) the version of the JSON file

**base** (required) contains the configuration values. The timeout values are
the lowest possible defaults. It has the following format

- ``retryMode`` (string): The retry behavior as defined in the :doc:`retry
  specification </additional-specs/retry-strategies/index>`
- ``stsRegionalEndpoints`` (string): It specifies how the AWS SDKs and CLIs
  resolve AWS STS endpoint for ``us-east-1``. See the
  ```AWS::STS::UseGlobalEndpoint`` <https://smithy.io/2.0/aws/rules-engine/built-ins.html#rules-engine-aws-built-ins-sts-use-global-endpoint>`__
  built-in.
- ``s3UsEast1RegionalEndpoints`` (string): It specifies how the AWS SDKs and
  CLIs resolve AWS S3 endpoint for ``us-east-1``. See the
  ```AWS::S3::UseGlobalEndpoint`` <https://smithy.io/2.0/aws/rules-engine/built-ins.html#rules-engine-aws-built-ins-s3-use-global-endpoint>`__
  built-in.
- ``connectTimeoutInMillis`` (integer): The amount of time after making an
  initial connect attempt on a socket, where if the client does not receive a
  completion of the connect handshake, the client gives up and fails the
  operation.
- ``tlsNegotiationTimeoutInMillis`` (integer): An upper limit on how long from
  the time a TLS handshake is allowed to take from the time the CLIENT HELLO
  message is sent to the time the client and server have fully negotiated
  ciphers and exchanged keys.
- ``timeToFirstByteTimeoutInMillis`` (integer): It refers to how long an
  application will attempt to read the first byte over an established, open
  connection after write request before timing out.
- ``httpRequestTimeoutInMillis`` (integer): This timeout measures the time
  between when the first byte is sent over an established, open connection and
  when the last byte is received from the service. If the response is not
  received by the timeout, then the request is considered timed out.
- ``socketReadTimeoutInMillis`` (integer): The maximum amount of time the client
  will wait to receive additional data on an established connection before
  failing the request. Unlike ``httpRequestTimeoutInMillis`` (which bounds the
  entire response), this is a rolling inactivity timeout that resets each time
  data is received, so a slow-but-progressing response continues as long as
  bytes keep arriving.
- ``maxConnectionsPerHost`` (integer): The maximum number of concurrent
  connections the client will open to a single host. Requests beyond this limit
  wait for an in-use connection to return to the pool.

**modes** (required)

Maps the mode name to the modification of configuration options.

- A modification maps a configuration option name to a modifier that describe
  how each option should be modified to accommodate for a given mode. Note that
  for a given configuration option, there can only be one modifier.

  - modifier: a modifier is a union type of the following structure

    - ``multiply`` (float): It specifies the factor to be multiplied by the
      value of the corresponding option under ``base``
    - ``add`` (integer): It specifies the number to be added to the value of the
      corresponding option under ``base``
    - ``override`` (string \| integer): This value overrides the value of the
      corresponding option under ``base``. The type depends on the context - see
      the specific type being overridden in the base for the proper type.

**documentation** (required) contains the documentation for modes and
configuration options

- modes (required) maps the mode name to its corresponding documentation.
- configuration (required) maps each configuration option present in ``base`` to
  its corresponding documentation.

sdk-default-configuration.json example

.. code:: json

   {
       "version": 1,
       "base": {
           "retryMode": "standard",
           "stsRegionalEndpoints": "regional",
           "s3UsEast1RegionalEndpoints": "regional",
           "connectTimeoutInMillis": 1100,
           "tlsNegotiationTimeoutInMillis": 1100,
           "socketReadTimeoutInMillis": 11000,
           "maxConnectionsPerHost": 110
       },
       "modes": {
           "standard": {
               "connectTimeoutInMillis": {
                   "multiply": 2.8
               },
               "tlsNegotiationTimeoutInMillis": {
                   "multiply": 2.8
               }
           },
           "in-region": {
               "connectTimeoutInMillis": {
                   "multiply": 1
               },
               "tlsNegotiationTimeoutInMillis": {
                   "multiply": 1
               }
           },
           "cross-region": {
               "connectTimeoutInMillis": {
                   "multiply": 2.8
               },
               "tlsNegotiationTimeoutInMillis": {
                   "multiply": 2.8
               }
           },
           "mobile": {
               "connectTimeoutInMillis": {
                   "override": 10000
               },
               "tlsNegotiationTimeoutInMillis": {
                   "override": 10000
               }
           }
       },
       "documentation": {
         "modes": {
             "standard": "PLACEHOLDER",
             "in-region": "PLACEHOLDER",
             "cross-region": "PLACEHOLDER",
             "mobile": "PLACEHOLDER",
             "auto": "PLACEHOLDER"
         },
         "configuration": {
             "retryMode": "PLACEHOLDER",
             "stsRegionalEndpoints": "PLACEHOLDER",
             "s3UsEast1RegionalEndpoints": "PLACEHOLDER",
             "connectTimeoutInMillis": "PLACEHOLDER",
             "tlsNegotiationTimeoutInMillis": "PLACEHOLDER",
             "socketReadTimeoutInMillis": "PLACEHOLDER",
             "maxConnectionsPerHost": "PLACEHOLDER"
         }
     }
   }

**Workflow to parse the file and build the configuration resolver**

- Iterate over ``modes``, for each mode

  - Copy the configuration options defaults map from the ``base``
  - Iterate over the modification map entries if present. Note that for a given
    configuration option, there will only be one modifier. The AWS SDKs SHOULD
    raise an error if there are multiple modifiers for an option.

    - ``multiply`` : look up the value for the corresponding option in ``base``
      and multiply it by that amount specified. Result rounding is
      implementation specific
    - ``add``: look up the value for the corresponding option in ``base`` and
      add it to the amount specified
    - ``override``: set the value of the option to the overridden value.

  - Combine all configuration defaults for that mode

- Iterate over ``documentation`` and add documentation for each mode and
  configuration option

**How to resolve the defaults**

Look up the mapping of the provided mode and apply default values

Example: assuming a customer is using S3 client with the following shared config
file.

::

   defaults_mode: in-region

The resolved defaults are as follows.

=============== ======================= ==========================
Connect Timeout TLS Negotiation Timeout useUsEast1RegionalEndpoint
=============== ======================= ==========================
1100ms          1100ms                  TRUE
=============== ======================= ==========================

.. _aws-client-customizations-defaults-modes-auto-mode:

Auto Mode
=========

For ``auto`` mode, the AWS SDKs MUST inspect the environment to find out the
execution runtime and the region in order to determine the mode to be applied,
which will then be used to resolve the defaults. The inspection of the execution
environment MUST NOT be performed more than once per AWS SDK client. The mode
SHOULD be evaluated once the configured region is resolved.

1. Determine if the application is running on a mobile device. This might be
   implemented by retrieving the operating system name from the platform and
   checking to see if it matches with common mobile operating systems such as
   iOS, Android, and Windows phone OS.
2. If it is not mobile or it cannot be determined, check if the application is
   running in an AWS service environment by reading environment variable
   ``AWS_EXECUTION_ENV``. If ``AWS_EXECUTION_ENV`` is not empty, read the
   environment variable ``AWS_REGION`` and then ``AWS_DEFAULT_REGION`` if the
   former is empty.
3. If the region is still not determined, query :doc:`EC2 Instance Metadata
   Service </aws/identity-resolvers/imds>`\ (IMDSv2) if it is not
   disabled. Note that IMDSv2 token MUST be fetched before the query. The AWS
   SDKs are encouraged to disable retry for this query and cache the region to
   avoid the latency.
4. If the region is not empty, compare it with the one resolved by the AWS SDK
   client. The AWS SDKs MUST use ``in-region`` mode if they are the same, and
   ``cross-region`` otherwise.
5. Fallback to ``standard`` mode

Below is the pseudo code for the logic

.. code:: python

   def resolve_auto_mode(env, imds, client):
      # Check if we're on mobile, e.g., in Java, we will check system property "os.name"
       if env.is_mobile():
           return "mobile"

       # We're not on mobile (best we can tell). See if we can determine whether we're an in-region or cross-region client.
       current_region = None
       if not env.var("AWS_EXECUTION_ENV").empty():
           # We're running in an AWS service environment, so we can trust the region environment variables to be the current region, if they're set
           current_region = env.var("AWS_REGION")
           if current_region == None:
               current_region = env.var("AWS_DEFAULT_REGION")

       if current_region == None and env.var("AWS_EC2_METADATA_DISABLED") != "true":
           # We couldn't figure out the region from environment variables. Check IMDSv2
           try:
               current_region = imds.get("/latest/meta-data/placement/region")
           except:
               pass

       # Compare the determined region with the client region
       if region != None:
           if client.region == current_region:
               return "in-region"
           else
               return "cross-region"

       # We don't seem to be mobile, and we couldn't determine whether we're running within an AWS region. Fall back to standard.
       return "standard"

.. _aws-client-customizations-defaults-modes-backwards-compatibility:

Backwards Compatibility
=======================

The backwards compatibility of the default values provided by the defaults modes
is not guaranteed; the values might change over time. This is to ensure
customers who opt into this feature to always get the recommended settings. The
AWS SDKs MUST mention this in the documentation and encourage customers to test
their application before upgrading the AWS SDKs.

.. _aws-client-customizations-defaults-modes-aws-sdk-configuration-precedence:

AWS SDK Configuration Precedence
================================

The settings mentioned in this specification should be populated with the
following chain of priorities individually.

1. Value overridden by customers explicitly at request/client level

   1. In code client configuration
   2. environment variable
   3. shared config/credential file

2. Value vended by the defaults mode at AWS SDK client level defined in this
   specification
3. The legacy default values

The following table demonstrates the resolved values for ``Connect Timeout`` in
different cases.

+---------------------+---------------------+-----------------+----------------+
| In Code Client      | Resolved by         | Legacy Defaults | Resolved Value |
| Configuration       | Defaults Mode at    |                 |                |
|                     | client level        |                 |                |
+=====================+=====================+=================+================+
| 1s                  | 600ms               | 10s             | 1s             |
+---------------------+---------------------+-----------------+----------------+
| Null                | 2s                  | 10s             | 2s             |
+---------------------+---------------------+-----------------+----------------+
| Null                | null                | 1s              | 1s             |
+---------------------+---------------------+-----------------+----------------+

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `defaults-auto-mode-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/defaults-auto-mode-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/defaults-auto-mode-tests.schema.json>`__:
  The mode that the auto defaults mode resolves to for a given environment. 8 tests.
* `defaults-mode-configuration-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/defaults-mode-configuration-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/defaults-mode-configuration-tests.schema.json>`__:
  Which defaults mode is resolved from client configuration, the AWS_DEFAULTS_MODE environment variable and the defaults_mode config file property. 6 tests.
* `defaults-resolution-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/defaults-resolution-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/defaults-resolution-tests.schema.json>`__:
  The defaults each mode resolves for a test sdk-default-configuration.json. 4 tests.
