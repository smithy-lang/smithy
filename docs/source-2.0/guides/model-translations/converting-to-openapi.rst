.. _smithy-to-openapi:

============================
Converting Smithy to OpenAPI
============================

This guide describes how Smithy models can be converted to `OpenAPI`_
specifications.

------------
Introduction
------------

OpenAPI is a standard for describing RESTful APIs. While Smithy has its own
interface definition language that's completely independent of OpenAPI,
there are use cases for authoring API models in Smithy and converting
them to OpenAPI using both ad-hoc and automated workflows. For example,
integration with `Amazon API Gateway`_, access to OpenAPI tools like
SwaggerUI, or access to OpenAPI client and server code generators when
Smithy generators are not available.

Smithy models can be converted to OpenAPI through smithy-build using the
``openapi`` plugin or through code using the
`software.amazon.smithy:smithy-openapi`_ Java package.

.. note::

    The Smithy ``openapi`` plugin currently supports OpenAPI 3.0.2 and OpenAPI 3.1.0.


--------------------------------------
Differences between Smithy and OpenAPI
--------------------------------------

Smithy and OpenAPI take very different approaches to modeling APIs. Smithy is
*protocol agnostic*, which means it focuses on the interfaces and abstractions
that are provided to end-users rather than how the data is sent over the wire.
While Smithy can define RESTful APIs, RPC APIs, pub/sub APIs, and more, OpenAPI
*only* defines RESTful APIs. Both approaches have their own strengths and
weaknesses. For example, while Smithy can define a much broader set of
functionality, services, and client behaviors, it requires abstractions that
have their own underlying complexity. OpenAPI is more permissive in the kinds
of services it can describe, making it easier to adapt to existing web
services, but at the same time making it easier to author APIs that provide
a poor customer experience when using clients in strongly-typed languages.


Unsupported features
====================

Converting a Smithy model to OpenAPI is a lossy conversion. Various features
in a Smithy model are not currently supported in the OpenAPI conversion.

**Unsupported features**

* :ref:`endpoint-trait` and :ref:`hostLabel-trait`: These traits are used
  to dynamically alter the endpoint of an operation based on input. They
  are not supported in OpenAPI.
* :ref:`HTTP prefix headers <httpPrefixHeaders-trait>`: "Prefix headers"
  are used in Smithy to bind all headers under a common prefix into a
  single property of the input or output of an API operation. This can
  be used for things like Amazon S3's `x-amz-meta-* headers`_. OpenAPI
  does not currently support this kind of header.
* :ref:`Trailer members <trailer-trait>`: Members marked with the
  ``trailer`` trait have values that are resolved only after a streaming
  payload has been fully consumed. OpenAPI cannot describe these values,
  so the conversion fails if a trailer member is found in the output of
  an operation in the service.
* :ref:`greedy-labels`: Greedy labels are used in HTTP URIs to act as a
  placeholder for multiple segments of a URI (for example,
  ``/foo/{baz+}/bar``). Some OpenAPI vendors/tooling support greedy labels
  (for example, Amazon API Gateway) while other do not. The converter will
  pass greedy labels through into the OpenAPI document by default, but they
  can be forbidden through the ``forbidGreedyLabels`` flag.
* Non-RESTful routing: HTTP routing schemes that aren't based on
  methods and unique URIs are not supported in OpenAPI (for example,
  routing to operations based on a specific header or query string
  parameter).
* Non-HTTP protocols: Protocols that do not send requests over HTTP are
  not supported with OpenAPI (for example, an MQTT-based protocol modeled
  with Smithy would need to also support an HTTP-based protocol to be
  converted to OpenAPI).
* :ref:`aws.api#arn-trait`: This trait does not influence resources defined
  in the OpenAPI model natively, nor via any of the `Amazon API Gateway extensions`_.

  .. seealso:: :ref:`other-traits`

**Compatibility notes**

* Streaming: Smithy allows blob and string shapes to be marked as
  streaming, meaning that their contents should not be loaded into
  memory by clients or servers. While this isn't technically unsupported in
  OpenAPI, some vendors like API Gateway do not currently support streaming
  large payloads.

**Lossy metadata**

* Resources: Smithy resource metadata is not carried over into the OpenAPI
  specification.
* :ref:`Custom traits <trait-shapes>`: Custom traits defined in a Smithy
  model are not converted and added to the OpenAPI specification. Copying
  Smithy traits into OpenAPI as extensions requires the use of a custom
  ``software.amazon.smithy.openapi.fromsmithy.OpenApiExtension``.


---------------------------------------
Converting to OpenAPI with smithy-build
---------------------------------------

The ``openapi`` plugin contained in the ``software.amazon.smithy:smithy-openapi``
package can be used with smithy-build and the `Smithy Gradle plugin`_ to build
OpenAPI specifications from Smithy models.

.. tab:: Smithy CLI

    .. admonition:: Install required tools
        :class: tip

        Before you proceed, make sure you have the :ref:`Smithy CLI installed <cli_installation>`.

    The following example shows how to use the Smithy CLI to build an OpenAPI
    specification from a Smithy model.

    .. code-block:: json
        :caption: smithy-build.json

        {
          "version": "1.0",
          "sources": ["models"],
          "maven": {
            "dependencies": [
              "software.amazon.smithy:smithy-openapi:__smithy_version__",
              // Required for restJson1 trait.
              "software.amazon.smithy:smithy-aws-traits:__smithy_version__"
            ]
          },
          "plugins": {
            "openapi": {
              "service": "smithy.example#Weather",
              "protocol": "aws.protocols#restJson1",
              "version": "3.1.0"
            }
          }
        }

    To build the Smithy model and generate the OpenAPI artifact, run ``smithy build``.

    .. tip::

        You can clone a working version of this example using the
        :ref:`Smithy CLI <smithy-cli>` ``init`` command.

        .. code-block::

            smithy init -t smithy-to-openapi -o <output_directory>

.. tab:: Gradle

    .. admonition:: Install required tools
        :class: tip

        Before you proceed, make sure you have `gradle installed`_.

    .. tab:: Kotlin

        .. code-block:: kotlin
            :caption: build.gradle.kts

            plugins {
                java
                // Use the `smithy-jar` plugin if you also want to package
                // smithy models into the JAR created by the `java` plugin.
                id("software.amazon.smithy-base").version("__smithy_gradle_version__")
            }

            dependencies {
                smithyBuild("software.amazon.smithy:smithy-aws-traits:__smithy_version__")

                // Required for restJson1 trait.
                implementation("software.amazon.smithy:smithy-aws-traits:__smithy_version__")
            }

    .. tab:: Groovy

        .. code-block:: groovy
            :caption: build.gradle

            plugins {
                id 'java'
                // Use the `smithy-jar` plugin if you also want to package
                // smithy models into the JAR created by the `java` plugin.
                id 'software.amazon.smithy-base' version '__smithy_gradle_version__'
            }

            dependencies {
                smithyBuild 'software.amazon.smithy:smithy-aws-traits:__smithy_version__'

                // Required for restJson1 trait.
                implementation 'software.amazon.smithy:smithy-aws-traits:__smithy_version__'
            }

    .. important::

        A build-only dependency on "software.amazon.smithy:smithy-openapi:__smithy_version__" is
        required in order for smithy-build to map the "openapi" plugin name to the
        correct Java library implementation.

    The Smithy Gradle plugin relies on a ``smithy-build.json`` file found at the
    root of a project to define the actual process of building the OpenAPI
    specification. The following example defines a ``smithy-build.json`` file
    that builds an OpenAPI specification from a service for the
    ``example.weather#Weather`` service using the ``aws.protocols#restJson1`` protocol:

    .. code-block:: json
        :caption: smithy-build.json

        {
          "version": "1.0",
          "plugins": {
            "openapi": {
              "service": "smithy.example#Weather",
              "protocol": "aws.protocols#restJson1",
              "version": "3.1.0"
            }
          }
        }

    To build the Smithy model and generate the OpenAPI artifact, run ``gradle build``.

------------------------------
OpenAPI configuration settings
------------------------------

The ``openapi`` plugin is highly configurable to support different OpenAPI
tools and vendors.

.. tip::

    You typically only need to configure the ``service`` and
    ``protocol`` settings to create a valid OpenAPI specification.

.. _generate-openapi-setting-service:

service (``string``)
====================

**Required**. The Smithy service :ref:`shape ID <shape-id>` to convert.
For example, ``example.weather#Weather``.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather"
            }
        }
    }

