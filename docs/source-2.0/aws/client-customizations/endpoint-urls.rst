.. _aws-client-customizations-endpoint-urls:

=============
Endpoint URLs
=============

This specification defines how customers configure the endpoint URL that AWS
SDKs use, for all AWS services or for individual AWS services, through
environment variables and the shared configuration file.

This specification defines how AWS SDKs provide service-specific endpoint
configuration. It defines how service-specific endpoint URLs should be read from
environment variables and profiles in the shared configuration file.

.. _aws-client-customizations-endpoint-urls-definitions:

Definitions
===========

- **AWS service identifier:** The unique identifier for a service that is
  exposed in the AWS SDKs and Tools and serves as a reference services across
  AWS SDKs and used for user-facing features. This is defined in the :doc:`service
  identifier specification </aws/aws-core>`.
- **Endpoint URL:** The definition of an endpoint URL comes from the :doc:`endpoint
  rule set
  specification </additional-specs/rules-engine/specification>`. An
  endpoint URL **MUST** minimally be composed of the scheme and host for the
  endpoint. An endpoint URL **MAY** contain an optional path component that can
  contain one or more path segments.

.. _aws-client-customizations-endpoint-urls-configuration-via-environment-variables:

Configuration via environment variables
=======================================

AWS SDKs **MUST** read a customer-provided endpoint URL from an environment
variable. A custom endpoint URL **MUST** be read from a global environment
variable ``AWS_ENDPOINT_URL``, which sets the endpoint for requests for all
services. AWS SDKs **MUST** also read service-specific environment variables,
which sets the endpoint for requests to a specific service. The name of the
environment variable **MUST** be in the form ``AWS_ENDPOINT_URL_<SERVICE>``,
where ``<SERVICE>`` is a canonical representation of the service derived from a
standardized transformation of the service ID from the API model for the
service. The standardized transformation comes from a definition in the :doc:`service
identifier specification </aws/aws-core>`. This transformation
**MUST** replace any spaces in the service ID with underscores and uppercase all
letters. There **MUST** be a one-to-one mapping between AWS service clients
provided by the AWS SDKs and environment variable names. The value of the
environment variable will be the endpoint URL.

.. _aws-client-customizations-endpoint-urls-examples:

Examples
--------

Setting the global environment variable will result in requests for all services
to use the specified endpoint URL:

::

   export AWS_ENDPOINT_URL=http://localhost:4567

DynamoDB has a service ID of “DynamoDB”
(`link <https://github.com/boto/botocore/blob/bcaf618c4b93c067efa0b85d3e92f3985ff60906/botocore/data/dynamodb/2012-08-10/service-2.json#L10>`__).
Hence, the endpoint URL environment variable would be set via the following
environment variable:

::

   export AWS_ENDPOINT_URL_DYNAMODB=http://localhost:5678

As another example, AWS Elastic Beanstalk has a service ID of '“Elastic
Beanstalk”
(`link <https://github.com/boto/botocore/blob/bcaf618c4b93c067efa0b85d3e92f3985ff60906/botocore/data/elasticbeanstalk/2010-12-01/service-2.json#L9>`__).
To set the endpoint for this service, a user would set the following environment
variable:

::

   export AWS_ENDPOINT_URL_ELASTIC_BEANSTALK=http://localhost:5567

Setting a service-specific environment variable **MUST** override any value set
in the global environment variable ``AWS_ENDPOINT_URL``. For example, with the
following environment an AWS SDK **MUST** use the value from the
service-specific environment variable ``AWS_ENDPOINT_URL_DYNAMODB``:

::

   export AWS_ENDPOINT_URL=http://localhost:4567
   export AWS_ENDPOINT_URL_DYNAMODB=http://localhost:5567

.. _aws-client-customizations-endpoint-urls-configuration-via-the-shared-configuration-file:

Configuration via the shared configuration file
===============================================

Profiles configured to use custom endpoint URLS **MUST** use the following
format:

::

   [profile profile-with-services]
   services = dev
   endpoint_url = http://localhost:5567

   [services dev]
   s3 = 
     endpoint_url = https://play.min.io:9000

.. _aws-client-customizations-endpoint-urls-configuring-a-global-endpoint-url:

Configuring a global endpoint URL
---------------------------------

AWS SDKs **MUST** read a custom global endpoint URL from a profile configuration
property named ``endpoint_url``, which sets the endpoint for requests for all
services. This **MUST** behave identically to setting the global endpoint URL
via the ``AWS_ENDPOINT_URL`` environment variable.

