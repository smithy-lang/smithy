---------------
Resource traits
---------------

.. smithy-trait:: smithy.api#nestedProperties
.. _nested-properties-trait:

``nestedProperties`` trait
==========================

Summary
    Allows the binding of resource properties to occur within a nested structure
    deeper than the lifecycle operation's input or output shape, or within the
    element structure of a list targeted by a collection operation's input or
    output member.
Trait selector
    ``operation -[input, output]-> structure > member :test(> structure, > list > member > structure)``

    *A member of a top-level input or output structure member targeting a structure or a list of structures*
Value type
    Annotation trait.

By default, resource properties are resolved by looking at top-level input and
output members. The ``@nestedProperties`` trait is used when the properties of
a resource are nested one level deeper than top-level input and output members.

.. code-block:: smithy

    resource Forecast {
        properties: { chanceOfRain: Float }
        read: GetForecast
    }

    @readonly
    operation GetForecast {
       output: GetForecastOutput
    }

    structure GetForecastOutput {
        @nestedProperties
        forecastData: ForecastData
    }

    structure ForecastData for Forecast {
        $chanceOfRain
    }

.. seealso::

    Member :ref:`target elision syntax <idl-target-elision>` is used to define
    structure members for a resource property, identifier, or mixin member that
    do not repeat the target definition.


The shape targeted by the member marked with this trait will have its members
used for resource property bindings. These members may not use
:ref:`property-trait`, or :ref:`notProperty-trait`, and Smithy will not perform
any resource property binding exclusion or bindings with mismatched property names.

.. smithy-trait:: smithy.api#notProperty
.. _notproperty-trait:

``notProperty`` trait
=====================

Summary
    Indicates that a top-level input or output shape member is not bound to a
    resource property. This trait can also mark another trait as a carrier for
    ``@notProperty`` so that if that trait is applied to a member, the member
    is considered implicitly marked with ``@notProperty``.
Trait selector
    ``:is(operation -[input, output]-> structure > member, operation -[input, output]-> structure > member > list > member > structure > member, [trait|trait])``

    *A top-level member of an operation's input or output shape, or a trait*
Value type
    Annotation trait.

By default, top-level input and output members of lifecycle operations must
be bound to a resource property or identifier. Members that are neither must
have this trait applied, or be annotated with a different trait that has this
trait applied.

Use this trait on a resource operation input or output member that explicitly
has a purpose unrelated to reading or writing resource properties. Also use
this trait on a custom defined Smithy trait used to annotate input or output
members for purposes unrelated to resource property modeling such as an
idempotency token.

.. code-block:: smithy

    resource Forecast {
        properties: { chanceOfRain: Float }
        update: UpdateForecast
    }

    operation UpdateForecast {
       input: UpdateForecastInput
    }

    structure UpdateForecastInput for Forecast {
        $chanceOfRain

        @notProperty
        dryRun: Boolean

        @idempotencyToken
        clientToken: String
    }


.. smithy-trait:: smithy.api#noReplace
.. _noReplace-trait:

``noReplace`` trait
===================

Summary
    Indicates that the :ref:`put lifecycle <put-lifecycle>` operation of a
    resource can only be used to create a resource and cannot replace an
    existing resource.
Trait selector
    ``resource:test(-[put]->)``

    *A resource with a put lifecycle operation*
Value type
    Annotation trait.

By default, ``put`` lifecycle operations are assumed to both create and
replace an existing resource. Some APIs, however, do not support this
behavior and require that a resource is first deleted before it can be
replaced.

For example, this is the behavior of Amazon DynamoDB's CreateTable_
operation. The "Table" resource identifier, "TableName", is provided by the
client, making it appropriate to model in Smithy as a ``put`` lifecycle
operation. However, ``UpdateTable`` is used to update a table and attempting
to call ``CreateTable`` on a table that already exists will return an error.