.. note::

    Any :ref:`rename <service-closure>` defined in the given service
    affects the generated schema names when converting to OpenAPI.

.. _generate-openapi-setting-protocol:

protocol (``string``)
=====================

The protocol shape ID to use when converting Smithy to OpenAPI.
For example, ``aws.protocols#restJson1``.

.. important::

    * ``protocol`` is required if a service supports multiple protocols.
    * A Smithy model can only be converted to OpenAPI if a corresponding
      ``software.amazon.smithy.openapi.fromsmithy.OpenApiProtocol``
      implementation is registered by a ``software.amazon.smithy.openapi.fromsmithy.CoreExtension``
      service provider found on the classpath.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "protocol": "aws.protocols#restJson1"
            }
        }
    }

.. _generate-openapi-setting-version:

version (``string``)
====================

Specifies the OpenAPI specification version.
Currently supports OpenAPI 3.0.2 and OpenAPI 3.1.0.
This option defaults to ``3.0.2``.

.. note::
    The JSON schema version used for model schemas is the latest JSON schema
    version supported by the specified OpenAPI version. For example, OpenAPI version
    ``3.1.0`` will use JSON schema version ``draft2020-12`` for model schemas.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "smithy.example#Weather",
                "version": "3.1.0"
            }
        }
    }

.. _generate-openapi-setting-tags:

tags (``boolean``)
==================

Whether or not to include Smithy :ref:`tags <tags-trait>` in the result
as `OpenAPI tags`_. The following example adds all tags in the Smithy
model to the OpenAPI model.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "tags": true
            }
        }
    }

.. _generate-openapi-setting-supportedTags:

supportedTags (``[string]``)
============================

Limits the exported ``tags`` to a specific set of tags. The value
must be a list of strings. This property requires that ``tags`` is set to
``true`` in order to have an effect.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "tags": true,
                "supportedTags": ["foo", "baz", "bar"]
            }
        }
    }

.. _generate-openapi-setting-defaultBlobFormat:

defaultBlobFormat (``string``)
==============================

Sets the default format property used when converting blob shapes in
Smithy to strings in OpenAPI. Defaults to "byte", meaning Base64 encoded.
See `OpenAPI Data types`_ for more information.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "defaultBlobFormat": "byte"
            }
        }
    }

.. _generate-openapi-setting-externalDocs:

externalDocs (``[string]``)
===========================

Limits the source of converted "externalDocs" fields to the specified
priority ordered list of names in an :ref:`externaldocumentation-trait`.
This list is case insensitive. By default, this is a list of the following
values: "Homepage", "API Reference", "User Guide", "Developer Guide",
"Reference", and "Guide".

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "externalDocs": [
                    "Homepage",
                    "Custom"
                ]
            }
        }
    }

.. _generate-openapi-setting-keepUnusedComponents:

keepUnusedComponents (``boolean``)
==================================

Set to ``true`` to prevent unused OpenAPI ``components`` from being
removed from the created specification.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "keepUnusedComponents": true
            }
        }
    }

.. _generate-openapi-setting-jsonContentType:

jsonContentType (``string``)
============================

Sets a custom media-type to associate with the JSON payload of
JSON-based protocols.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "jsonContentType": "application/x-amz-json-1.1"
            }
        }
    }

.. _generate-openapi-setting-forbidGreedyLabels:

forbidGreedyLabels (``boolean``)
================================

Set to true to forbid greedy URI labels. By default, greedy labels will
appear as-is in the path generated for an operation. For example,
"/{foo+}".

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "forbidGreedyLabels": true
            }
        }
    }

.. _generate-openapi-setting-removeGreedyParameterSuffix:

removeGreedyParameterSuffix (``boolean``)
=========================================

Set to true to remove the ``+`` suffix on the parameter name. By default, greedy
labels will have a corresponding parameter name generated that will include
the ``+`` suffix. Given a label "/{foo+}", the parameter name will be "foo+".
If enabled, the parameter name will instead be "foo".

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "removeGreedyParameterSuffix": true
            }
        }
    }

.. _generate-openapi-setting-onHttpPrefixHeaders:

onHttpPrefixHeaders (``string``)
================================

Specifies what to do when the :ref:`httpPrefixHeaders-trait` is found in
a model. OpenAPI does not support ``httpPrefixHeaders``. By default, the
conversion will fail when this trait is encountered, but this behavior
can be customized using the following values for the ``onHttpPrefixHeaders``
setting:

* FAIL: The default setting that causes the build to fail.
* WARN: The header is omitted from the OpenAPI model and a warning is logged.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "onHttpPrefixHeaders": "WARN"
            }
        }
    }

.. _generate-openapi-setting-ignoreUnsupportedTraits:

ignoreUnsupportedTraits (``boolean``)
=====================================

Emits warnings rather than failing when unsupported traits like
``endpoint`` and ``hostLabel`` are encountered.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "ignoreUnsupportedTraits": true
            }
        }
    }

.. _generate-openapi-setting-substitutions:

substitutions (``map<string, any>``)
====================================

Defines a map of strings to any JSON value to find and replace in the
generated OpenAPI model.

String values are replaced if the string in its entirety matches
one of the keys provided in the ``substitutions`` map. The
corresponding value is then substituted for the string; this could
even result in a string changing into an object, array, etc.

The following example will find all strings with a value of "REPLACE_ME"
and replace the string with an array value of
``["this is a", " replacement"]`` and replace all strings with a value
of ``ANOTHER_REPLACEMENT`` with ``Hello!!!``:

.. warning::

    When possible, prefer ``jsonAdd`` instead because the update
    performed on the generated document is more explicit and resilient to
    change.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "substitutions": {
                    "REPLACE_ME": ["this is a", " replacement"],
                    "ANOTHER_REPLACEMENT": "Hello!!!"
                }
            }
        }
    }

.. _generate-openapi-setting-jsonAdd:

jsonAdd (``map<string, any>``)
===============================

Adds or replaces the JSON value in the generated OpenAPI document at the
given JSON pointer locations with a different JSON value. The value must
be a map where each key is a valid JSON pointer string as defined in
:rfc:`6901`. Each value in the map is the JSON value to add or replace
at the given target.

Values are added using similar semantics of the "add" operation of
JSON Patch, as specified in :rfc:`6902`, with the exception that adding
properties to an undefined object will create nested objects in the
result as needed.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "jsonAdd": {
                    "/info/title": "Replaced title value",
                    "/info/nested/foo": {
                        "hi": "Adding this object created intermediate objects too!"
                    },
                    "/info/nested/foo/baz": true
                }
            }
        }
    }

.. _generate-openapi-setting-useIntegerType:

useIntegerType (``boolean``)
============================

Set to true to use the "integer" type when converting ``byte``, ``short``,
``integer``, and ``long`` shapes to OpenAPI. Configuring this setting to
true, like the example below, is recommended.

By default, these shape types are converted to OpenAPI with a type of
"number".

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "useIntegerType": true
            }
        }
    }


.. _generate-openapi-setting-disableIntegerFormat:

disableIntegerFormat (``boolean``)
==================================

Set to true to disable setting the ``format`` property when using the
"integer" type that is enabled by the :ref:`useIntegerType <generate-openapi-setting-useIntegerType>`
configuration setting.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "useIntegerType": true,
                "disableIntegerFormat": true
            }
        }
    }

With this enabled (the default), the ``format`` property is set to ``int32``
or ``int64`` for Integer or Long shapes respectively.

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "myInteger": {
                    "type": "integer",
                    "format": "int32"
                },
                "myLong": {
                    "type": "integer",
                    "format": "int64"
                }
            }
        }
    }

.. _generate-openapi-setting-onErrorStatusConflict:

onErrorStatusConflict (``string``)
==================================

Specifies how to resolve multiple error responses that share the same HTTP
status code. This behavior can be enabled using the following values for
the ``onErrorStatusConflict`` setting:

``oneOf``
    Use OpenAPI's ``oneOf`` keyword to combine error responses with same
    HTTP status code. The ``oneOf`` option wraps schemas for contents of
    conflicting errors responses schemas into a synthetic union schema
    using OpenAPI's ``oneOf`` keyword.

By default, this setting is disabled. When enabled, a single combined
response object will be included in the OpenAPI model output. Any member of
the conflicting errors bound to a HTTP header will be added to the
top-level response. If any headers conflict, an error will be thrown.
Remaining members will be left in place on the conflicting errors. The
modified conflicting errors are then added to the combined response object.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "smithy.example#Weather",
                "onErrorStatusConflict": "oneOf"
            }
        }
    }