.. _aws-client-customizations-endpoint-urls-configuring-service-specific-endpoint-urls:

Configuring service-specific endpoint URLs
------------------------------------------

A profile can be configured to point to a particular configuration section for
AWS services. This corresponds to a type of shared configuration section named
``services``. If the profile contains a ``services`` configuration value, it
**MUST** be used by the AWS SDK to set the endpoint URL. If the specified
``services`` section is not present in the shared configuration file, the AWS
SDK **MUST** raise an exception that the specified section does not exist.

The ``services`` section contains sub-sections with properties for individual
AWS services. The sub-section name **MUST** be in the form of ``<SERVICE> =``,
where ``<SERVICE>`` is a transformation of the AWS service identifier defined by
replacing all spaces with underscores and lowercasing all letters. There
**MUST** be a one-to-one mapping between AWS service clients provided by the AWS
AWS SDKs and ``services`` sub-sections.

AWS SDKs **MUST** read a service-specific endpoint URL from the ``endpoint_url``
property under the service-specific sub-section. AWS SDKs **MUST NOT** read a
global endpoint URL from a ``services`` section. AWS SDKs **MUST NOT** read any
``endpoint_url`` property present in a sub-section of a profile. An endpoint URL
set in a services sub-section **MUST** behave identically to an endpoint URL set
via a services-specific environment variable (``AWS_ENDPOINT_URL_<SERVICE>``).

The syntax for profile sub-sections and for the ``services`` configuration
section is defined in the :doc:`configuration file
specification </aws/client-customizations/config-files>`.

.. _examples-1:

Examples
--------

This example configures the global endpoint URL to use for all services:

::

   [profile dev-global]
   endpoint_url = https://play.min.io:9000

This example uses a ``services`` definition to configure AWS S3 endpoint URL.
The AWS service identifier is ``S3``. Using the specified transformation, the
sub-section name becomes ``s3``. The ``services`` definition is referenced in
the ``profile`` via the ``services`` parameter.

::

   [services s3-minio]
   s3 = 
     endpoint_url = https://play.min.io:9000

   [profile dev-minio]
   services = s3-minio

This example uses a services definition to configure a service-specific endpoint
URL to be used for S3 and a custom global endpoint to be used for all other
services:

::

   [services s3-specific-and-global]
   s3 = 
     endpoint_url = https://play.min.io:9000
     
   [profile dev-s3-specific-and-global]
   endpoint_url = http://localhost:1234
   services = s3-specific-and-global

A single profile can configure an endpoint for more than one service. This
example demonstrates how to set the service-specific endpoint URLs for AWS S3
and AWS Elastic Beanstalk in the same profile. The AWS service identifier for
AWS Elastic Beanstalk is ``Elastic Beanstalk``. Using the specified
transformation, the sub-section name becomes ``elastic_beanstalk``.

::

   # A profile that sets custom endpoints for more than one service
   [services testing-s3-and-eb]
   s3 = 
     endpoint_url = http://localhost:4567
   elastic_beanstalk = 
     endpoint_url = http://localhost:8000

   [profile dev]
   services = testing-s3-and-eb

The service configuration section is reusable in multiple profiles. For example,
two profiles could use the same ``services`` definition while altering other
profile properties:

::

   [services testing-s3]
   s3 = 
     endpoint_url = https://localhost:4567

   [profile testing-json]
   output = json
   services = testing-s3

   [profile testing-text]
   output = text
   services = testing-s3

Specifying the global endpoint URL in the services section **MUST** be ignored.
In the following example, the ``endpoint_url`` in the ``bad-service-definition``
section **MUST NOT** be used and the resolution order (described below) **MUST**
proceed until an endpoint URL can be determined.

::

   [profile testing]
   services = bad-service-definition

   [services bad-service-definition]
   endpoint_url = http://do-not-use.aws/

Specifying service-specific endpoint URLs in the profile **MUST** be ignored. In
the following example, the ``endpoint_url`` in the ``s3`` profile sub-section
**MUST NOT** be used and the endpoint resolution order **MUST** proceed until an
endpoint URL can be determined.

::

   [profile bad-profile]
   region = us-west-2
   s3 = 
     endpoint_url = https://play.min.io:9000/

.. _aws-client-customizations-endpoint-urls-resolution-order:

Resolution order
================

