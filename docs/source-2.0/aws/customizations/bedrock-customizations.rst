.. _aws-customizations-bedrock-customizations:

==========================
AWS Bedrock Customizations
==========================

.. _aws-customizations-bedrock-customizations-services:

Services
========

+-----------------+----------------------------------------------------------------------------------------------------------------------------------------+
| SDK ID          | Service shape ID                                                                                                                       |
+=================+========================================================================================================================================+
| Bedrock         | `com.amazonaws.bedrock#AmazonBedrockControlPlaneService <https://github.com/aws/api-models-aws/tree/main/models/bedrock>`__            |
+-----------------+----------------------------------------------------------------------------------------------------------------------------------------+
| Bedrock Runtime | `com.amazonaws.bedrockruntime#AmazonBedrockFrontendService <https://github.com/aws/api-models-aws/tree/main/models/bedrock-runtime>`__ |
+-----------------+----------------------------------------------------------------------------------------------------------------------------------------+

.. region-begin: aws-customizations-bedrock-customizations-bedrock-environment-token-provider

.. _aws-customizations-bedrock-customizations-environment-bearer-token:

Environment bearer token
========================

Customization ID: ``aws.bedrock.environmentBearerToken``

AWS SDKs source a Bearer token for the service from an environment variable. The
generic rule is that the default token provider chain has no source that reads a
Bearer token from an environment variable. Test cases:
``valid-service-specific-token``, ``token-for-a-different-service``,
``auth-scheme-preference-in-environment``,
``explicit-token-provider-takes-precedence``, ``empty-token``.

.. _aws-customizations-bedrock-customizations-terms:

Terms
-----

- ``Bearer token`` - An access token set in an HTTP request header as described
  in Section 2.1 of `RFC-6750 <https://datatracker.ietf.org/doc/html/rfc6750>`__
- ``Environment`` - Refers generically to the runtime environment of the AWS SDK
- ``Environment variable`` - Refers to any supported source of environment
  variables (e.g. system environment, JVM system properties, etc)
- ``System environment variable`` - Refers specifically to system/process
  environment variables

.. _aws-customizations-bedrock-customizations-customization-scope:

Customization scope
-------------------

This customization **MUST** be applied by default to any service that uses the
SigV4 service signing name of ``bedrock`` AND has the
``smithy.api#httpBearerAuth`` trait applied to its model.

- Smithy-based AWS SDKs **SHOULD** use the ``name`` property of the
  `aws.auth#sigv4
  trait <https://smithy.io/2.0/aws/aws-auth.html#aws-auth-sigv4-trait>`__ to
  determine this.

.. _aws-customizations-bedrock-customizations-behavior:

Behavior
--------

AWS SDKs **MUST** implement a customization to support sourcing Bearer tokens
from an environment variable specific to the target service (the name of the
variable is defined in Environment variable naming).

If the target environment variable for the service is set, the customization
**MUST** behave as follows:

1. Configure the auth scheme resolver to prefer the
   ``smithy.api#httpBearerAuth`` scheme (see "Manual auth schemes configuration"
   in the :doc:`multi auth and SigV4a specification </aws/aws-auth>`).
2. Configure a token provider, as the :doc:`token providers
   specification </additional-specs/bearer-token-resolvers/token-identities>`
   describes it, that extracts the token from the target environment variable
   for the service.

If the target environment variable is not set, the customization should do
nothing.

Customers **MUST** be able to override the behavior of this customization (i.e.
explicit service specific config provided by the user in code should still take
precedence over defaults as specified in the configuration values
specification).

Some AWS SDKs support more than one form of environment variable (e.g. JVM
system properties or .NET SDK store). For these AWS SDKs they **SHOULD**
implement the token provider as a chain following their normal precedence rules.

.. _aws-customizations-bedrock-customizations-token-validation:

Token validation
----------------

AWS SDKs with existing precedent for treating empty configurations ("") as unset
can ignore this section.