.. code-block:: smithy

    @noReplace
    resource Table {
        put: CreateTable
    }

    @idempotent
    operation CreateTable {
        // ...
    }

The ``noReplace`` trait only applies to the resource's ``put`` lifecycle
operation. An operation bound to a resource with the :ref:`putsResources-trait`
instead declares the same behavior with the binding's ``noReplace`` member.


.. smithy-trait:: smithy.api#property
.. _property-trait:

``property`` trait
==================

Summary
    Binds a top-level input or output structure member to a resource
    property with a different name.
Trait selector
    ``structure > member``

    *A top-level member of an operation's input or output shape*
Value type
    An object with the following properties:

    .. list-table::
       :header-rows: 1
       :widths: 10 23 67

       * - Property
         - Type
         - Description
       * - name
         - ``string``
         - **Required** Name of the resource property to bind the member to.

By default, top-level input or output shape members are bound to the resource
property with the same name. In situations where this isn't possible, this
trait can be used to specify which property the member is bound to.

.. admonition:: Note
    :class: tip

    This trait should only be used for existing service APIs that need to
    maintain backwards compatibility with input and output structures, while
    enabling Smithy's resource property modeling and validation.

.. code-block:: smithy

    resource Forecast {
        properties: { chanceOfRain: Float }
        read: GetForecast
    }

    @readonly
    operation GetForecast {
       output: GetForecastOutput
    }

    structure GetForecastOutput {
        @property(name: "chanceOfRain")
        howLikelyToRain: Float
    }


.. smithy-trait:: smithy.api#references
.. _references-trait:

``references`` trait
====================

Summary
    Defines a design-time reference to :ref:`resource` shapes. Resource
    references allow tooling to understand the relationships between
    resources and how to dereference the location of a resource.
Trait selector
    ``:is(structure, string)``

    *Any structure or string*
Value type
    ``list`` of ``Reference`` structures

``Reference`` structure
-----------------------

The ``references`` trait is a list of ``Reference`` structures that contain
the following members:

.. list-table::
    :header-rows: 1
    :widths: 10 23 67

    * - Property
      - Type
      - Description
    * - service
      - :ref:`shape-id`
      - The absolute shape ID of the service to which the resource is bound.
        As with the ``resource`` property, the provided shape ID is not
        required to be resolvable at build time.
    * - resource
      - :ref:`shape-id`
      - **Required**. The absolute shape ID of the referenced resource.

        The provided shape ID is not required to be part of the model;
        references may refer to resources in other models without directly
        depending on the external package in which the resource is defined.
        The reference will not be resolvable at build time but MAY be resolvable
        at runtime if the tool has loaded more than one model.
    * - ids
      - ``map<string, string>``
      - Defines a mapping of each resource identifier name to a structure
        member name that provides its value. Each key in the map MUST refer
        to one of the identifier names in the identifiers property of the
        resource, and each value in the map MUST refer to a valid structure
        member name that targets a string shape.

        - This property MUST be omitted if the ``references`` trait is applied
          to a string shape.
        - This property MAY be omitted if the identifiers of the resource
          can be :ref:`mapped implicitly <implicit-ids>`.
    * - rel
      - ``string``
      - Defines the semantics of the relationship. The ``rel`` property SHOULD
        contain a link relation as defined in :rfc:`5988#section-4` (i.e.,
        this value SHOULD contain either a `standard link relation`_ or URI).
    * - name
      - ``string``
      - An optional name that identifies the reference. Tooling MAY use the name
        to refer to this specific reference, for example to project it into an
        expression language (see the :ref:`jmespath-data-model`). The name MUST
        NOT collide with a member of the structure, or with the name of any
        other reference in the set.

Runtime resolution of references
--------------------------------

References MAY NOT be resolvable at runtime in the following circumstances:

#. The members that make up the ``ids`` are not present in a structure at
   runtime (e.g., a member is not marked as :ref:`required-trait`)