.. _generate-openapi-setting-useStringsForArbitraryPrecision:

useStringsForArbitraryPrecision (``boolean``)
=============================================

Set to ``true`` to use JSON strings instead of numbers to maintain arbitrary
precision in cases where parsers don't handle it properly with numbers.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "useStringsForArbitraryPrecision": true
            }
        }
    }

----------------------------------
JSON schema configuration settings
----------------------------------

.. _generate-openapi-jsonschema-setting-alphanumericOnlyRefs:

alphanumericOnlyRefs (``boolean``)
==================================

Creates JSON schema names that strip out non-alphanumeric characters.

This is necessary for compatibility with some vendors like
Amazon API Gateway that only allow alphanumeric shape names.

.. note::

    This setting is enabled by default when
    ``software.amazon.smithy:smithy-aws-apigateway-openapi`` is on the classpath
    and ``apiGatewayType`` is not set to ``DISABLED``.

.. _generate-openapi-jsonschema-setting-useJsonName:

useJsonName (``boolean``)
=========================

Uses the value of the :ref:`jsonName-trait` when creating JSON schema
properties for structure and union shapes. This property MAY be
automatically set to ``true`` depending on the protocol being converted.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "useJsonName": true
            }
        }
    }

.. _generate-openapi-jsonschema-setting-defaultTimestampFormat:

defaultTimestampFormat (``string``)
===================================

Sets the assumed :ref:`timestampFormat-trait` value for timestamps with
no explicit timestampFormat trait. The provided value is expected to be
a string. Defaults to "date-time" if not set. Can be set to "date-time",
"epoch-seconds", or "http-date".

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "defaultTimestampFormat": "epoch-seconds"
            }
        }
    }

.. _generate-openapi-jsonschema-setting-unionStrategy:

unionStrategy (``string``)
==========================

Configures how Smithy union shapes are converted to JSON Schema.

This property must be a string set to one of the following values:

* ``oneOf``: Converts to a schema that uses "oneOf". This is the
  default setting used if not configured.
* ``object``: Converts to an empty object "{}".
* ``structure``: Converts to an object with properties just like a
  structure.

This setting does not apply to unions marked with the
:ref:`discriminated-trait`. These unions are always converted to a schema
that uses "oneOf" with an OpenAPI ``discriminator``. Each member of the union
is converted to a schema component named after the union and the member (for
example, ``ShapeCircle`` for the ``circle`` member of ``Shape``). That
component combines the structure targeted by the member with the
discriminator property using "allOf". If the name is already used, a number
is appended to it. When :ref:`alphanumericOnlyRefs <generate-openapi-jsonschema-setting-alphanumericOnlyRefs>`
is enabled, non-alphanumeric characters are removed from the name. When
:ref:`disableFeatures <generate-openapi-jsonschema-setting-disableFeatures>`
contains ``discriminator``, the ``discriminator`` is omitted, and the union is
described by the "oneOf" alone.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "unionStrategy": "oneOf"
            }
        }
    }

.. _generate-openapi-jsonschema-setting-enumStrategy:

enumStrategy (``string``)
=========================

Configures how Smithy enum shapes are converted to JSON Schema.

This property must be a string set to one of the following values:

* ``enum``: Converts to a string schema that use the "enum" property. This
  is the default setting used if not configured.
* ``oneOf``: Converts to a schema that uses "oneOf".

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "enumStrategy": "oneOf"
            }
        }
    }

.. _generate-openapi-jsonschema-setting-mapStrategy:

mapStrategy (``string``)
========================

Configures how Smithy map shapes are converted to JSON Schema.

This property must be a string set to one of the following values:

* ``propertyNames``:  Converts to a schema that uses a combination of
  "propertyNames" and "additionalProperties". This is the default setting
  used if not configured.
* ``patternProperties``: Converts to a schema that uses
  "patternProperties". If a map's key member or its target does not have a
  "pattern" trait, a default indicating one or more of any character (".+")
  is applied.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "mapStrategy": "propertyNames"
            }
        }
    }

.. _generate-openapi-jsonschema-setting-useInlineMaps:

useInlineMaps (``boolean``)
===========================

Configures Smithy to generate ``map`` shapes inline instead of as
references. This is necessary for some code generators to distinguish
between ``maps`` and ``structure`` shapes when generating.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "useInlineMaps": true
            }
        }
    }

.. _generate-openapi-jsonschema-setting-schemaDocumentExtensions:

schemaDocumentExtensions (``map<string, any>``)
===============================================

Adds custom top-level key-value pairs to the created OpenAPI specification.
Any existing value is overwritten.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "schemaDocumentExtensions": {
                    "x-my-custom-top-level-property": "Hello!",
                    "x-another-custom-top-level-property": {
                        "can be": ["complex", "value", "too!"]
                    }
                }
            }
        }
    }

.. _generate-openapi-jsonschema-setting-disableFeatures:

disableFeatures (``[string]``)
==============================

Disables JSON schema and OpenAPI property names from appearing in the
generated OpenAPI model.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "disableFeatures": ["propertyNames"]
            }
        }
    }


.. _generate-openapi-setting-supportNonNumericFloats:

supportNonNumericFloats (``boolean``)
=====================================

Set to true to add support for NaN, Infinity, and -Infinity in float
and double shapes. These values will be serialized as strings. The
JSON Schema document will be updated to refer to them as a "oneOf" of
number and string.

By default, these non-numeric values are not supported.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "supportNonNumericFloats": true
            }
        }
    }

When this is disabled (the default), references to floats/doubles will
look like this:

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "floatMember": {
            "type": "number"
        }
    }

With this enabled, references to floats/doubles will look like this:

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "floatMember": {
            "oneOf": [
                {
                    "type": "number"
                },
                {
                    "type": "string",
                    "enum": [
                        "NaN",
                        "Infinity",
                        "-Infinity"
                    ]
                }
            ]
        }
    }


.. _generate-openapi-setting-disableDefaultValues:

disableDefaultValues (``boolean``)
==================================

Set to true to disable adding default values.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "disableDefaultValues": true
            }
        }
    }

With this disabled, default values will not appear in the output:

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "bam": {
                    "type": "array",
                    "items": {
                        "type": "string"
                    }
                },
                "bar": {
                    "type": "number"
                },
                "bat": {
                    "$ref": "#/definitions/MyEnum"
                },
                "baz": {
                    "type": "string"
                }
            }
        }
    }

With this enabled (the default), default values will be added, with ``$ref``
pointers wrapped in an ``allOf``:

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "bam": {
                    "type": "array",
                    "items": {
                        "type": "string"
                    },
                    "default": []
                },
                "bar": {
                    "type": "number",
                    "default": 0
                },
                "bat": {
                    "allOf": [
                        {
                            "$ref": "#/definitions/MyEnum"
                        },
                        {
                            "default": "FOO"
                        }
                    ]
                },
                "baz": {
                    "type": "string",
                    "default": ""
                }
            }
        }
    }


.. _generate-openapi-setting-disableIntEnums:

disableIntEnums (``boolean``)
=============================

Set to true to disable setting the ``enum`` property for intEnum shapes.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "disableIntEnums": true
            }
        }
    }

With this disabled, intEnum shapes will be inlined and the ``enum`` property
will not be set:

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "bar": {
                    "type": "number"
                }
            }
        }
    }

With this enabled (the default), intEnum shapes will have the ``enum``
property set and the schema will use a ``$ref``.

.. code-block:: json
    :caption: Weather.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "bar": {
                    "$ref": "#/definitions/MyIntEnum"
                }
            }
        },
        "MyIntEnum": {
            "type": "number",
            "enum": [
                1,
                2
            ]
        }
    }


.. _generate-openapi-setting-addReferenceDescriptions:

addReferenceDescriptions (``boolean``)
======================================

Set to ``true`` to add the ``description`` property to ``$ref`` members
with the value of the member's :ref:`documentation-trait` trait.

.. important::

    This property is only supported when :ref:`version <generate-openapi-setting-version>`
    is set to ``3.1.0``.

By default, ``$ref`` members will have no ``description``:

.. code-block:: smithy
    :caption: example.smithy

    structure Foo {
        /// Member docs
        bar: Bar
    }

.. code-block:: json
    :caption: Example.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "bar": {
                    "$ref": "#/definitions/Bar"
                }
            }
        }
    }

With this enabled, member docs will be added:

.. code-block:: json
    :caption: Example.openapi.json

    {
        "Foo": {
            "type": "object",
            "properties": {
                "bar": {
                    "$ref": "#/definitions/Bar",
                    "description": "Member docs"
                }
            }
        }
    }

