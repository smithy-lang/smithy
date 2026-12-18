.. _documentation-traits:

--------------------
Documentation traits
--------------------

Documentation traits describe shapes in the model in a way that does not
materially affect the semantics of the model.


.. smithy-trait:: smithy.api#deprecated
.. _deprecated-trait:

``deprecated`` trait
====================

Summary
    Marks a shape or member as deprecated.
Trait selector
    ``*``
Value type
    ``structure``

The ``deprecated`` trait is a structure that supports the following members:

.. list-table::
    :header-rows: 1
    :widths: 10 25 65

    * - Property
      - Type
      - Description
    * - message
      - ``string``
      - Provides a plain text message for a deprecated shape or member.
    * - since
      - ``string``
      - Provides a plain text date or version for when a shape or member was
        deprecated.

.. code-block:: smithy

    @deprecated
    string SomeString

    @deprecated(message: "This shape is no longer used.", since: "1.3")
    string OtherString


.. smithy-trait:: smithy.api#documentation
.. _documentation-trait:

``documentation`` trait
=======================

Summary
    Adds documentation to a shape or member using the CommonMark_ format.
Trait selector
    ``*``
Value type
    ``string``

.. code-block:: smithy

    @documentation("This *is* documentation about the shape.")
    string MyString


Effective documentation
-----------------------

The *effective documentation trait* of a shape is resolved using the following
process:

#. Use the ``documentation`` trait of the shape, if present.
#. If the shape is a :ref:`member`, then use the ``documentation`` trait of
   the shape targeted by the member, if present.

For example, given the following model,

.. code-block:: smithy

    structure Foo {
        @documentation("Member documentation")
        baz: Baz

        bar: Baz

        qux: String
    }

    @documentation("Shape documentation")
    string Baz

the effective documentation of ``Foo$baz`` resolves to "Member documentation",
``Foo$bar`` resolves to "Shape documentation", ``Foo$qux`` is not documented,
``Baz`` resolves to "Shape documentation", and ``Foo`` is not documented.


.. smithy-trait:: smithy.api#examples
.. _examples-trait:

``examples`` trait
==================

Summary
    Provides example inputs and outputs for operations.
Trait selector
    ``operation``
Value type
    ``list`` of example structures

Each ``example`` trait value is a structure with the following members:

.. list-table::
    :header-rows: 1
    :widths: 10 10 80

    * - Property
      - Type
      - Description
    * - title
      - ``string``
      - **Required**. A short title that defines the example.
    * - documentation
      - ``string``
      - A longer description of the example in the CommonMark_ format.
    * - input
      - ``document``
      - Provides example input parameters for the operation. Each key is
        the name of a top-level input structure member, and each value is the
        value of the member.
    * - output
      - ``document``
      - Provides example output parameters for the operation. Each key is
        the name of a top-level output structure member, and each value is the
        value of the member.
    * - error
      - :ref:`examples-ErrorExample-structure`
      - Provides an error shape ID and example error parameters for the
        operation.
    * - before
      - ``document``
      - A snapshot of resource state before the call, used to evaluate operation
        :ref:`contracts <contracts-trait>`. This is model-only: it is never
        part of the wire data. See the :ref:`jmespath-data-model`.
    * - after
      - ``document``
      - A snapshot of resource state after the call, used to evaluate operation
        :ref:`contracts <contracts-trait>`. This is model-only: it is never
        part of the wire data. See the :ref:`jmespath-data-model`.
    * - allowConstraintErrors
      - ``boolean``
      - Set to true to lower input constraint trait validations to warnings.
        This can only be set when ``error`` is provided.

A value for ``output`` or ``error`` SHOULD be provided. However, both
MUST NOT be defined for the same example.

.. code-block:: smithy

    @readonly
    operation MyOperation {
        input: MyOperationInput
        output: MyOperationOutput
        errors: [MyOperationError]
    }

    apply MyOperation @examples([
        {
            title: "Invoke MyOperation"
            input: {
                tags: ["foo", "baz", "bar"]
            }
            output: {
                status: "PENDING"
            }
        }
        {
            title: "Another example for MyOperation"
            input: {
                foo: "baz"
            }
            output: {
                status: "PENDING"
            }
        }
        {
            title: "Error example for MyOperation"
            input: {
                foo: "!"
            }
            error: {
                shapeId: MyOperationError
                content: {
                    message: "Invalid 'foo'. Special character not allowed."
                }
            },
            allowConstraintErrors: true
        }
    ])


.. _examples-ErrorExample-structure:

``ErrorExample`` structure
--------------------------

The ``ErrorExample`` structure defines an error example using the following
members:

.. list-table::
    :header-rows: 1
    :widths: 10 10 80

    * - Property
      - Type
      - Description
    * - shapeId
      - :ref:`shape-id`
      - The shape ID of the error in this example. This shape ID MUST be of
        a structure shape with the error trait. The structure shape MUST be
        bound as an error to the operation this example trait is applied to.
    * - content
      - ``document``
      - Provides example error parameters for the operation. Each key is
        the name of a top-level error structure member, and each value is the
        value of the member.


.. smithy-trait:: smithy.api#externalDocumentation
.. _externalDocumentation-trait:

``externalDocumentation`` trait
===============================

Summary
    Provides named links to external documentation for a shape.
Trait selector
    ``*``
Value type
    ``map`` of ``string`` containing a name to ``string`` containing a valid
    URL.

.. code-block:: smithy

    @externalDocumentation(
        "Homepage": "https://www.example.com/"
        "API Reference": "https://www.example.com/api-ref"
    )
    service MyService {
        version: "2006-03-01"
    }


.. smithy-trait:: smithy.api#synthetic
    :package: smithy-model
.. _synthetic-trait:

``synthetic`` trait
===================

.. versionadded:: 2.1

Summary
    Marks a shape as produced by the model assembler rather than written by a
    model author, such as the synthetic list and map shapes created by
    :ref:`inline collection declarations <idl-inline-collections>`.
Trait selector
    ``:is(list, map)``
Value type
    Annotation trait

A model MUST NOT apply this trait manually, only the assembler may attach it.
A shape that carries it MUST be named using the reserved ``_Synthetic`` prefix.

The trait is serialized in the :ref:`JSON AST <json-ast>` so that AST
consumers can tell generated shapes apart from authored ones. It is never
serialized in the IDL, where the IDL 2.1 inline collection syntax carries the
same information.
The following two models are therefore equivalent:

.. code-block:: json

    {
        "smithy": "2.1",
        "shapes": {
            "smithy.example#_SyntheticListOf__String": {
                "type": "list",
                "member": {
                    "target": "smithy.api#String"
                },
                "traits": {
                    "smithy.api#synthetic": {}
                }
            },
            "smithy.example#Playlist": {
                "type": "structure",
                "members": {
                    "songs": {
                        "target": "smithy.example#_SyntheticListOf__String"
                    }
                }
            }
        }
    }

.. code-block:: smithy

    $version: "2.1"
    namespace smithy.example

    structure Playlist {
        songs: [String]
    }


.. smithy-trait:: smithy.api#internal
.. _internal-trait:

``internal`` trait
==================

Summary
    Shapes marked with the internal trait are meant only for internal use.
    Tooling can use the ``internal`` trait to filter out shapes from models
    that are not intended for external customers.
Trait selector
    ``*``
Value type
    Annotation trait

As an example, a service team may wish to use a version of a model that
includes features that are only available to internal customers within the
same company, whereas clients for external customers could be built from a
filtered version of the model.

.. code-block:: smithy

    structure MyStructure {
        foo: String

        @internal
        bar: String
    }


.. smithy-trait:: smithy.api#recommended
.. _recommended-trait:

``recommended`` trait
=====================

Summary
    Indicates that a structure member SHOULD be set. This trait is useful when
    the majority of use cases for a structure benefit from providing a value
    for a member, but the member is not actually :ref:`required <required-trait>`
    or cannot be made required backward compatibly.
Trait selector
    ``structure > member``
Value type
    Structure with the following members:

    .. list-table::
        :header-rows: 1
        :widths: 10 10 80

        * - Property
          - Type
          - Description
        * - reason
          - ``string``
          - Provides a reason why the member is recommended.
Conflicts with
   :ref:`required-trait`

.. code-block:: smithy

    @input
    structure PutContentsInput {
        @required
        contents: String

        @recommended(reason: "Validation will reject contents if they are invalid.")
        validateContents: Boolean
    }


.. smithy-trait:: smithy.api#sensitive
.. _sensitive-trait:

``sensitive`` trait
===================

Summary
    Indicates that the data stored in the shape is sensitive and MUST be
    handled with care.
Trait selector
    ``:not(:is(service, operation, resource, member))``

    *Any shape that is not a service, operation, resource, or member.*
Value type
    Annotation trait

Sensitive data MUST NOT be exposed in things like exception messages or log
output. Application of this trait SHOULD NOT affect wire logging
(i.e., logging of all data transmitted to and from servers or clients).

.. code-block:: smithy

    @sensitive
    string MyString


.. smithy-trait:: smithy.api#since
.. _since-trait:

``since`` trait
===============

Summary
    Defines the version or date in which a shape or member was added to
    the model.