Setting a service-specific endpoint URL via an environment variable or
configuration option is analogous to setting it via a client or configuration
constructor, and **MUST** be treated by the AWS SDK in the same manner.
Service-specific endpoint configuration **MUST** be resolved with an endpoint
URL provider chain with the following precedence:

1. The value provided through code to an AWS SDK or tool via a command line
   parameter or a client or configuration constructor; for example the
   ``--endpoint-url`` command line parameter or the ``endpoint_url`` parameter
   provided to the `Python AWS SDK
   client <https://boto3.amazonaws.com/v1/documentation/api/latest/reference/core/session.html#boto3.session.Session.client>`__.
2. The value provided by a service-specific environment variable.
3. The value provided by the global endpoint environment variable
   (``AWS_ENDPOINT_URL``).
4. The value provided by a service-specific parameter from a ``services``
   definition section referenced in a profile in the shared configuration file.
5. The value provided by the global parameter from a profile in the shared
   configuration file.
6. The value resolved through the methods provided by the AWS SDK or tool when
   no explicit endpoint URL is provided.

If the environment variable or profile configuration value is not specified or
is specified with a blank value, the resolution of the endpoint URL will
continue to the next step defined by the resolution order above. If a non-empty
value is provided, it will be used according to the existing in-code endpoint
configuration logic provided by each individual AWS SDK.

.. _aws-client-customizations-endpoint-urls-configuring-endpoints-in-profiles-using-role-based-credentials:

Configuring endpoints in profiles using role based credentials
==============================================================

If a profile has role based credentials configured through a ``source_profile``
parameter for IAM assume role functionality, the AWS SDK **MUST** retrieve the
services configuration from the profile specified and not those that are chained
to it. For example using the following shared configuration file:

::

   [profile A]
   credential_source = Ec2InstanceMetadata
   endpoint_url = https://profile-a-endpoint.aws/

   [profile B]
   source_profile = A
   role_arn = arn:aws:iam::123456789012:role/roleB
   services = profileB

   [services profileB]
   ec2 = 
     endpoint_url = https://profile-b-ec2-endpoint.aws

If a user specifies profile ``B`` and they are make a call to EC2, the endpoint
**MUST** come from profile B and resolve as
``https://profile-b-ec2-endpoint.aws``. If a user specifies profile ``B`` and
makes a request to any other service, the endpoint **MUST** be the one that the
AWS SDK provides as if no endpoint was specified; it **MUST NOT** be the global
endpoint (``https://profile-a-endpoint.aws/``) defined in profile ``A``.

.. _aws-client-customizations-endpoint-urls-disabling-configuration-of-endpoint-urls-via-environment-variables-and-the-shared-configuration-file:

Disabling configuration of endpoint URLs via environment variables and the shared configuration file
====================================================================================================

AWS SDKs **MUST** read a parameter using the standard parameter resolution logic
(idiomatic client configuration, environment variable, and shared configuration
file) boolean option to disable the feature. The client configuration and shared
configuration profile value **MUST** be named
``ignore_configured_endpoint_urls``, and the environment variable
``AWS_IGNORE_CONFIGURED_ENDPOINT_URLS``.

The default value for this parameter **MUST** be ``false``, which results in
using user-provided endpoints from environment variables or the shared
configuration file. Changing this option to ``true`` **MUST** result in not
reading any configuration option from an environment variable or shared
configuration file for setting an endpoint URL. Changing the option to ``true``
**MUST NOT** change the default behavior of setting the endpoint URL via the AWS
SDKs idiomatic client constructor.

For example, set the parameter to ignore configured endpoint URLs via an
environment variable:

::

   export AWS_IGNORE_CONFIGURED_ENDPOINT_URLS=true

Set the parameter to ignore configured endpoint URLs via the shared
configuration file:

::

   [profile default]
   region = us-west-2
   ignore_configured_endpoint_urls = true

.. _aws-client-customizations-endpoint-urls-debugging-and-logging:

Debugging and logging
=====================

AWS SDKs **MUST** provide customers a mechanism to determine from where the
configured endpoint was resolved.

AWS SDKs that output log information **MUST NOT** output any messages that
contain the configured endpoint URL at anything above the trace level, or the
level of highest verbosity for their specific language.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `endpoint-url-resolution-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/endpoint-url-resolution-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/endpoint-url-resolution-tests.schema.json>`__:
  Which source the endpoint URL of a service client comes from when several sources set one. 32 tests.