----------------
Security schemes
----------------

Smithy :ref:`authentication traits <authentication-traits>` applied to a service,
resource, or operation are converted to `OpenAPI security schemes`_ that are
defined and attached to the corresponding OpenAPI definitions.

Smithy will look for service providers on the classpath that implement
``software.amazon.smithy.openapi.fromsmithy.Smithy2OpenApiExtension``. These
service providers register ``software.amazon.smithy.openapi.fromsmithy.SecuritySchemeConverter``
implementations used to convert Smithy authentication traits to
OpenAPI security schemes.

Smithy provides built-in support for the following authentication traits:

* :ref:`aws.auth#sigv4 <aws.auth#sigv4-trait>`
* :ref:`httpApiKeyAuth <httpApiKeyAuth-trait>`
* :ref:`httpBasicAuth <httpBasicAuth-trait>`
* :ref:`httpBearerAuth <httpBearerAuth-trait>`
* :ref:`httpDigestAuth <httpDigestAuth-trait>`

For example, given the following Smithy model:

.. code-block:: smithy
    :caption: main.smithy

    $version: "2"
    namespace smithy.example

    use aws.protocols#restJson1

    @restJson1
    @httpApiKeyAuth(name: "x-api-key", in: "header")
    service Foo {
        version: "2006-03-01"
        operations: [ExampleOperation]
    }

    @http(method: "GET", uri: "/")
    operation ExampleOperation {}

Smithy will generate the following OpenAPI model:

.. code-block:: json
    :caption: Foo.openapi.json

    {
        "openapi": "3.0.2",
        "info": {
            "title": "Foo",
            "version": "2006-03-01"
        },
        "paths": {
            "/": {
                "get": {
                    "operationId": "ExampleOperation",
                    "responses": {
                        "200": {
                            "description": "ExampleOperation response"
                        }
                    }
                }
            }
        },
        "components": {
            "securitySchemes": {
                "smithy.api#httpApiKeyAuth": {
                    "type": "apiKey",
                    "name": "x-api-key",
                    "in": "header"
                }
            }
        },
        "security": [
            {
                "smithy.api#httpApiKeyAuth": [ ]
            }
        ]
    }

--------------------------------
``@examples`` trait conversion
--------------------------------

In Smithy, example values of input structure members and the corresponding
output or error structure members for an operation are grouped together
into one set of example values for an operation. Below is an example "unit" of ``FooOperation``
operation shape, which shows this logical grouping.

.. code-block:: smithy

    apply FooOperation @examples(
        [
            {
                title: "valid example",
                documentation: "valid example doc",
                input: {
                    bar: "1234"
                },
                output: {
                    baz: "5678"
                },
            }
        ]
    )

However, example values in OpenAPI are scattered throughout the model, with each example value
contained by the OpenAPI object the example value is for.
The following is an example OpenAPI model for the above Smithy example value.

.. code-block:: json

        "paths": {
            "/": {
                "get": {
                    "operationId": "FooOperation",
                    "requestBody": {
                        "content": {
                            "application/json": {
                                "examples": {
                                    "FooOperation_example1": {
                                        "summary": "valid example",
                                        "description": "valid example doc",
                                        "value": {
                                            "bar": "1234"
                                        }
                                    }
                                }
                            }
                        }
                    }
                    "responses": {
                        "200": {
                            "description": "FooOperation response",
                            "content": {
                                "application/json": {
                                    "examples": {
                                        "FooOperation_example1": {
                                            "summary": "valid example",
                                            "description": "valid example doc",
                                            "value": {
                                                "baz": "5678"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

-------------------------
OpenAPI conversion traits
-------------------------

The ``software.amazon.smithy:smithy-openapi-traits`` package defines traits used to augment the conversion
of a Smithy model into an OpenAPI specification.

.. tab:: Smithy CLI

    .. code-block:: json
        :caption: smithy-build.json

        {
          "version": "1.0",
          "sources": ["models"],
          "maven": {
            "dependencies": [
              "software.amazon.smithy:smithy-openapi:__smithy_version__",
              "software.amazon.smithy:smithy-openapi-traits:__smithy_version__",
              // Required for restJson1 trait.
              "software.amazon.smithy:smithy-aws-traits:__smithy_version__"
            ]
          },
          "...": "..."
        }

.. tab:: Gradle

    The following example shows how to add the package to your Gradle build alongside the
    ``smithy-openapi`` plugin:

    .. tab:: Kotlin

        .. code-block:: kotlin
            :caption: build.gradle.kts

            plugins {
                java
                id("software.amazon.smithy.gradle.smithy-base").version("__smithy_gradle_version__")
            }

            dependencies {
                smithyBuild("software.amazon.smithy:smithy-openapi:__smithy_version__")

                implementation("software.amazon.smithy:smithy-openapi-traits:__smithy_version__")
                // Required for restJson1 trait.
                implementation("software.amazon.smithy:smithy-aws-traits:__smithy_version__")
            }

    .. tab:: Groovy

        .. code-block:: groovy
            :caption: build.gradle

            plugins {
                id 'java'
                id 'software.amazon.smithy.gradle.smithy-base' version '__smithy_gradle_version__'
            }

            dependencies {
                smithyBuild 'software.amazon.smithy:smithy-openapi:__smithy_version__'

                implementation 'software.amazon.smithy:smithy-openapi-traits:__smithy_version__'
                // Required for restJson1 trait.
                implementation 'software.amazon.smithy:smithy-aws-traits:__smithy_version__'
            }

Refer to `Converting to OpenAPI with smithy-build`_ for more detailed information about using the plugin and Gradle.

.. smithy-trait:: smithy.openapi#specificationExtension
    :package: smithy-openapi-traits
.. _specification-extension-trait:

``specificationExtension`` trait
================================

Summary
    Indicates a trait shape should be converted into an `OpenAPI specification extension`_.
    Any custom trait that has been annotated with this trait will be serialized into the OpenAPI specification using
    its :ref:`Smithy JSON AST representation <json-ast>`.
Trait selector
    ``[trait|trait]``
Value type
    ``structure``

The ``specificationExtension`` trait is a structure that supports the following members:

.. list-table::
    :header-rows: 1
    :widths: 10 25 65

    * - Property
      - Type
      - Description
    * - as
      - ``string``
      - Explicitly name the specification extension.
        If set, it must begin with ``"x-"``.
        Otherwise, it defaults to the target trait's shape ID normalized with hyphens and prepended with ``"x-"``.

The following example defines a specification extension representing a custom metadata structure using the ``specificationExtension`` trait:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use smithy.openapi#specificationExtension

    @trait
    @specificationExtension(as: "x-meta")
    structure metadata {
        owner: String
    }

    @output
    @metadata(owner: "greetings-team-b")
    structure GreetResponse {
        greeting: String
    }

    @readonly
    @http(method: "GET", uri: "/greet")
    @metadata(owner: "greetings-team-a")
    operation Greet {
        output: GreetResponse
    }

This results in an ``x-meta`` property being added to the respective objects in the OpenAPI output:

.. code-block:: json

    {
        "...": "...",
        "paths": {
            "/greet": {
                "get": {
                    "operationId": "Greet",
                    "responses": {
                        "200": {
                            "description": "Greet 200 response",
                            "content": {
                                "application/json": {
                                    "schema": {
                                        "$ref": "#/components/schemas/GreetResponseContent"
                                    }
                                }
                            }
                        }
                    },
                    "x-meta": {
                        "owner": "greetings-team-a"
                    }
                }
            }
        },
        "components": {
            "schemas": {
                "GreetResponseContent": {
                    "type": "object",
                    "properties": {
                        "greeting": {
                            "type": "string"
                        }
                    },
                    "x-meta": {
                        "owner": "greetings-team-b"
                    }
                }
            }
        }
    }

Supported trait locations
-------------------------

Only a subset of OpenAPI locations are supported in the conversion:

.. list-table::
    :header-rows: 1
    :widths: 50 50

    * - Smithy Location
      - OpenAPI Location
    * - Service shape
      - `Root OpenAPI schema <https://spec.openapis.org/oas/v3.1.0#openapi-object>`_
    * - Operation shape
      - `Operation object <https://spec.openapis.org/oas/v3.1.0#operation-object>`_
    * - Simple & Aggregate shapes
      - `Schema object <https://spec.openapis.org/oas/v3.1.0#schema-object>`_

Unsupported use cases can likely be covered by the :ref:`jsonAdd <generate-openapi-setting-jsonAdd>` feature of the ``smithy-openapi`` plugin.

-----------------------------
Amazon API Gateway extensions
-----------------------------

Smithy models can be converted to OpenAPI specifications that contain
`Amazon API Gateway extensions`_ for defining things like
:ref:`integrations <aws.apigateway#integration-trait>` . These
API Gateway extensions are automatically picked up by Smithy by adding a
dependency on ``software.amazon.smithy:smithy-aws-apigateway-openapi``.

.. tab:: Smithy CLI

    .. code-block:: json
        :caption: smithy-build.json

        {
          "version": "1.0",
          "sources": ["models"],
          "maven": {
            "dependencies": [
              "...",
              "software.amazon.smithy:smithy-aws-apigateway-openapi:__smithy_version__"
            ]
          },
          "...": "..."
        }

.. tab:: Gradle

    .. tab:: Kotlin

        .. code-block:: kotlin
            :caption: build.gradle.kts

            dependencies {
                smithyBuild("software.amazon.smithy:smithy-aws-apigateway-openapi:__smithy_version__")
            }

    .. tab:: Groovy

        .. code-block:: groovy
            :caption: build.gradle

            dependencies {
                smithyBuild 'software.amazon.smithy:smithy-aws-apigateway-openapi:__smithy_version__'
            }


Amazon API Gateway configuration settings
=========================================

.. _generate-openapi-apigateway-setting-apiGatewayDefault:

apiGatewayDefaults (``string``)
-------------------------------

Sets recommended default configuration settings and allows for those defaults
to be disabled.

This setting can be set to one of the following:

* ``2023-08-11`` Set the defaults described below.
* ``DISABLED`` Disables setting defaults.

The ``2023-08-11`` version sets the following configuration settings:

* :ref:`alphanumericOnlyRefs <generate-openapi-jsonschema-setting-alphanumericOnlyRefs>`: ``true``
* :ref:`disableDefaultValues <generate-openapi-setting-disableDefaultValues>`: ``true``
* :ref:`disableIntegerFormat <generate-openapi-setting-disableIntegerFormat>`: ``true``
* :ref:`disableFeatures <generate-openapi-jsonschema-setting-disableFeatures>`: ``["default", "discriminator"]``

.. important::

    This setting should be set explicitly to one of the allowed values.
    If omitted, it will default to ``2023-08-11``.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "apiGatewayDefaults": "2023-08-11"
            }
        }
    }

.. _generate-openapi-apigateway-setting-apiGatewayType:

apiGatewayType (``string``)
---------------------------

Defines the type of API Gateway to define in the generated OpenAPI model.
This setting influences which API Gateway specific plugins apply
to the generated OpenAPI model.

This setting can be set to one of the following:

* ``REST``: Generates a `REST API`_. This is the default setting if not
  configured.
* ``HTTP``: Generates an `HTTP API`_.
* ``DISABLED``: Disables all API Gateway modifications made to the
  OpenAPI model. This is useful if ``software.amazon.smithy:smithy-aws-apigateway-openapi``
  is inadvertently placed on the classpath by a dependency.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "apiGatewayType": "REST"
            }
        }
    }

.. _generate-openapi-apigateway-setting-disableCloudFormationSubstitution:

disableCloudFormationSubstitution (``boolean``)
-----------------------------------------------

Disables automatically converting ``${}`` templates in specific properties
into CloudFormation intrinsic functions.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "disableCloudFormationSubstitution": true
            }
        }
    }

.. seealso:: :ref:`openapi-cfn-substitutions`

.. _generate-openapi-apigateway-setting-additionalAllowedCorsHeaders:

additionalAllowedCorsHeaders (``[string]``)
-------------------------------------------

Sets additional allowed CORS headers on the preflight requests. If this
option is not set, the default ``amz-sdk-invocation-id`` and ``amz-sdk-request``
headers will be added. By setting this option to an empty array, those default
headers will be omitted.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "additionalAllowedCorsHeaders": ["foo-header", "bar-header"]
            }
        }
    }