#. The targeted resource and/or service shape is not part of the model
#. The reference is bound to a specific service that is unknown to the tool

Implicit identifier mappings example
------------------------------------

The following example creates a reference to a ``HistoricalForecast`` resource
(a resource that requires the "forecastId" and "historicalId" identifiers):

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    resource HistoricalForecast {
        identifiers: {
            forecastId: ForecastId
            historicalId: HistoricalForecastId
        }
    }

    @references([{resource: HistoricalForecast}])
    structure HistoricalReference {
        forecastId: ForecastId
        historicalId: HistoricalForecastId
    }

Notice that in the above example, the identifiers of the resource were not
explicitly mapped to structure members. This is because the targeted structure
contains members with names that match the names of the identifiers of the
``HistoricalForecast`` resource.

Explicit identifier mappings example
------------------------------------

Explicit mappings between identifier names and structure member names can be
defined if needed. For example:

.. code-block:: smithy

    $version: "2"
    namespace smithy.example

    @references([
        {
            resource: HistoricalForecast
            ids: {
                forecastId: "customForecastId"
                historicalId: "customHistoricalId"
            }
        }
    ])
    structure AnotherHistoricalReference {
        customForecastId: String
        customHistoricalId: String
    }

Additional examples
-------------------

The following example defines several references:

.. code-block:: smithy

    @references([
        {resource: Forecast}
        {resource: ShapeName}
        {resource: Meteorologist}
        {
            resource: com.foo.baz#Object
            service: com.foo.baz#Service
            ids: {bucket: "bucketName", object: "objectKey"}
        ])
    structure ForecastInformation {
        someId: SomeShapeIdentifier

        @required
        forecastId: ForecastId

        @required
        meteorologistId: MeteorologistId

        @required
        otherData: SomeOtherShape

        @required
        bucketName: BucketName

        @required
        objectKey: ObjectKey
    }

References on string shapes
---------------------------

A reference can be formed on a string shape for resources that have one
identifier. References applied to a string shape MUST omit the "ids"
property in the reference.

.. code-block:: smithy

    resource SimpleResource {
        identifiers: {
            foo: String
        }
    }

    @references([{resource: SimpleResource}])
    string SimpleResourceReference


.. _implicit-ids:

Implicit ids
------------

The "ids" property of a reference MAY be omitted in any of the following
conditions:

1. The shape that the references trait is applied to is a string shape.
2. The shape that the references trait is applied to is a structure shape
   and all of the identifier names of the resource have corresponding member
   names that target string shapes.


.. smithy-trait:: smithy.api#resourceIdentifier
.. _resourceIdentifier-trait:

``resourceIdentifier`` trait
============================

Summary
    Indicates that the targeted structure member provides an identifier for a
    resource.
Trait selector
    ``structure > :test(member[trait|required] > string)``

    *Any required member of a structure that targets a string*
Value type
    ``string``

The ``resourceIdentifier`` trait may only be used on members of structures for
operations bound to resources. The string value provided must correspond to the
name of an identifier for said resource. The trait is not required when the
name of the structure member is an exact match for the name of the resource
identifier.

.. code-block:: smithy

    resource File {
        identifiers: {
            directory: "String"
            fileName: "String"
        }
        read: GetFile
    }

    @readonly
    operation GetFile {
        input: GetFileInput
        output: GetFileOutput
        errors: [NoSuchResource]
    }

    @input
    structure GetFileInput for File {
        @required
        $directory

        // resourceIdentifier is used because the input member name
        // does not match the resource identifier name
        @resourceIdentifier("fileName")
        @required
        name: String
    }

.. _resource-lifecycle-association-traits:

Resource lifecycle association traits
=====================================

The ``createsResources``, ``putsResources``, ``readsResources``,
``updatesResources``, and ``deletesResources`` traits declare which resources an
operation affects when that relationship is not expressed through a resource's
standard lifecycle operations. They let tooling understand, from the model
alone, that an operation creates, replaces, reads, updates, or deletes one or
more resources, and where to find the affected resources' identifiers and
properties.

These traits are useful for operations that a 1:1 resource lifecycle cannot
express, such as batch operations, operations that affect several resource
types at once, or operations that are not bound to the resource they affect.

For an operation that is bound to a resource's standard lifecycle, including a
``list`` or other collection operation, resource properties and identifiers are
bound through the operation's members, and the :ref:`nested-properties-trait` is
used to bind them within a list element. These traits are for the operations
that fall outside that standard lifecycle binding, and they locate identifiers
and properties explicitly with :ref:`JMESPath <supported-jmespath>` rather than
by member binding.

Each trait is a ``list`` of bindings. A binding names a resource and,
optionally, declares where the resource's identifiers and properties are
located in the operation's input or output.

A trait MUST NOT contain more than one binding for the same resource. To affect
several instances of a resource, use a single binding that locates them with a
:ref:`projection <supported-jmespath>`, such as ``items[].itemId``. An operation
can bind the same resource in different lifecycle traits, for example to both
read and delete it.

Identifiers, properties, and sides
----------------------------------

A binding can locate two independent kinds of information about the resource:

* **identifiers**: where the affected resource's identifiers are located.
* **properties**: where the affected resource's properties are located.

Identifiers and properties each resolve against a fixed side of the operation,
determined by the trait:

.. list-table::
    :header-rows: 1
    :widths: 34 33 33

    * - Trait
      - Identifiers side
      - Properties side
    * - ``createsResources``
      - output
      - input
    * - ``putsResources``
      - input
      - input
    * - ``readsResources``
      - input
      - output
    * - ``updatesResources``
      - input
      - input
    * - ``deletesResources``
      - input
      - (none)

The sides reflect where the data lives: a created resource's identifier is
generated into the output while its properties are supplied in the input; a read
resource is selected by an identifier in the input and its state is returned in
the output; and so on. ``deletesResources`` does not locate properties, because
a resource is deleted by its identifier alone.

Specifying identifiers and properties
-------------------------------------

Identifiers and properties are each optional and are specified in one of three
ways:

* **Explicit**: an ``identifiers`` or ``properties`` map associates each
  resource identifier or property name with a :ref:`JMESPath <supported-jmespath>`
  expression that locates its value on the appropriate side.
* **Inferred**: an ``identifiersFrom`` or ``propertiesFrom`` expression points
  at a nested structure or a projection whose members are matched by name to the
  resource's identifiers or properties. The :ref:`resourceIdentifier-trait` and
  :ref:`property-trait` reconcile name differences and decide whether a member is
  an identifier or a property. A member with the ``resourceIdentifier`` trait, or
  with another trait that is marked with the :ref:`notProperty-trait`, is not
  bound to a property.

  The structure may carry both the resource's identifiers and its properties.
  When inferring properties, a member that matches an identifier is not
  inferred, and when inferring identifiers, a member that matches a property is
  not inferred. Such a member must still target the shape of the identifier or
  property it matches.

  Any other member is an error unless it is excluded, either with the
  ``notProperty`` trait where its selector allows it or with another trait that
  is marked with ``notProperty``.
* **Unspecified**: neither the explicit map nor the ``...From`` pointer is set.
  The binding only asserts that the operation affects the resource; nothing is
  inferred and nothing is validated for it. For example,
  ``@createsResources([{resource: Forecast}])`` states only that the operation
  creates a ``Forecast``.

The explicit map and the ``...From`` pointer may be combined; the map overrides
inference for a given name. The value located for an identifier must match the
resource identifier's target shape, and the value located for a property must
match the resource property's target shape.

A property that a binding locates satisfies the requirement that every declared
:ref:`resource property <resource-properties>` is used. A property only counts as
located when its locator or ``...From`` pointer resolves against the operation's
input or output. A binding on the resource's own lifecycle operation of the same
kind, such as ``@readsResources`` on the resource's ``read`` operation, is
redundant and does not count; that operation's members are bound to the resource
directly.

.. _supported-jmespath:

Supported JMESPath
------------------

Locators and ``...From`` pointers use a structural subset of JMESPath: field
access, subexpressions, wildcard projections (``[*]``), flatten (``[]``), and
the current node. Functions, filters, comparators, index and slice expressions,
and multi-select expressions are not supported. A ``...From`` pointer must
resolve to a nested structure or a projection of structures. It must not resolve
to the whole input or output root, nor to a list, map, or scalar.

Binding structures
------------------

``createsResources``, ``readsResources``, and ``updatesResources`` use the
``ResourceLifecycleBinding`` structure, which has the following members:

.. list-table::
    :header-rows: 1
    :widths: 20 33 47

    * - Property
      - Type
      - Description
    * - resource
      - :ref:`shape-id`
      - **Required**. The absolute shape ID of the affected resource. Must
        target a :ref:`resource` shape.
    * - identifiers
      - ``map<string, ResourceMemberBinding>``
      - Explicit map of resource identifier name to a locator for its value.
    * - identifiersFrom
      - ``string``
      - Structural JMESPath pointing at a nested structure or projection from
        whose members identifiers are inferred by name.
    * - properties
      - ``map<string, ResourceMemberBinding>``
      - Explicit map of resource property name to a locator for its value.
    * - propertiesFrom
      - ``string``
      - Structural JMESPath pointing at a nested structure or projection from
        whose members properties are inferred by name.

``putsResources`` uses the ``ResourcePutBinding`` structure, which is identical
to ``ResourceLifecycleBinding`` but adds the following member:

.. list-table::
    :header-rows: 1
    :widths: 20 33 47

    * - Property
      - Type
      - Description
    * - noReplace
      - ``boolean``
      - Indicates that the operation can only create the resource and cannot
        replace an existing one. Defaults to ``false``. This is the binding
        counterpart of the :ref:`noReplace-trait`, which applies only to a
        resource's ``put`` lifecycle operation.

``deletesResources`` uses the ``ResourceDeletionBinding`` structure, which is
identical to ``ResourceLifecycleBinding`` but omits the ``properties`` and
``propertiesFrom`` members.

All three structures locate values with the ``ResourceMemberBinding`` structure,
which has the following members:

.. list-table::
    :header-rows: 1
    :widths: 20 33 47

    * - Property
      - Type
      - Description
    * - path
      - ``string``
      - **Required**. A structural JMESPath expression that locates the value in
        the operation input or output.

.. smithy-trait:: smithy.api#createsResources
.. _createsResources-trait:

``createsResources`` trait
--------------------------

Summary
    Declares which resources an operation creates. Identifiers are located in
    the output; properties are located in the input.
Trait selector
    ``operation``
Value type
    ``list`` of ``ResourceLifecycleBinding`` structures.

Removing a binding or changing a binding's ``resource`` is a breaking change.

.. code-block:: smithy

    @createsResources([
        {
            resource: Table
            identifiersFrom: "table"
        }
    ])
    operation RestoreTable {
        input: RestoreTableInput
        output: RestoreTableOutput
    }

    @output
    structure RestoreTableOutput {
        table: TableRef
    }

    structure TableRef for Table {
        $tableName
    }

.. smithy-trait:: smithy.api#putsResources
.. _putsResources-trait:

``putsResources`` trait
-----------------------

Summary
    Declares which resources an operation creates or replaces with put
    semantics (a caller-provided identifier). Identifiers and properties are
    both located in the input.
Trait selector
    ``operation``
Value type
    ``list`` of ``ResourcePutBinding`` structures.

Removing a binding or changing a binding's ``resource`` is a breaking change.
Changing a binding's ``noReplace`` is reported as a warning, because it changes
whether consumers treat the operation as able to replace the resource. Adding or
removing an explicit ``false`` is reported the same way, although it does not
change the meaning.

.. code-block:: smithy

    @putsResources([
        {
            resource: Forecast
            identifiers: { forecastId: { path: "forecastId" } }
            properties: { chanceOfRain: { path: "chanceOfRain" } }
        }
    ])
    @idempotent
    operation PutForecast {
        input: PutForecastInput
        output: PutForecastOutput
    }

    @input
    structure PutForecastInput {
        @required
        forecastId: String

        chanceOfRain: Float
    }

By default, a put is assumed to both create and replace an existing resource.
Set ``noReplace`` to ``true`` when the operation can only create the resource,
such as an API that takes a caller-provided identifier and fails if the resource
already exists:

.. code-block:: smithy

    @putsResources([
        {
            resource: Table
            identifiers: { tableName: { path: "table.tableName" } }
            noReplace: true
        }
    ])
    @idempotent
    operation CreateTable {
        input: CreateTableInput
        output: CreateTableOutput
    }

    @input
    structure CreateTableInput {
        @required
        table: TableSpec
    }

    structure TableSpec {
        @required
        tableName: String
    }

.. smithy-trait:: smithy.api#readsResources
.. _readsResources-trait:

``readsResources`` trait
------------------------

Summary
    Declares which resources an operation reads. Identifiers are located in the
    input; properties are located in the output.
Trait selector
    ``operation``
Value type
    ``list`` of ``ResourceLifecycleBinding`` structures.

Removing a binding or changing a binding's ``resource`` is flagged as a possible
breaking change.

.. code-block:: smithy

    @readsResources([
        {
            resource: Forecast
            identifiers: { forecastId: { path: "forecastId" } }
            properties: { chanceOfRain: { path: "chanceOfRain" } }
        }
    ])
    @readonly
    operation GetForecast {
        input: GetForecastInput
        output: GetForecastOutput
    }

    @input
    structure GetForecastInput {
        @required
        forecastId: String
    }

    structure GetForecastOutput {
        chanceOfRain: Float
    }

.. smithy-trait:: smithy.api#updatesResources
.. _updatesResources-trait:

``updatesResources`` trait
--------------------------

Summary
    Declares which resources an operation updates. Identifiers and properties
    are both located in the input.
Trait selector
    ``operation``
Value type
    ``list`` of ``ResourceLifecycleBinding`` structures.

Removing a binding or changing a binding's ``resource`` is flagged as a possible
breaking change.

.. code-block:: smithy

    @updatesResources([
        {
            resource: Forecast
            identifiers: { forecastId: { path: "forecastId" } }
            properties: { chanceOfRain: { path: "chanceOfRain" } }
        }
    ])
    operation UpdateForecast {
        input: UpdateForecastInput
        output: UpdateForecastOutput
    }

    @input
    structure UpdateForecastInput {
        @required
        forecastId: String

        chanceOfRain: Float
    }

.. smithy-trait:: smithy.api#deletesResources
.. _deletesResources-trait:

``deletesResources`` trait
--------------------------

Summary
    Declares which resources an operation deletes. Identifiers are located in
    the input. Delete does not locate properties.
Trait selector
    ``operation``
Value type
    ``list`` of ``ResourceDeletionBinding`` structures.

Removing a binding or changing a binding's ``resource`` is a breaking change.

.. code-block:: smithy

    @deletesResources([
        {
            resource: Table
            identifiers: { tableName: { path: "tableNames[*]" } }
        }
    ])
    @idempotent
    operation BatchDeleteTables {
        input: BatchDeleteTablesInput
        output: BatchDeleteTablesOutput
    }


.. _CreateTable: https://docs.aws.amazon.com/amazondynamodb/latest/APIReference/API_CreateTable.html
.. _standard link relation: https://www.iana.org/assignments/link-relations/link-relations.xhtml