Trait selector
    ``*``
Value type
    ``string`` representing the date it was added.


.. smithy-trait:: smithy.api#tags
.. _tags-trait:

``tags`` trait
==============

Summary
    Tags a shape with arbitrary tag names that can be used to filter and group
    shapes in the model.
Trait selector
    ``*``
Value type
    ``[string]``

Tools can use these tags to filter shapes that should not be visible for a
particular consumer of a model. The string values that can be provided to the
tags trait are arbitrary and up to the model author.

.. code-block:: smithy

    @tags(["experimental", "public"])
    string SomeStructure {}


.. smithy-trait:: smithy.api#title
.. _title-trait:

``title`` trait
===============

Summary
    Defines a proper name for a shape. This title can be
    used in automatically generated documentation and other contexts to
    provide a user friendly name for a shape.
Trait selector
    ``*``
Value type
    ``string``

.. code-block:: smithy

    $version: "2"
    namespace acme.example

    @title("ACME Simple Image Service")
    service MySimpleImageService {
        version: "2006-03-01"
    }


.. smithy-trait:: smithy.api#unstable
.. _unstable-trait:

``unstable`` trait
==================

Summary
    Indicates a shape is unstable and MAY change in the future. This trait can
    be applied to trait shapes to indicate that a trait is unstable or
    experimental. If possible, code generators SHOULD use this trait to warn
    when code generated from unstable features are used.

    An optional ``featureId`` member associates the shape with a preview
    feature defined by the :ref:`unstableFeatures trait
    <unstableFeatures-trait>` of an enclosing service. Backward-incompatible
    changes to shapes in a preview feature are relaxed by Smithy Diff; see
    :ref:`preview-feature-diff`.
Trait selector
    ``*``
Value type
    ``structure``

The ``unstable`` trait is a structure that supports the following optional
member:

.. list-table::
    :header-rows: 1
    :widths: 10 25 65

    * - Property
      - Type
      - Description
    * - featureId
      - ``string``
      - Associates the shape with a preview feature. When set, the value MUST
        match a key defined in the :ref:`unstableFeatures trait
        <unstableFeatures-trait>` of every service that encloses the shape, and
        is limited to 100 characters. When omitted, the shape is marked
        unstable but is not part of any preview feature.

.. code-block:: smithy

    @unstable
    string MyString

The following example marks an operation as part of a preview feature:

.. code-block:: smithy

    @unstable(featureId: "MYSERVICE_FIRST_PREVIEW")
    operation MyPreviewOperation {}


.. smithy-trait:: smithy.api#unstableFeatures
.. _unstableFeatures-trait:

``unstableFeatures`` trait
==========================

Summary
    Defines the preview features offered by a service, keyed by ``featureId``.
    Each entry provides the metadata for one preview feature that is referenced
    by the :ref:`unstable trait <unstable-trait>` of the shapes that make up the
    feature.
Trait selector
    ``service``
Value type
    ``map`` of ``featureId`` (``string``) to feature metadata structures

Each value of the ``unstableFeatures`` map is a structure that supports the
following members:

.. list-table::
    :header-rows: 1
    :widths: 10 25 65

    * - Property
      - Type
      - Description
    * - message
      - ``string``
      - A message to customers describing the preview feature. When omitted,
        tools SHOULD use a default message indicating that the shape is in
        preview and is subject to change.
    * - reason
      - ``string``
      - The reason the feature is unstable. Currently only supported value is
        ``PREVIEW``, indicating that the feature is offered as a public
        preview.
    * - since
      - ``string``
      - **Required**. The date the feature became unstable, in
        ``YYYY-MM-DD`` format. Once set, the value cannot be updated.

A shape becomes part of a preview feature by applying the :ref:`unstable trait
<unstable-trait>` with a ``featureId`` that matches a key in the enclosing
service's ``unstableFeatures`` trait. A single ``featureId`` MAY be referenced
by multiple shapes that release together as one preview feature. Every
``featureId`` referenced by an ``unstable`` trait MUST be defined in the
enclosing service's ``unstableFeatures`` trait, and every ``featureId``
defined in a service's ``unstableFeatures`` trait MUST be referenced by at
least one ``unstable`` trait on a shape in the closure of that service.

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    @unstableFeatures(
        MYSERVICE_FIRST_PREVIEW: {
            message: "This is my preview operation and is subject to change!"
            reason: "PREVIEW"
            since: "2026-10-08"
        }
    )
    service MyService {
        operations: [MyPreviewOperation]
    }

    @unstable(featureId: "MYSERVICE_FIRST_PREVIEW")
    operation MyPreviewOperation {}


.. _CommonMark: https://spec.commonmark.org/