.. _generate-openapi-apigateway-setting-corsOriginKey:

corsOriginKey (``string``)
--------------------------

Sets the key to select from the ``origins`` map of the ``cors`` trait when
generating a REST API. REST APIs only support a single
``Access-Control-Allow-Origin`` value per response. When the ``cors`` trait
uses the ``origins`` map, this setting is required to select which entry to
use by its key name.

This setting is ignored for HTTP APIs, which natively support multiple
origins through the ``allowOrigins`` array in the
``x-amazon-apigateway-cors`` extension.

An error is raised if the ``origins`` map is used without this setting, or
if the specified key is not found in the map.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "corsOriginKey": "prod"
            }
        }
    }


.. _generate-openapi-apigateway-setting-syncCorsPreflightIntegration:

syncCorsPreflightIntegration (``boolean``)
------------------------------------------

Set to true to sync CORS preflight integration request templates with all possible content-types
from other methods within the same path resource.

.. code-block:: json
    :caption: smithy-build.json

    {
        "version": "1.0",
        "plugins": {
            "openapi": {
                "service": "example.weather#Weather",
                "syncCorsPreflightIntegration": true
            }
        }
    }

With this enabled, the `integration's passthroughBehavior`_ for CORS preflight integration
will be set to ``never``.

Binary types
============

The list of binary media types used by an API need to be specified for
API Gateway in a top-level extension named `x-amazon-apigateway-binary-media-types`_.
Smithy will automatically detect every media type used in a service by
collecting all of the :ref:`mediaType-trait` values for all members marked
with :ref:`httppayload-trait`.


Minimum compression size
========================

The minimum payload size in bytes at which compression is applied on an
API Gateway REST API can be set using the
:ref:`aws.apigateway#minimumCompressionSize-trait`. The value must be
between 0 and 10485760 bytes (10 MB), inclusive. Smithy will add the
value of the trait to the generated OpenAPI document as the top-level
`x-amazon-apigateway-minimum-compression-size`_ extension.

The following Smithy model enables compression on payloads of 1024 bytes
or larger:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.apigateway#minimumCompressionSize
    use aws.protocols#restJson1

    @restJson1
    @minimumCompressionSize(1024)
    service Example {
      version: "2019-06-17"
    }

is converted to the following OpenAPI model:

.. code-block:: json

    {
        "openapi": "3.0.2",
        "info": {
            "title": "Example",
            "version": "2019-06-17"
        },
        "x-amazon-apigateway-minimum-compression-size": 1024
    }


.. _apigateway-request-validators:

Request validators
==================

Amazon API Gateway can perform request validation before forwarding a request
to an integration. You can opt-in to this feature using the
``aws.apigateway#requestValidator`` trait.

Smithy will populate the value of the `x-amazon-apigateway-request-validators`_
and `x-amazon-apigateway-request-validator`_ OpenAPI extensions using the
``aws.apigateway#requestValidator`` traits found in a service. The
``aws.apigateway#requestValidator`` trait can be applied to a service to
enable a specific kind of request validation on all operations within a
service. It can also be applied to an operation to set a specific validator
for the operation.

Smithy defines the following canned request validators:

full
    Creates a request validator configured as

    .. code-block:: json

        {
            "validateRequestBody": true,
            "validateRequestParameters": true
        }

params-only
    Creates a request validator configured as

    .. code-block:: json

        {
            "validateRequestBody": false,
            "validateRequestParameters": true
        }

body-only
    Creates a request validator configured as

    .. code-block:: json

        {
            "validateRequestBody": true,
            "validateRequestParameters": false
        }

Smithy will gather all of the utilized request validators and add their
declarations in a top-level ``x-amazon-apigateway-request-validators``
OpenAPI extension.


.. _apigateway-integrations:

Integrations
============

Smithy models can specify the backend integration configuration that
Amazon API Gateway uses to for an operation.

* The :ref:`aws.apigateway#integration-trait` defines an API Gateway
  integration that calls an actual backend.
* The :ref:`aws.apigateway#mockIntegration-trait` defines an API Gateway mock
  integration that doesn't call a backend.

If either of the above traits are applied to a service shape, then all
operations in the service inherit the applied integration. If either trait is
applied to a resource shape, then all operations of the resource and all child
resources inherit the applied integration. If either trait is applied to an
operation, then the operation uses a specific integration that overrides any
integration inherited from a resource or service.

The following ``aws.apigateway#integration`` trait fields map directly to
``x-amazon-apigateway-integration`` OpenAPI extension fields:

tlsConfig
    Maps to ``x-amazon-apigateway-integration.tlsConfig`` in the OpenAPI
    output. Contains the ``insecureSkipVerification`` boolean member. When
    set to ``true``, API Gateway skips verification that the certificate for
    an integration endpoint is issued by a supported certificate authority.
    Supported only for HTTP and HTTP_PROXY integration types.

responseTransferMode
    Maps to ``x-amazon-apigateway-integration.responseTransferMode`` in the
    OpenAPI output. Specifies how the response payload is transferred between
    the integration and the caller. Valid values are ``BUFFERED`` and
    ``STREAM``.

integrationTarget
    Maps to ``x-amazon-apigateway-integration.integrationTarget`` in the
    OpenAPI output. The ARN of an `Application Load Balancer (ALB)`_ or
    `Network Load Balancer (NLB)`_ listener for private integrations using
    `VPC Links V2`_. Values containing ``${...}`` syntax are automatically
    wrapped in an `Fn::Sub`_ intrinsic function for CloudFormation
    substitution. See :ref:`openapi-cfn-substitutions`.


CORS functionality
==================

When the ``smithy.api#cors`` trait is applied to a service and
``apiGatewayType`` is set to ``REST``, then Smithy performs the following
additions during the OpenAPI conversion:

* Adds CORS-preflight OPTIONS requests using mock API Gateway integrations.
* Adds CORS-specific headers to every response in the API, including ``Access-Control-Allow-Origin``,
  ``Access-Control-Expose-Headers``, and ``Access-Control-Allow-Credentials`` where appropriate.
* Adds static CORS response headers to API Gateway "gateway" responses.  These are added only when
  no gateway responses are defined in the OpenAPI model.

.. note::
    If :ref:`syncCorsPreflightIntegration <generate-openapi-apigateway-setting-syncCorsPreflightIntegration>` is
    set to ``true``, the CORS preflight `integration's passthroughBehavior`_ will be set to ``never`` and the integration's
    request templates will be synced with all possible content-types from other methods within the same path resource.

.. _authorizers:

Authorizers
===========

The `x-amazon-apigateway-authorizer`_ security scheme extension is added
using the :ref:`aws.apigateway#authorizers-trait` and
:ref:`aws.apigateway#authorizer-trait`.

The ``aws.apigateway#authorizers`` trait defines `Lambda authorizers`_ to
attach to authentication schemes defined on a service. Authorizers are
first defined on a service, and then attached to the service, resources,
or operations using the ``aws.apigateway#authorizer-trait``.

The following Smithy model:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.apigateway#authorizer
    use aws.apigateway#authorizers
    use aws.auth#sigv4
    use aws.protocols#restJson1

    @restJson1
    @sigv4(name: "service")
    @authorizer("foo")
    @authorizers(
        foo: {scheme: sigv4, type: "aws", uri: "arn:foo"}
        baz: {scheme: sigv4, type: "aws", uri: "arn:foo"}
    )
    service Example {
      version: "2019-06-17"
      operations: [OperationA, OperationB]
      resources: [ResourceA, ResourceB]
    }

    // Inherits the authorizer of the service
    operation OperationA {}

    // Overrides the authorizer of the service
    @authorizer("baz")
    operation OperationB {}

    // Inherits the authorizer of the service
    resource ResourceA {
      operations: [OperationC, OperationD]
    }

    // Inherits the authorizer of the service
    operation OperationC {}

    // Overrides the authorizer of the service
    @authorizer("baz")
    operation OperationD {}

    // Overrides the authorizer of the service
    @authorizer("baz")
    resource ResourceB {
      operations: [OperationE, OperationF]
    }

    // Inherits the authorizer of ResourceB
    operation OperationE {}

    // Overrides the authorizer of ResourceB
    @authorizer("foo")
    operation OperationF {}

Is converted to the following OpenAPI model:

.. code-block:: json

    {
        "openapi": "3.0.2",
        "info": {
            "title": "Example",
            "version": "2019-06-17"
        },
        "paths": {
            "/a": {
                "get": {
                    "operationId": "OperationA",
                    "responses": {
                        "200": {
                            "description": "OperationA response"
                        }
                    }
                }
            },
            "/b": {
                "get": {
                    "operationId": "OperationB",
                    "responses": {
                        "200": {
                            "description": "OperationB response"
                        }
                    },
                    "security": [
                        {
                            "baz": []
                        }
                    ]
                }
            },
            "/c": {
                "get": {
                    "operationId": "OperationC",
                    "responses": {
                        "200": {
                            "description": "OperationC response"
                        }
                    }
                }
            },
            "/d": {
                "get": {
                    "operationId": "OperationD",
                    "responses": {
                        "200": {
                            "description": "OperationD response"
                        }
                    },
                    "security": [
                        {
                            "baz": []
                        }
                    ]
                }
            },
            "/e": {
                "get": {
                    "operationId": "OperationE",
                    "responses": {
                        "200": {
                            "description": "OperationE response"
                        }
                    },
                    "security": [
                        {
                            "baz": []
                        }
                    ]
                }
            },
            "/f": {
                "get": {
                    "operationId": "OperationF",
                    "responses": {
                        "200": {
                            "description": "OperationF response"
                        }
                    }
                }
            }
        },
        "components": {
            "securitySchemes": {
                "baz": {
                    "type": "apiKey",
                    "description": "AWS Signature Version 4 authentication",
                    "name": "Authorization",
                    "in": "header",
                    "x-amazon-apigateway-authorizer": {
                        "type": "aws",
                        "authorizerUri": "arn:foo"
                    },
                    "x-amazon-apigateway-authtype": "awsSigv4"
                },
                "foo": {
                    "type": "apiKey",
                    "description": "AWS Signature Version 4 authentication",
                    "name": "Authorization",
                    "in": "header",
                    "x-amazon-apigateway-authorizer": {
                        "type": "aws",
                        "authorizerUri": "arn:foo"
                    },
                    "x-amazon-apigateway-authtype": "awsSigv4"
                }
            }
        },
        "security": [
            {
                "foo": []
            }
        ]
    }


.. _amazon-cognito-user-pools:

Amazon Cognito User Pools
-------------------------

Smithy adds Cognito User Pool based authentication to the OpenAPI model when
the :ref:`aws.auth#cognitoUserPools-trait` is added to a service shape.
When this trait is present, Smithy will add a ``securitySchemes`` components
entry:

.. code-block:: json

    {
        "aws.auth#cognitoUserPools": {
            "type": "apiKey",
            "description": "Amazon Cognito User Pools authentication",
            "name": "Authorization",
            "in": "header",
            "x-amazon-apigateway-authtype": "cognito_user_pools",
            "x-amazon-apigateway-authorizer": {
                "type": "cognito_user_pools",
                "providerARNs": [
                    "arn:aws:cognito-idp:us-east-1:123:userpool/123"
                ]
            }
        }
    }

In the entry, ``providerARNs`` will be populated from the ``providerArns`` list
from the trait.

Per-operation scopes can be required by applying the
:ref:`aws.auth#cognitoUserPoolsScopes-trait` to an operation. When scopes
are present, Smithy emits a ``security`` requirement on the generated OpenAPI
operation that uses the ``aws.auth.cognitoUserPools`` scheme name:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.auth#cognitoUserPools
    use aws.auth#cognitoUserPoolsScopes
    use aws.protocols#restJson1

    @restJson1
    @cognitoUserPools(
        providerArns: ["arn:aws:cognito-idp:us-east-1:123:userpool/123"])
    service Example {
        version: "2019-06-17"
        operations: [GetThing]
    }

    @cognitoUserPoolsScopes(["email", "profile"])
    @http(method: "GET", uri: "/things")
    operation GetThing {}

The ``GetThing`` operation in the generated OpenAPI will include:

.. code-block:: json

    {
        "security": [
            {
                "aws.auth.cognitoUserPools": [
                    "email",
                    "profile"
                ]
            }
        ]
    }

Operations without the trait inherit the service-level security requirement.

Amazon API Gateway API key usage plans
--------------------------------------

Smithy enables `API Gateway's API key usage plans`_ when a scheme based on the
:ref:`httpApiKeyAuth-trait` is set and configured as :ref:`an authorizer
<aws.apigateway#authorizers-trait>` with no ``type`` property set.

The following Smithy model enables API Gateway's API key usage plans on the
``OperationA`` operation:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.apigateway#authorizer
    use aws.apigateway#authorizers
    use aws.protocols#restJson1

    @restJson1
    @httpApiKeyAuth(name: "x-api-key", in: "header")
    @authorizer("api_key")
    @authorizers(api_key: {scheme: "smithy.api#httpApiKeyAuth"})
    service Example {
      version: "2019-06-17"
      operations: [OperationA]
    }

    operation OperationA {}