All other AWS SDKs **MUST** ensure provided tokens contain 1 or more characters.
An empty string raises an exception informing the customer the AWS SDK cannot
construct a valid Bearer Auth header with what's been provided. No other
validation should be performed on the token.

.. _aws-customizations-bedrock-customizations-environment-variable-naming:

Environment variable naming
---------------------------

- Smithy-based AWS SDKs **MUST** use the ``name`` property of the
  `aws.auth#sigv4
  trait <https://smithy.io/2.0/aws/aws-auth.html#aws-auth-sigv4-trait>`__.

In priority order, as the configuration values specification defines, the keys
for this parameter are:

+-------------------------+--------------------------------+-------------------------+
| Source                  | Key                            | Requirement level       |
+=========================+================================+=========================+
| JVM system properties   | ``aws.bearerToken<SERVICE>``   | **MUST** (JVM AWS       |
|                         |                                | SDKs/tools only)        |
+-------------------------+--------------------------------+-------------------------+
| System Environment      | ``AWS_BEARER_TOKEN_<SERVICE>`` | **MUST**                |
| variables               |                                |                         |
+-------------------------+--------------------------------+-------------------------+
| SDK Store               | ``AwsBearerToken<SERVICE>``    | **SHOULD** (.NET AWS    |
|                         |                                | SDKs/tools only)        |
+-------------------------+--------------------------------+-------------------------+

.. _aws-customizations-bedrock-customizations-system-environment-variables:

System environment variables
~~~~~~~~~~~~~~~~~~~~~~~~~~~~

The name of the environment variable **MUST** be in the form
``AWS_BEARER_TOKEN_<SERVICE>`` where ``<SERVICE>`` is a canonical representation
of the service derived from a standardized transformation of the SigV4 service
signing name from the API model. This transformation **MUST** replace any spaces
or dashes (``-``) with underscores (``_``) and uppercase all letters.

.. _aws-customizations-bedrock-customizations-jvm-system-properties:

JVM system properties
~~~~~~~~~~~~~~~~~~~~~

The name of the JVM system property **MUST** be in the form
``aws.bearerToken<SERVICE>`` where ``<SERVICE>`` is a canonical representation
of the service derived from a standardized transformation of the SigV4 service
signing name from the API model. This transformation **MUST** lowercase all
letters, split the string on spaces or dashes (``-``), uppercase the first
letter of each string from the split, and finally join the result back together.

.. _aws-customizations-bedrock-customizations-net-sdk-store-properties:

.NET SDK store properties
~~~~~~~~~~~~~~~~~~~~~~~~~

The name of the .NET SDK store property **MUST** be in the form
``AwsBearerToken<SERVICE>`` where ``<SERVICE>`` is a canonical representation of
the service derived from a standardized transformation of the SigV4 service
signing name from the API model. This transformation **MUST** lowercase all
letters, split the string on spaces or dashes (``-``), uppercase the first
letter of each string from the split, and finally join the result back together.

.. _aws-customizations-bedrock-customizations-examples:

Examples
~~~~~~~~

+---------------+------------+--------------------------+------------------------+-----------------------+
| SigV4 Service | Service ID | System Environment       | JVM System Property    | .NET SDK Store        |
| Name          |            | Variable                 |                        |                       |
+===============+============+==========================+========================+=======================+
| bedrock       | Bedrock    | AWS_BEARER_TOKEN_BEDROCK | aws.bearerTokenBedrock | AwsBearerTokenBedrock |
+---------------+------------+--------------------------+------------------------+-----------------------+

.. region-end: aws-customizations-bedrock-customizations-bedrock-environment-token-provider

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `bedrock-environment-token-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/bedrock-environment-token-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/customizations/tests/bedrock-environment-token-tests.schema.json>`__:
  The token a Bedrock client resolves from the environment variables of the process. 5 tests.