.. _openapi-cfn-substitutions:

AWS CloudFormation substitutions
================================

OpenAPI specifications used with Amazon API Gateway are commonly deployed
through AWS CloudFormation. Values within an OpenAPI specification for things
like the region a service is deployed and resources used within the service
are often unknown until deployment-time. CloudFormation offers the ability
to use `intrinsic functions`_ in a JSON document to resolve, find, and
replace this unknown data at deployment-time.

When the ``software.amazon.smithy:smithy-aws-apigateway-openapi`` library
is loaded on the classpath, Smithy will treat specific, well-known parts
of an OpenAPI specification as an `Fn::Sub`_. This allows Smithy models
to refer to variables that aren't available until a stack is created
using the format of ``${x}`` where "x" is the variable name.

Smithy will automatically wrap the following locations of an OpenAPI
specification in an ``Fn::Sub`` if the value contained in the location
uses the ``Fn::Sub`` variable syntax (``*`` means any value):

- ``components/securitySchemes/*/x-amazon-apigateway-authorizer/providerARNs/*``
- ``components/securitySchemes/*/x-amazon-apigateway-authorizer/authorizerCredentials``
- ``components/securitySchemes/*/x-amazon-apigateway-authorizer/authorizerUri``
- ``paths/*/*/x-amazon-apigateway-integration/connectionId``
- ``paths/*/*/x-amazon-apigateway-integration/credentials``
- ``paths/*/*/x-amazon-apigateway-integration/uri``
- ``paths/*/*/x-amazon-apigateway-integration/integrationTarget``
- ``servers/*/x-amazon-apigateway-endpoint-configuration/vpcEndpointIds/*``

.. note::

    This functionality can be disabled by setting the ``disableCloudFormationSubstitution``
    configuration property to ``true``.


.. _apigateway-gateway-responses:

Gateway responses
=================

Custom gateway responses for an API Gateway REST API can be defined using
the :ref:`aws.apigateway#gatewayResponses-trait`. Smithy writes the trait
value to the `x-amazon-apigateway-gateway-responses`_ extension in the
generated OpenAPI document.

.. note::

    When both ``@gatewayResponses`` and ``@cors`` are applied to a
    service, the gateway responses take precedence. The CORS mapper
    merges its headers into gateway responses without overwriting
    customer-defined response parameters.

The following Smithy model defines custom 4xx and 5xx gateway responses:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.apigateway#gatewayResponses
    use aws.protocols#restJson1

    @restJson1
    @gatewayResponses(
        "DEFAULT_4XX": {
            statusCode: "400"
            responseParameters: {
                "gatewayresponse.header.Access-Control-Allow-Origin": "'*'"
            }
            responseTemplates: {
                "application/json": "{\"message\": \"bad request\"}"
            }
        }
        "DEFAULT_5XX": {
            statusCode: "500"
            responseTemplates: {
                "application/json": "{\"message\": \"Internal server error\"}"
            }
        }
    )
    service Example {
      version: "2019-06-17"
    }

is converted to the following OpenAPI model:

.. code-block:: json

    {
        "openapi": "3.0.2",
        "info": {
            "title": "Example",
            "version": "2019-06-17"
        },
        "x-amazon-apigateway-gateway-responses": {
            "DEFAULT_4XX": {
                "statusCode": "400",
                "responseParameters": {
                    "gatewayresponse.header.Access-Control-Allow-Origin": "'*'"
                },
                "responseTemplates": {
                    "application/json": "{\"message\": \"bad request\"}"
                }
            },
            "DEFAULT_5XX": {
                "statusCode": "500",
                "responseTemplates": {
                    "application/json": "{\"message\": \"Internal server error\"}"
                }
            }
        }
    }


.. _apigateway-api-tls-policy:

API TLS policy
==============

The TLS security policy and endpoint access mode for an API Gateway REST
API can be set using the :ref:`aws.apigateway#apiTlsPolicy-trait`. Smithy
writes the ``securityPolicy`` value to the
`x-amazon-apigateway-security-policy`_ extension and the optional
``endpointAccessMode`` value to the
`x-amazon-apigateway-endpoint-access-mode`_ extension in the generated
OpenAPI document.

The following Smithy model sets the TLS policy to ``TLS_1_2`` with a
``STRICT`` endpoint access mode:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.apigateway#apiTlsPolicy
    use aws.protocols#restJson1

    @restJson1
    @apiTlsPolicy(
        securityPolicy: "TLS_1_2"
        endpointAccessMode: "STRICT"
    )
    service Example {
      version: "2019-06-17"
    }

is converted to the following OpenAPI model:

.. code-block:: json

    {
        "openapi": "3.0.2",
        "info": {
            "title": "Example",
            "version": "2019-06-17"
        },
        "x-amazon-apigateway-security-policy": "TLS_1_2",
        "x-amazon-apigateway-endpoint-access-mode": "STRICT"
    }


.. _apigateway-endpoint-configuration:

Endpoint configuration
======================

The endpoint configuration for an API Gateway REST API can be set using the
:ref:`aws.apigateway#endpointConfiguration-trait`. Smithy writes the
``vpcEndpointIds`` and ``disableExecuteApiEndpoint`` values to the
`x-amazon-apigateway-endpoint-configuration`_ extension in the generated
OpenAPI document. For OpenAPI 3.0, this extension is placed under the
vendor extensions of the `Server object`_. A default server with a URL of
``/`` is added when the document does not define any servers. The ``types``
and ``ipAddressType`` members are not part of this extension and are
configured outside of the OpenAPI document at API import time.

The following Smithy model configures a private API with VPC endpoints and
disables the default ``execute-api`` endpoint:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    use aws.apigateway#endpointConfiguration
    use aws.protocols#restJson1

    @restJson1
    @endpointConfiguration(
        types: ["PRIVATE"]
        vpcEndpointIds: ["vpce-0212a4ababd5b8c3e"]
        disableExecuteApiEndpoint: true
        ipAddressType: "dualstack"
    )
    service Example {
      version: "2019-06-17"
    }

is converted to the following OpenAPI model:

.. code-block:: json

    {
        "openapi": "3.0.2",
        "info": {
            "title": "Example",
            "version": "2019-06-17"
        },
        "servers": [
            {
                "url": "/",
                "x-amazon-apigateway-endpoint-configuration": {
                    "vpcEndpointIds": ["vpce-0212a4ababd5b8c3e"],
                    "disableExecuteApiEndpoint": true
                }
            }
        ]
    }


.. _other-traits:

Other traits that influence API Gateway
=======================================

``aws.apigateway#apiKeyRequired``
    Requires an API key on individual operations for usage plan enforcement.
    The OpenAPI mapper adds an ``api_key`` security scheme and a per-operation
    security requirement on annotated operations.

``aws.apigateway#apiKeySource``
    Specifies the source of the caller identifier that will be used to
    throttle API methods that require a key. Converted into the
    `x-amazon-apigateway-api-key-source`_ OpenAPI extension.

``aws.apigateway#apiTlsPolicy``
    Configures the TLS security policy and endpoint access mode for a
    REST API. The ``securityPolicy`` value is written to the
    `x-amazon-apigateway-security-policy`_ extension; ``endpointAccessMode``
    is written to the `x-amazon-apigateway-endpoint-access-mode`_ extension
    when set.

``aws.apigateway#authorizers``
    Lambda authorizers to attach to the authentication schemes defined on
    this service.

    .. seealso:: See :ref:`authorizers`

``aws.apigateway#endpointConfiguration``
    Configures endpoint types, VPC endpoint IDs, default-endpoint disable
    flag, and IP address type for a REST API. ``vpcEndpointIds`` and
    ``disableExecuteApiEndpoint`` are written to the
    `x-amazon-apigateway-endpoint-configuration`_ extension on the
    `Server object`_; ``types`` and ``ipAddressType`` are configured
    outside of the OpenAPI document at API import time.

``aws.apigateway#gatewayResponses``
    Customizes error responses for authentication failures, integration
    errors, and other API Gateway-generated errors. Written to the
    `x-amazon-apigateway-gateway-responses`_ extension.

``aws.apigateway#minimumCompressionSize``
    Sets the minimum payload size at which response compression is applied.
    Written to the `x-amazon-apigateway-minimum-compression-size`_ extension.

``aws.apigateway#resourcePolicy``
    Attaches a resource policy to a REST API. Written to the
    `x-amazon-apigateway-policy`_ extension.

``aws.auth#cognitoUserPools``
    Adds Amazon Cognito User Pools authentication. Emits a
    ``securitySchemes`` entry in the generated OpenAPI document.

    .. seealso:: See :ref:`amazon-cognito-user-pools`

``aws.auth#cognitoUserPoolsScopes``
    Defines per-operation OAuth scopes for Cognito-authorized operations.
    When the scopes list is non-empty, the mapper emits a ``security``
    requirement on the operation that uses the ``aws.auth.cognitoUserPools``
    scheme name.

    .. seealso:: See :ref:`amazon-cognito-user-pools`


.. _apigateway-recommendations:

Recommendations and common workarounds
======================================

When a trait does not yet exist for a property you need on the generated
OpenAPI, or when values have to come from deployment-time variables, prefer
the patterns below over hand-editing the OpenAPI output.

Inject values with CloudFormation ``Fn::Sub``
---------------------------------------------

When deploying through CloudFormation, values like VPC endpoint IDs, Cognito
user pool ARNs, Lambda function ARNs, and IAM role ARNs are typically unknown
until stack creation. Smithy automatically wraps strings matching the
``${variable}`` pattern in an ``Fn::Sub`` intrinsic function at specific
well-known paths in the OpenAPI document:

.. code-block:: smithy

    @endpointConfiguration(
        types: ["PRIVATE"]
        vpcEndpointIds: ["${MyVpcEndpointId}"]
    )

At conversion time the list entry becomes ``{"Fn::Sub": "${MyVpcEndpointId}"}``
in the generated OpenAPI. The full list of substitution paths is documented
in :ref:`openapi-cfn-substitutions`. Paths outside that list are passed
through as literal strings; use ``jsonAdd`` for those.

Add OpenAPI output with ``jsonAdd``
-----------------------------------

For properties that do not yet have a Smithy trait, the
:ref:`jsonAdd <generate-openapi-setting-jsonAdd>` setting in
``smithy-build.json`` can insert arbitrary OpenAPI content at a specific JSON
pointer:

.. code-block:: json

    {
        "plugins": {
            "openapi": {
                "service": "smithy.example#Weather",
                "jsonAdd": {
                    "/x-amazon-apigateway-binary-media-types": ["image/png", "image/jpeg"]
                }
            }
        }
    }

Prefer a dedicated trait when one exists. ``jsonAdd`` bypasses Smithy
validation and is not portable to other OpenAPI consumers. Use it as an
escape hatch, not a default.

Replace tokens with ``substitutions``
-------------------------------------

:ref:`substitutions <generate-openapi-setting-substitutions>` performs a
literal string find-and-replace on the generated OpenAPI. This is useful
for build-time values that are known per-pipeline rather than per-deployment.
Values replaced by ``substitutions`` are not wrapped in ``Fn::Sub``, so
they become literal strings in the output. Prefer CloudFormation
substitutions for deployment-time values and ``substitutions`` for
build-time tokens.

Disable CloudFormation substitutions when targeting non-AWS deployers
---------------------------------------------------------------------

If the generated OpenAPI is not deployed through CloudFormation, set
:ref:`disableCloudFormationSubstitution <generate-openapi-apigateway-setting-disableCloudFormationSubstitution>`
to ``true`` so that strings containing ``${...}`` are passed through
unchanged.


Amazon API Gateway limitations
==============================

The ``default`` property in OpenAPI is not currently supported by Amazon
API Gateway. The ``default`` property is automatically removed from OpenAPI
models when they are generated for Amazon API Gateway. Additionally, ``default``
values will not be set on ``$ref`` pointers or wrapped in an ``allOf`` as
described in :ref:`disableDefaultValues <generate-openapi-setting-disableDefaultValues>`.


-------------------------------
Converting to OpenAPI with code
-------------------------------

Developers that need more advanced control over the Smithy to OpenAPI
conversion can use the ``software.amazon.smithy:smithy-openapi`` Java library
to perform the conversion.

First, you'll need to get a copy of the library. The following example
shows how to install ``software.amazon.smithy:smithy-openapi`` through Gradle:

.. tab:: Kotlin

    .. code-block:: kotlin
        :caption: build.gradle.kts

        dependencies {
            implementation("software.amazon.smithy:smithy-openapi:__smithy_version__")
        }

.. tab:: Groovy

    .. code-block:: groovy
        :caption: build.gradle

        dependencies {
            implementation 'software.amazon.smithy:smithy-openapi:__smithy_version__'
        }

Next, you need to create and configure an ``OpenApiConverter``:

.. code-block:: java

    import software.amazon.smithy.model.shapes.ShapeId;
    import software.amazon.smithy.openapi.OpenApiConfig;
    import software.amazon.smithy.openapi.fromsmithy.OpenApiConverter;
    import software.amazon.smithy.openapi.model.OpenApi;

    OpenApiConverter converter = OpenApiConverter.create();

    // Add any necessary configuration settings.
    OpenApiConfig config = new OpenApiConfig();
    config.setService(ShapeId.from("example.weather#Weather"));
    converter.config(config);

    // Generate the OpenAPI schema.
    OpenApi result = converter.convert(myModel);

The conversion process is highly extensible through
``software.amazon.smithy.openapi.fromsmithy.Smithy2OpenApiExtension``
`service providers`_. See the Javadocs for more information.

.. _OpenAPI: https://github.com/OAI/OpenAPI-Specification
.. _Amazon API Gateway: https://aws.amazon.com/api-gateway/
.. _software.amazon.smithy:smithy-openapi: https://search.maven.org/search?q=g:software.amazon.smithy%20and%20a:smithy-openapi
.. _x-amz-meta-* headers: https://docs.aws.amazon.com/AmazonS3/latest/API/RESTObjectPUT.html
.. _Amazon API Gateway extensions: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions.html
.. _service providers: https://docs.oracle.com/javase/tutorial/sound/SPI-intro.html
.. _Smithy Gradle plugin: https://github.com/smithy-lang/smithy-gradle-plugin
.. _x-amazon-apigateway-binary-media-types: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-binary-media-types.html
.. _x-amazon-apigateway-request-validators: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-request-validators.html
.. _x-amazon-apigateway-request-validator: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-request-validator.html
.. _intrinsic functions: https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/intrinsic-function-reference.html
.. _`Fn::Sub`: https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/intrinsic-function-reference-sub.html
.. _x-amazon-apigateway-api-key-source: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-api-key-source.html
.. _OpenAPI tags: https://github.com/OAI/OpenAPI-Specification/blob/master/versions/3.0.3.md#tagObject
.. _OpenAPI Data types: https://github.com/OAI/OpenAPI-Specification/blob/master/versions/3.0.3.md#data-types
.. _HTTP API: https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api.html
.. _REST API: https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-rest-api.html
.. _OpenAPI security schemes: https://github.com/OAI/OpenAPI-Specification/blob/master/versions/3.0.3.md#securitySchemeObject
.. _x-amazon-apigateway-authorizer: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-authorizer.html
.. _Lambda authorizers: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-authorizer.html
.. _API Gateway's API key usage plans: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-api-usage-plans.html
.. _OpenAPI specification extension: https://spec.openapis.org/oas/v3.1.0#specification-extensions
.. _integration's passthroughBehavior: https://docs.aws.amazon.com/apigateway/latest/developerguide/integration-passthrough-behaviors.html
.. _gradle installed: https://gradle.org/install/
.. _x-amazon-apigateway-gateway-responses: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-gateway-responses.html
.. _x-amazon-apigateway-security-policy: https://docs.aws.amazon.com/apigateway/latest/developerguide/openapi-extensions-security-policy.html
.. _x-amazon-apigateway-endpoint-access-mode: https://docs.aws.amazon.com/apigateway/latest/developerguide/openapi-extensions-endpoint-access-mode.html
.. _x-amazon-apigateway-endpoint-configuration: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-swagger-extensions-endpoint-configuration.html
.. _Server object: https://github.com/OAI/OpenAPI-Specification/blob/main/versions/3.0.0.md#server-object
.. _x-amazon-apigateway-minimum-compression-size: https://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-openapi-minimum-compression-size.html
.. _x-amazon-apigateway-policy: https://docs.aws.amazon.com/apigateway/latest/developerguide/openapi-extensions-policy.html
.. _Application Load Balancer (ALB): https://docs.aws.amazon.com/elasticloadbalancing/latest/application/introduction.html
.. _Network Load Balancer (NLB): https://docs.aws.amazon.com/elasticloadbalancing/latest/network/introduction.html
.. _VPC Links V2: https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-vpc-links-v2.html
