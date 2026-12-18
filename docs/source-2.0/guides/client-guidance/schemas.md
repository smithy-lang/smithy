(client-guidance-schemas)=
# Schemas

This specification defines how clients serialize shapes generically by
decoupling the runtime descriptors of a service model's shapes, the "schema",
from the serialization code. This allows runtime selection of protocol and
therefore serialization format.

The [document types and type registries specification](project:type-registries.md)
builds on this specification.

## Terms and concepts

- _Smithy data model_ - the essential set of types that can be modeled and
  serialized with Smithy's
  [simple](https://smithy.io/2.0/spec/simple-types.html) and
  [aggregate](https://smithy.io/2.0/spec/aggregate-types.html) types.
- _Schema_ - a lightweight version of a Smithy model shape declaration used at
  runtime to define the format and serialization traits of a shape.
- _Codec_ - a specific serialization format and configuration used to create
  shape serializers and deserializers (e.g., a customizable JSON codec).
- _Client protocol_ - implements protocol specific request serialization and
  response deserialization using one or more codecs (e.g.,
  ⁣aws.protocols#awsJson1_0 uses a JSON codec).
- _Client transport_ - sends and receives protocol specific messages to a
  service using a client protocol (e.g., an HTTP or MQTT client).
- _SRA_ - Smithy Reference Architecture.

Additionally, parts of this specification reference "Document" types. This
refers to the extended Document type of the
[document types and type registries specification](project:type-registries.md),
which adds support for timestamp and blob document types. Implementation of this
specification does not require Document types or Type Registries.

## Code examples

Code examples in this specification are non-normative and resemble Java unless stated
otherwise. Examples SHOULD be interpreted to a language-idiomatic equivalent for
implementation. For readers already familiar with the smithy-java
implementation, some of the implementation details are omitted for brevity, and
method names may differ ("get"-prefixed method names are used in this document).

`<Class>.builder().build()` method calls may be shown without elaboration of
that method. This is the common
"[builder pattern](https://en.wikipedia.org/wiki/Builder_pattern)".
Implementations that do not already use the builder pattern are not required to
introduce it to implement this specification. Implementations that do not use builders MAY
choose to directly mutate an object (potentially leaving the object in an
inconsistent state as changes are applied) or use another kind of factory
method.

Getter methods corresponding to private class properties may be used without
explicitly defining the method.

| Code example pattern                      | General concept and alternatives                                                              |
| ----------------------------------------- | --------------------------------------------------------------------------------------------- |
| Builder pattern                           | data object creation: structural initializer, class constructor, factory, object literal etc. |
| interface getter method                   | any public property access                                                                    |
| use of `Class<T>` as a runtime identifier | unique type identifier: class object reference, shape id, custom string enum                  |
| Use of `ShapeId` objects                  | can be replaced with the string form: `org.namespace#ShapeName`                               |

For brevity the following annotations appear in the code examples. These are
generic concepts defined here and not to be interpreted as defining precise
behavior matching the Lombok or JSR annotations that they may resemble.

| Annotation             | Meaning                                                                                                                                                                  | Notes                                                                                                                                                     |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| @PubliclyDocumentedApi | You should publicly document how to create custom 3rd-party implementations of the annotated interface.                                                                  |                                                                                                                                                           |
| @NonNull               | the output or parameter may not be null. When annotated on a class or interface, all i/o signatures are non-null unless a more specific @Nullable annotation is present. |                                                                                                                                                           |
| @Nullable              | the output or parameter may be null                                                                                                                                      | This is implied unless @NonNull is present. This is used in lieu of the `Optional<T>` construct, the use of which is left as a choice to the implementer. |
| @OptionalApi           | the method is present for explanatory purposes and its implementation may be done in another equivalent way.                                                             |                                                                                                                                                           |

## The Smithy data model

Current model-ignorant codegen generates code that serializes shapes directly to
a data format (e.g. "serialize this list of structures to a JSON array of
objects"). This means you need different code to be generated for different data
formats (XML, JSON, CBOR, Query, HTTP headers, etc.). The Smithy data model - a
description of the data types representable by Smithy shapes - provides a
single, universal, target data model for serialization code. Format-specific
serializers can then map the Smithy data model into their serial format, without
having to know about the specific shapes, and vice versa.

The smithy data model is made up of multiple components:

1. `ShapeSerializer` is the interface used to serialize the Smithy data model.
   It contains methods to serialize each data type (e.g. `writeBoolean`,
   `writeStruct`). Implementations serialize each data type to the corresponding
   encoding in their serial format, like Smithy integers and floats to JSON
   numbers).
2. Schemas are runtime data objects that describe shapes in terms of the smithy
   data model, including any traits relevant to serialization, providing
   additional information to `ShapeSerializer`s about how to serialize a
   specific shape.

`ShapeSerializer` provides a format-agnostic API for shape-specific
serialization code, and Schemas provide all the modeled information about how a
shape should be serialized. Together, generated serialization code for a shape
only needs to include a Schema, and code that serializes that shape to a
`ShapeSerializer` (in dynamically typed languages, the Schema may be all you
need), and the shape can be serialized to any format with a `ShapeSerializer`
implementation, without regenerating code.

## Schemas

A schema is a runtime data object that is a subset of a Smithy modeled shape and
its traits. Mirroring shape members, schema members point to other schemas in a
graph like the shape graph of a Smithy model. Its traits are a subset of the
same traits on the model, but pared down to ones relevant to (de)serialization
to save on code size and memory usage.

Example:
[the Schema class in smithy-java](https://github.com/smithy-lang/smithy-java/blob/ce216dcc6e2261a95fc22ed263c926883c2e96b1/core/src/main/java/software/amazon/smithy/java/core/schema/Schema.java#L25).

1. Schemas MUST store and provide their associated Shape's full `ShapeId`.
2. Schemas MUST identify their shape's `ShapeType`. Minimally, this is the
   enumeration of the Smithy simple and aggregate types. Service types are an
   OPTIONAL part of this enumeration, which MAY be used to support dynamic
   clients (not a requirement of the specification).
3. Schemas MUST have a method to return the traits and trait data it possesses.
4. Schemas SHOULD only contain traits related to (de)serialization. See
   [trait inclusion](#schema-trait-inclusion) guidance.
5. If an implementation's existing data object types for modeled shapes is code
   generated, the accompanying `Schema`s MUST be code generated as well. Every
   generated data object type from the model MUST have an accompanying schema.
   This means the number of generated schemas will be at least the number of
   public data object types.
6. Code generation implementations MUST generate schema declarations from
   [Smithy model shapes](https://smithy.io/2.0/spec/model.html#shape-types).
   - Nesting: as with shapes, schemas contain members that point to other
     schemas, and implementations MUST allow for this, including cases of
     recursion or cyclic pointers.
   - Schemas MUST account for both root-level and member traits.
7. Schemas MUST only contain information about shapes, and MUST NOT have any
   knowledge or reference to the code-generated types or data object classes
   associated with the shape. That responsibility lies with the
   `ShapeDeserializer` interface, which uses the schemas' data.
   - that is, implementations MUST NOT be `Schema<T>`.

### The Schema interface

```java
@PubliclyDocumentedApi
public interface Schema {
    @NonNull
    ShapeId getShapeId();

    /**
     * ShapeType is an enum of the Smithy shape types,
     * e.g. BOOL, LIST, OPERATION, or SERVICE.
     *
     * It will be convenient for Shape serde to implement
     * additional methods targeting specific shape types:
     * isMemberSchema -> boolean, isStructureSchema -> boolean, isBlobSchema etc.
     */
    @NonNull
    ShapeType getType();

    /**
     * What you can't do with only ShapeType is combine representations of
     * member and target schemas into one object. If you do this, then `getType` should return
     * only the schema type of the target if it is a member. #isMember() will then be required
     * as a separate method.
     */
    @OptionalApi
    boolean isMember();

    /**
     * OPTIONAL supplements to this method are
     * hasTrait(ShapeId), hasTrait(Class),
     * getTrait(ShapeId), getTrait(Class) etc.
     * The only requirement is that the traits are readable.
     *
     * @return set of traits on the schema.
     * The return type MAY be a Map<ShapeId, Trait> instead of a Collection.
     */
    Collection<Trait> getTraits();

    /**
     * If you combine member and target into a single schema, also implement
     * methods to retrieve member and combined traits.
     */
    @OptionalApi
    Collection<Trait> getMemberTraits();

    /**
     * @return null if not applicable.
     */
    @Nullable
    String getMemberName();

    /**
     * @return the schema of a member of a union/structure schema.
     * Null if not applicable or not found.
     */
    @Nullable
    Schema getMemberSchema(@NonNull String memberName);

    /**
     * This alternate signature optimizes for switch-based control flow
     * by avoiding string operations.
     *
     * Member schemas can be a private array.
     *
     * This signature SHOULD be inaccessible to consumer code
     * to the extent possible.
     *
     * @return null if not found or not applicable.
     */
    @OptionalApi
    @Nullable
    Schema getMemberSchema(int memberPosition);

    /**
     * This SHOULD be inaccessible to consumer code
     * to the extent possible.
     *
     * @return -1 to indicate not found or not applicable.
     */
    @OptionalApi
    int getMemberIndex();

    /**
     * Get the member schema of a collection. Null if not applicable.
     */
    @Nullable
    Schema getMemberSchema();

    /**
     * In practice, you will need a way for Shape serde implementations
     * to navigate a root structure schema's tree structure.
     * An example of this is providing an iterator or collection returning the members
     * of a structure.
     * Since iterator conventions vary, the name and signature of the iterator provider is variable.
     */
    Iterator<Schema> members();

    @OptionalApi
    List<Schema> getMemberSchemas();
}
```

An instance of a shape MAY have information available at runtime as to what its
schema is. This is language dependent, because not all objects are represented
by distinct classes across language implementations.

A `Schema` object MAY be attached to its corresponding data carrier object
class. This SHOULD be preferred in languages with distinct classes representing
shapes.

```java
// Java
public class MyShape {
    public static final Schema SCHEMA;
}
```

### What shapes should have schemas?

For both service client packages and types-only packages, any exported type MUST
also have a corresponding exported schema. If a type is not exported, its schema
MUST NOT be exported.

```
// This structure generates an exported type and will have an exported schema.
struct MyContainer {
    myList: MyList
}

// This list does not generate into a distinct class, and thus does
// not have a distinct schema. However, it still has a schema representation
// since it is a member schema of the MyContainer type's schema.
list MyList {
    member: String
}
```

That is, if you generate `MyList` as simply a `List<String>` property of the
`MyContainer` class, you wouldn't export the schema because it would not
correspond to an exported class.

For implementations with class-based data object types, having the schema object
as a static property of the data object class ensures the exported schemas match
exported data object classes.

```java
public final class MyContainer {
    public static final ShapeId ID;
    public static final Schema SCHEMA = Schema.structureBuilder(ID)
        .putMember(
            "myList",
            Schema.listBuilder(ShapeId.from("..."))
                .putMember("member", PreludeSchemas.STRING)
                .build()
        )
        .build();

    List<String> myList;
}
```

#### Operation, service, and other types' schemas

Operation shapes MAY have schemas generated, either for convenience or for
compatibility towards
dynamic clients, but
are not REQUIRED by this specification. Generating operation schemas could work towards
moving even more abstractions and customizations for clients out of codegen and
into normal library code, making plugins and extensions accessible to more
developers.

### Member Schemas

A member schema is a schema for a
[member shape](https://smithy.io/2.0/spec/model.html#member-shapes).

1. A schema object MUST implement a method determining whether it is a member
   schema. For example, using `Schema::getType() == MEMBER` or implementing a
   helper in the form of `boolean isMember()`.
2. A schema object MUST provide a reference to the member's target shape's
   schema, similar to how member shapes behave.
   - This helps establish the schema graph as a mirror of the shape graph.
3. For member schemas, such as those returned from aggregate schemas,
   implementations MAY combine the Smithy concepts of member shape and target
   shape. Example below:

```java
Schema struct;
Schema stringMember = struct.getMemberSchema(0);

// by combining the member and target schema, the member schema
// both identifies as a member and as whatever the target shape is.

bool isMember = stringMember.isMemberSchema();
bool isString = stringMember.isStringSchema();
```

### Collection Schemas

Collection schemas refer to schemas for collection shapes (list, map, and the
deprecated set shape). For what to do about set shapes, follow the behavior for
lists.

1. List and map schema MUST implement a method to return their member/value
   shape's schema, corresponding to the list member type and the map value type.
2. For maps, a schema MUST be definable for the map key, because it may have
   traits such as
   [xmlName](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-xmlname-trait).

### Structure and Union Schemas

A structure or union schema refers to schemas for the corresponding Smithy
aggregate shape types
[structure](https://smithy.io/2.0/spec/aggregate-types.html#structure) or union.

1. Structure and union schemas MUST implement a method to iterate or list
   members where each member has a member name (string) and member schema.

2. Schemas MUST provide member string name. The member position (integer index
   position) lookup of member schemas is an OPTIONAL addition. The reason for
   indexing is expanded [below](#schema-member-position-indexing).

### Schema member position indexing

Structure and union shapes have members that are naturally identified by their
string member name.

As a second option, schemas SHOULD provide member numeric position index lookup
of sub-schemas if there is a performance benefit. If so, downstream callers MUST
be prevented from using the member positional numeric value or discouraged as
much as possible in the implementation if prevention is not possible. Position
orders will change, making it an unstable access method that should be limited
to code-generated usage for performance.

For an example, see
[Note for compiled typed languages](#note-for-compiled-typed-languages) below,
or the
[`Person.Builder.deserialize`](https://github.com/smithy-lang/smithy-java/blob/0fe8cd1798b4bae137f96439d14d44889bebc167/core/src/test/java/software/amazon/smithy/java/core/testmodels/Person.java)
method in smithy-java.

### Schema trait inclusion

Schemas contain a subset of the corresponding shape's traits for performance
reasons related to code size and memory usage. Any trait in the model that
influences behavior at runtime MUST be present on the schema of the shape it
is applied to. Only traits with no runtime effect may be omitted. Service and
operation shape schemas are OPTIONAL, so traits that apply only to those shapes
are required only where those schemas are generated. Whether a trait has a
runtime effect is not always universal, but rather client-dependent.

The selection of traits to include is based on two groups:

1. initial & meta-traits - the initial list of traits to include for all schemas
   MUST be created from the following criteria:

   - Traits in the model that are included in the `traits` property of any
     [authDefinition](https://smithy.io/2.0/spec/authentication-traits.html#authdefinition-trait)
     or
     [protocolDefinition](https://smithy.io/2.0/spec/protocol-traits.html#protocoldefinition-trait)
     meta-trait.
   - Smithy
     [constraint traits](https://smithy.io/2.0/spec/constraint-traits.html) only
     if your existing implementation includes validation of these constraints.
   - Smithy prelude traits that influence runtime behavior: `error`,
     `retryable`, `streaming`, `sensitive`, `discriminated`, `jsonName`,
     `timestampFormat`, `mediaType`, `xmlName`, `xmlFlattened`, `xmlAttribute`,
     `xmlNamespace`, `eventHeader`, `eventPayload` and `hostLabel`. Traits marked
     conditional or specific to service or operation shapes in the
     Schema Trait Inclusion Table are included as described there.

2. inclusion list - a customizable inclusion list is needed to augment the
   initial set of traits described above, because of implementation-specific
   functionality. For example, the `#sensitive` data trait is not covered in the
   initial criteria, but is likely needed to implement a schema-based default
   logging filter.
   - Implementations MUST support extending the inclusion list via code
     generator API. This functionality SHOULD also be provided as code generator
     CLI configuration.
   - Implementations MUST NOT allow removal of any traits from this list that
     were added by the 1st party (AWS SDK or Smithy) code generator. 3rd-party
     users MUST be allowed to remove traits they added themselves.

For a list of recommendations for specific known traits, refer to the
[recommended trait schema inclusion table](#schema-trait-inclusion-table).
Implementations MUST prioritize backwards compatibility over the trait table's
guidance.

### Traits as runtime objects

For model-ignorant code generation, trait objects are only a consideration at
code generation time. Now that implementations are inspecting schemas and traits
at runtime, they need runtime representation of traits.

For example, during the serialization of an AWS REST XML request body, the
serializer will be reading the request data carrier object and its schema. The
`xmlName` trait is necessary for writing the correct serialization. The data
carrier object does not know what the trait value is, since it uses only the
structure's member names, but the schema shared by the data objects will.

For compiled and typed languages that model data as classes or typed structs,
you MAY import (JVM) or recreate (non-JVM) the Smithy `Trait` class tree for
runtime use. By default, if you recreate entire Smithy Java `Trait` class tree,
that will cover all use-cases. You MAY use an alternate runtime representation
as long as the trait information is equivalent.

See also

- [Smithy trait index](https://smithy.io/2.0/trait-index.html).
- [Schema implementation in smithy-java](https://github.com/smithy-lang/smithy-java/blob/main/core/src/main/java/software/amazon/smithy/java/core/schema/Schema.java).

### Handling unknown traits in code generation

Because custom traits can be defined by customers, handling of these traits must
be configurable in a code generator implementation.

- By default, an unrecognized trait SHOULD be code generated into the schema
  object as-is: the traits store of the schema object SHOULD contain the
  unrecognized trait, keyed by trait name or ShapeId, and its value represented
  with a document data type.
- In addition to the REQUIRED public API mentioned in the previous section for
  overriding trait inclusion/exclusion from schema generation, if a code
  generator generates trait values as anything other than a 1-to-1 match of the
  trait model value, the API MUST also allow a user to provide a function to
  control how a trait value is generated. Example follows:

```java
/**
 * A way to transform a trait value into the output of the code generator.
 */
@PubliclyDocumentedApi
public interface TraitRenderer {
    String render(Trait trait);
}

/**
 * Example of API callable by code generator add-ons authored by customers.
 */
@PubliclyDocumentedApi
public final class SchemaTraitExtension {
    private final Map<ShapeId, TraitRenderer> customization = new HashMap<>();

    public void add(ShapeId traitShapeId, TraitRenderer traitRenderer) {
        customization.put(traitShapeId, traitRenderer);
    }
}
```

Usage:

```java
/**
 * In this code generator example, the AwsQueryError trait is generated as a tuple instead of
 * a dictionary or document type (default).
 * Having this extension point also allows for separation of Smithy and AWS concepts.
 *
 * Treating AWS as a consumer and extension author to a Smithy code generator:
 * Because AWS introduces the AwsQueryError trait, it also both controls how it is code-generated and
 * how AWS protocols handle the trait value at runtime.
 *
 * Even if you don't currently separate your language codegen and AWS codegen, this applies in general
 * to your downstream consumer customizations.
 */
void main() {
    schemaTraitExtension.add(
        AwsQueryErrorTrait.ID,
        (Trait trait) -> {
            if (trait instanceof AwsQueryErrorTrait awsQueryError) {
                return """
                    [`%s`, %s]""".formatted(
                    awsQueryError.getCode(),
                    awsQueryError.getHttpResponseCode()
                );
            }
            return "";
        }
    );
}
```

## Shape Serialization

A `ShapeSerializer` serializes data objects of the Smithy data model into a
serial format, or serialization target type. The serialization target type is
specific to individual implementations. In practice the serialization target
type could be `String` when serializing to an HTTP header, or
`byte[] / ByteStream` when serializing to an HTTP request body.

It does so by accepting a data object and a schema. Some languages have types,
such as Java's `SerializableStruct`, which define the baseline requirements for
data going into the serializer. If you do not have such a type, your
implementation SHOULD be able to handle arbitrary objects as long as they
conform to the paired schema.

1. `ShapeSerializer`s MUST support writing of the following set of types
   corresponding to any [simple](https://smithy.io/2.0/spec/simple-types.html)
   or [aggregate](https://smithy.io/2.0/spec/aggregate-types.html) Smithy type:
   - [boolean](https://smithy.io/2.0/spec/simple-types.html#boolean),
     [byte](https://smithy.io/2.0/spec/simple-types.html#byte),
     [blob](https://smithy.io/2.0/spec/simple-types.html#blob)
   - [string](https://smithy.io/2.0/spec/simple-types.html#string),
     [enum](https://smithy.io/2.0/spec/simple-types.html#enum)
   - [short](https://smithy.io/2.0/spec/simple-types.html#short),
     [integer](https://smithy.io/2.0/spec/simple-types.html#integer),
     [intEnum](https://smithy.io/2.0/spec/simple-types.html#intenum),
     [long](https://smithy.io/2.0/spec/simple-types.html#long),
     [float](https://smithy.io/2.0/spec/simple-types.html#float),
     [double](https://smithy.io/2.0/spec/simple-types.html#double),
     [bigInteger](https://smithy.io/2.0/spec/simple-types.html#biginteger),
     [bigDecimal](https://smithy.io/2.0/spec/simple-types.html#bigdecimal)
   - [timestamp](https://smithy.io/2.0/spec/simple-types.html#timestamp)
   - [document](https://smithy.io/2.0/spec/simple-types.html#document), null
     (for sparse collections)
   - [list](https://smithy.io/2.0/spec/aggregate-types.html#list),
     [map](https://smithy.io/2.0/spec/aggregate-types.html#map),
     [structure](https://smithy.io/2.0/spec/aggregate-types.html#structure),
     [union](https://smithy.io/2.0/spec/aggregate-types.html#union)
2. `ShapeSerializers` SHOULD implement a
   [flushable](https://docs.oracle.com/javase/8/docs/api/java/io/Flushable.html)-like
   finalization method to allow for incrementally building the serialization. To
   free allocated resources or return resources to object pools when the
   serializer is deallocated, implementations MAY choose to use something like
   RAII, AutoCloseable in Java, or context manager in Python.

```java
/**
 * @param <F> the serialization target type, or format.
 * Implementations MAY omit the type parameter.
 * It is included here, along with the flush() method,
 * to illustrate the intended destination of the values being written.
 */
@PubliclyDocumentedApi
@NonNull
public interface ShapeSerializer<F> {
    /**
     * This method finalizes the data buffered by the other methods.
     * @return serial representation of the written data.
     */
    @OptionalApi
    F flush();

    /**
     * For dynamically typed languages, SDKs MAY implement
     * instead a subset of the writeX() methods below as long as all possible
     * input types are writable.
     */
    @OptionalApi
    void write(Schema schema, Object value);

    // -- recommended methods for statically typed languages --

    void writeStruct(Schema schema, SerializableStruct struct);
    <K, V> void writeMap(Schema schema, Map<K, V> map);
    <V> void writeList(Schema schema, List<V> list);
    void writeBoolean(Schema schema, boolean value);
    void writeByte(Schema schema, byte value);
    void writeShort(Schema schema, short value);
    void writeInt(Schema schema, int value);
    void writeLong(Schema schema, long value);
    void writeFloat(Schema schema, float value);
    void writeDouble(Schema schema, double value);
    void writeBigInteger(Schema schema, BigInteger value);
    void writeBigDecimal(Schema schema, BigDecimal value);
    void writeString(Schema schema, String value);
    void writeBlob(Schema schema, byte[] value);
    void writeTimestamp(Schema schema, Instant value);
    void writeDocument(Schema schema, Document value);
    /**
     * Null is not a Smithy type, but is needed for sparse lists and maps.
     */
    void writeNull(Schema schema);

    /**
     * Implementations MAY add these two stream-related methods to simplify handling of
     * streaming blobs and streaming unions.
     */
    @OptionalApi
    void writeDataStream(Schema schema, DataStream value);
    @OptionalApi
    void writeEventStream(Schema schema, Flow.Publisher<? extends SerializableStruct> value);
}
```

## Shape Deserialization

A `ShapeDeserializer` reads from a serial format, or "serialization source
type", to create data carrier objects in a programming language. The
serialization source type also varies as the serialization target type. In
practice the serialization source type could be `String / StringStream` when
deserializing from an HTTP header, JSON, or XML, or `byte[] / ByteStream` for
CBOR.

It does so by accepting a schema and a serialization source (given in an implied
constructor or optional methods below). The schema instructs the deserializer on
how to read from the serialization source.

1. `ShapeDeserializer`s MUST read data from a serial format and create a data
   object from the serialization.
   - If you are using an existing external library for deserialization, the
     `ShapeDeserializer` interface MAY serve as an adaptor to the library. That
     is, you do not need to implement deserialization from scratch.
2. `ShapeDeserializer`s, like their serializer counterparts, SHOULD implement
   the AutoCloseable (Java) interface or equivalent destructor to free resources
   or release resources back into object pools.

```java
/**
 * @param <F> the serialization's source format being read by the deserializer.
 * Implementations MAY omit the type parameter. It is included here, along
 * with the deserialize() method, to illustrate the final result of the
 * source being read.
 */
@PubliclyDocumentedApi
public interface ShapeDeserializer<F> {
    /**
     * For compiled languages with classes representing data objects,
     * a default implementation can call the schema's data object class'
     * builder's deserialize() method, passing this deserializer.
     *
     * For untyped data objects, this deserializer does the work with only
     * the schema as reference.
     *
     * @param source - data source.
     * @param schema - schema for the desired output shape.
     * @param <T> the type of the data object produced by deserialization.
     */
    @OptionalApi
    <T> T deserialize(F source, Schema schema);

    /**
     * For dynamically typed languages, SDKs MAY implement
     * instead a subset of the readX() methods below as long as all possible
     * input types are readable.
     */
    @OptionalApi
    Object read(Schema schema, Object value);

    // -- recommended methods for statically typed languages --
    boolean readBoolean(Schema schema);
    byte[] readBlob(Schema schema);
    byte readByte(Schema schema);
    short readShort(Schema schema);
    int readInteger(Schema schema);
    long readLong(Schema schema);
    float readFloat(Schema schema);
    double readDouble(Schema schema);
    BigInteger readBigInteger(Schema schema);
    BigDecimal readBigDecimal(Schema schema);
    String readString(Schema schema);
    Document readDocument();
    Instant readTimestamp(Schema schema);

    // Used to implement parsing sparse lists and maps.
    boolean isNull();
    default <T> T readNull() {
        return null;
    }

    /**
     * An OPTIONAL method that is useful during deserialization.
     * @return size if is container and known, otherwise -1.
     */
    int getContainerSize();

    /**
     * Q: Why are read-X methods for aggregate types not returning
     * the created container?
     *
     * A: See applicable notes below about compiled typed languages.
     * An example struct `consumer` is Bird.Builder::deserialize in the example below.
     * Returning the aggregate types directly is possible in dynamically
     * typed languages.
     */
    <T> void readStruct(Schema schema, T state, StructMemberConsumer<T> consumer);
    <T> void readList(Schema schema, T state, ListMemberConsumer<T> consumer);
    <V> void readMap(Schema schema, V state, MapMemberConsumer<String, V> consumer);
}
```

- In programming languages where builder-pattern is idiomatic, the creation of a
  shape from a `ShapeDeserializer` SHOULD be placed on the builder. This
  approach allows a shape to be built up by multiple sources (e.g., HTTP
  bindings and payload bindings).

```java
public interface ShapeBuilder<Shape> {
    Shape build();
    ShapeBuilder<Shape> deserialize(ShapeDeserializer decoder);
}
```

### Note for compiled typed languages

With aggregate types, deserialization to a typed data object at runtime with
only a `Schema` as reference would involve slow member-name string lookups,
assuming the type's builder even allowed for that.

- Implementation languages with compiled typed data objects SHOULD use a
  _consumer_ pattern to decouple the `ShapeDeserializer` from specific shapes.
- A shape's deserialization consumer SHOULD be associated statically with the
  shape itself, such as being a method of the shape's builder.

```java
public final class Bird {
  public static final Schema SCHEMA;

  // data members
  private String name;
  private List<String> colors;

  public static class Builder {
    // other standard builder methods omitted for brevity.

    @NonNull
    public Builder deserialize(@NonNull ShapeDeserializer deser) {
        deser.readStruct(
        SCHEMA,
        this,
        (Builder builder, Schema member, ShapeDeserializer de) -> {
          switch (member.memberIndex()) {
            case 0 -> builder.name(de.readString(SCHEMA.member(0)));
            case 1 -> {
              // Instead of an empty ArrayList, query the deserializer for container size if available,
              // and pre-allocate as an optimization.
              List<String> colors = new ArrayList<>();
              de.readList(
                SCHEMA.member(1),
                // pass in `colors` to avoid lambda capture creating multiple
                // lambda function objects.
                colors,
                (List<String> state, ShapeDeserializer d) ->
                  state.add(d.readString(PreludeSchemas.STRING))
              );
              builder.colors(colors);
            }
            default -> throw new UnsupportedOperationException(member.toString());
          }
        }
      );
      return this;
    }
  }
}
```

When implementing consumer-based APIs, avoid state-capturing lambdas that
reference outer scope variables. They often incur heap allocations and inhibit
compiler or JIT optimizations like inlining and escape analysis.

## Codecs

An en**cod**er/**dec**oder, or codec, in the context of this specification is a pairing of
a `ShapeSerializer` and `ShapeDeserializer` that are compatible with a
byte-stream or byte-array serialization. This includes formats like JSON which
are specified as strings, because the strings are ultimately transferred as
bytes. In the case of HTTP requests and responses, the codec is meant to supply
the request body serializer and response body deserializer.

A codec is _not_ a replacement term for protocol (the next section) or format.
Protocols using the same codec vary in behavior, which will be controlled by a
concept called [Codec settings](#codec-settings-by-protocol) not included in the
interface.

A heuristic for what should be represented with a `Codec` is: if a format can be
used to save a data object to disk, it could be a `Codec`.

- Implementations MUST create codecs for all existing supported symmetric
  formats, including JSON, XML, and CBOR. The AWS Query codec MAY be created,
  but the `createDeserializer` method of that codec MUST return `null` if the
  implementation's library does not support Query format deserialization.
- The `Codec` interface MUST be publicly documented for 3rd-party addition of
  custom codecs.
- A codec MUST NOT create HTTP messages or similar protocol framing. Codecs work
  with bytes of data. They're responsible for creating things like the payload
  of an HTTP message and query strings for AWS Query requests. Codecs are not
  meant to create the entire HTTP message, MQTT message, etc. That is a
  responsibility of a protocol.
- A codec MUST support creating a ShapeSerializer and ShapeDeserializer.
- Codecs MAY define additional convenience methods for things like serializing a
  data object to bytes, or deserializing a data object from bytes.

```java
/**
 * @param <F> the serialization target type, or format.
 * As with serializers and deserializers, implementations MAY omit the type parameter.
 * See ShapeSerializer or ShapeDeserializer for explanation.
 *
 * There is only one type parameter, since it wouldn't make sense for the codec to have separate
 * type parameters for the serializer and deserializer.
 */
@PubliclyDocumentedApi
@NonNull
public interface Codec<F> {
    ShapeSerializer<F> createSerializer();

    ShapeDeserializer<F> createDeserializer();
}
```

### Codec settings by protocol

| Protocol           | Characteristics  | Codec / Serde | usage                | Codec Settings                                                                                         |
| ------------------ | ---------------- | ------------- | -------------------- | ------------------------------------------------------------------------------------------------------ |
| AWS restJson1      | REST             | JSON          | payload              | use `jsonName`, <br/>use `timestampFormat` with default of `epoch-seconds`                             |
|                    |                  | String        | header, label, query | use `timestampFormat` with default of `http-date` in headers and `date-time` in query & label          |
| AWS JSON 1.0       | RPC              | JSON          | payload              | use `timestampFormat` with default of `epoch-seconds`, <br/>ignore HTTP bindings<br/>ignore `jsonName` |
| AWS JSON 1.1       | RPC              | JSON          | payload              | use `timestampFormat` with default of `epoch-seconds`, <br/>ignore HTTP bindings<br/>ignore `jsonName` |
| AWS restXml        | REST             | XML           | payload              | use `timestampFormat` with default of `date-time`,                                                     |
|                    |                  | String        | header, label, query | use `timestampFormat` with default of `http-date` in headers and `date-time` in query & label          |
| AWS query          | Asymmetric Serde | Query         | serialization        | use `timestampFormat` with default of `date-time`, <br/>ignore HTTP bindings                           |
|                    |                  | XML           | deserialization      | use `timestampFormat` with default of `date-time`, <br/>ignore HTTP bindings                           |
| AWS EC2 query      | Asymmetric Serde | Query         | serialization        | use `timestampFormat` with default of `date-time`, <br/>ignore HTTP bindings                           |
|                    |                  | XML           | deserialization      | use `timestampFormat` with default of `date-time`, <br/>ignore HTTP bindings                           |
| Smithy RPC v2 CBOR | RPC              | CBOR          | payload              | ignore `timestampFormat`, use `epoch-seconds` only,<br/>ignore HTTP bindings                           |

## Client Protocols

A `ClientProtocol` uses a combination of `Codec`s, `ShapeSerializer`s, and
`ShapeDeserializer`s to serialize requests and deserialize responses. Given that this specification defines a generic approach to
serializing and deserializing shapes, it is also used in protocol
implementations to avoid duplicating serialization code.

The naming of `ClientProtocol` differentiates from an implied `ServerProtocol`
interface that handles deserialization of requests and serialization of
responses. This `ServerProtocol` is not part of the specification.

1. Implementations MUST create `ClientProtocol`s for all existing supported
   protocols in that implementation.
   - As of writing they are
     [AWS JSON 1.0](https://smithy.io/2.0/aws/protocols/aws-json-1_0-protocol.html),
     [AWS JSON 1.1](https://smithy.io/2.0/aws/protocols/aws-json-1_1-protocol.html),
     [AWS restJson1](https://smithy.io/2.0/aws/protocols/aws-restjson1-protocol.html),
     [AWS restXml](https://smithy.io/2.0/aws/protocols/aws-restxml-protocol.html),
     [AWS query](https://smithy.io/2.0/aws/protocols/aws-query-protocol.html),
     [AWS EC2 Query](https://smithy.io/2.0/aws/protocols/aws-ec2-query-protocol.html),
     and
     [Smithy RPCv2 CBOR](https://smithy.io/2.0/additional-specs/protocols/smithy-rpc-v2.html).
2. `ClientProtocol` as an interface MUST NOT be specific to HTTP.
   - Smithy is meant to be protocol-agnostic. Such an implementation, for
     example, could support MQTT, Unix domain sockets, and in-memory libraries.
3. `ClientProtocol` MUST provide the shape ID of the protocol.
   - It might not be used in initial implementation, but this enables dynamic
     selection of protocols. This shape ID can be used to find protocols at
     codegen-time or runtime.
4. `ClientProtocol` MUST provide type information about the request message and
   response message used by the protocol. For example, an HTTP-based protocol
   would use HTTP requests and responses. This information SHOULD be used at
   compile time or runtime to ensure a protocol and transport are compatible.
5. `ClientProtocol` MUST be able to create and **serialize** a request for a
   specific call and endpoint. A call contains all the context needed to make a
   request, including the operation schema, input, context, and client
   configuration overrides.
6. `ClientProtocol` MUST be able to **deserialize** the corresponding response
   of any such requests using the same operation and context.
7. `ClientProtocol` MUST be able to update a previously serialized request with
   a new endpoint. This is a requirement of the SRA based on how interceptors
   currently work.
8. A `ClientProtocol` MUST expose a method to return its payload codec. `null`
   MAY be returned if the protocol has no applicable payload codec or uses
   multiple codecs.
   - The asymmetric AWS Query and AWS EC2 Query protocols MUST return `null` for
     their payload codec method, regardless of whether codecs are used in the
     protocol's internal implementation.
9. The `ClientProtocol` interface MUST be publicly documented to allow custom
   implementations.
   - That is, a third party MUST be able to create a custom protocol and use it
     with any client without needing to modify a code generator.

### The `Operation` interface (OPTIONAL)

In the `ClientProtocol` interface described below, requests and responses make
use of a parameter with the `Operation<I, O>` interface. This interface is
OPTIONAL, and represents any existing interface in an client that is in-use for
making requests. The interface MUST be amended to contain an equivalent set of
information as an operation `Schema` (input and output schema references,
operation-level serde traits). The interface SHOULD be replaced by an operation
`Schema` if backwards compatible.

It is used in smithy-java to hold the input and output `Schema` objects, as well
as provide a `TypeRegistry` for creation of error objects. There is a paired
specification for `TypeRegistry`s
[here](project:type-registries.md) meant to be read after this specification.

As long as the required information is made available to the request and
response interfaces, it does not matter whether they are provided in an
`Operation` construct, part of the `Context` of the request, or in some other
way.

Implementations SHOULD supply the operation shape's schema to the request and
response interfaces as covered in
["what shapes should have schemas?"](#what-shapes-should-have-schemas). This
depends on whether you decide to generate operation schemas, and is not a
requirement of the specification.

```java
/**
 * @param <Input> - the data class of the input shape.
 * @param <Output> - the data class of the output shape.
 */
@OptionalApi
public interface Operation<Input, Output> {
    // Exact properties of the operation object
    // are not requirements of this specification.
    // As an example, this container MAY hold schema information of its input and its output,
    // along with serde traits that the protocol implementations require.
    Schema input;
    Schema output;

    // collection MAY be a map.
    Collection<Trait> getOperationTraits();
}
```

Alternative:

```java
@OptionalApi
public interface OperationSchema extends Schema {
    Schema input;
    Schema output;

    @Override
    Collection<Trait> getTraits();
}
```

### The `ClientProtocol` interface

```java
@PubliclyDocumentedApi
@NonNull
public interface ClientProtocol<RequestT, ResponseT> {
    /**
     * Can be used by extending but non-final classes to differentiate behavior.
     * For example, an abstract AwsJsonRpcProtocol could make slight changes based
     * on the exact shape id of the protocol.
     */
    ShapeId getShapeId();

    /**
     * This allows access to the canonical codec settings of implemented
     * protocols, such as the differently configured JSON codecs of AWS JSON RPC
     * and AWS REST JSON protocols.
     * The codec instance SHOULD be static within the ClientProtocol.
     *
     * @return the codec used to create the (de)serializers for the
     * protocol message's main payload (e.g. HTTP body).
     */
    @Nullable
    Codec getPayloadCodec();

    /**
     * Used to validate the transport is compatible with the protocol,
     * if transports are implemented.
     */
    Class<RequestT> getRequestType();
    Class<ResponseT> getResponseType();

    /**
     * Uses a combination of codec(s) and/or ShapeSerializers
     * to create the outgoing request.
     *
     * @param operation - MAY be replaced by a Schema object.
     * @param input - user/caller input to the operation.
     * @param context - not defined in detail here, represents request-scoped data that varies among SDKs.
     * @param endpoint - request destination.
     */
    <Input, Output> RequestT serializeRequest(
        Operation<Input, Output> operation,
        Input input,
        Context context,
        URI endpoint
    );

    /**
     * This is a requirement of the SRA based on how interceptors
     * currently work.
     */
    RequestT updateServiceEndpoint(RequestT request, Endpoint endpoint);

    /**
     * The corresponding request may be accessed via the context or separately provided as an argument if needed.
     * The deserialization process should have access to the TypeRegistry but how that happens is left up
     * to implementors.
     *
     * @param operation - MAY be replaced by a Schema object.
     * @param context - not defined in detail here, represents request-scoped data that varies among SDKs.
     * @param response - e.g. HTTP response.
     */
    <Input, Output> Output deserializeResponse(
        Operation<Input, Output> operation,
        Context context,
        ResponseT response
    );
}
```

## Client Transports

The `ClientTransport` interface is more of a future-looking or open-ended
feature rather than something strictly required for schema-based serde. Clients MAY
skip implementation of the `ClientTransport` interface if it is not compatible
with the API of the client's major version.

1. The `ClientTransport` interface MUST support sending a request and receiving
   a response.
2. The `ClientTransport` interface MUST hide implementation details of the
   underlying networking layer.

   - e.g., normalizing the errors/exceptions raised by the transport to a
     specific set of documented errors such as:
     - ConnectTimeout: a connection could not be established within the
       configured amount of time
     - ConnectionAcquireTimeout: a connection could not be leased from the
       connection pool after the configured amount of time
     - TlsNegotiationTimeout: TLS negotiation did not complete within the
       configure amount of time
     - TlsNegotiationError: TLS negotiation failed
     - ConnectionClosed: the connection is closed mid-request
     - TimeToFirstByteTimeout: a timeout has occurred on a socket write or read
     - ProtocolNegotiationError: indicates the client failed to negotiate the HTTP
       protocol version with the service

3. The `ClientTransport` interface MUST be able to report at runtime the request
   and response types that it supports. This corresponds to the same ability
   specified in `ClientProtocol`s. These SHOULD be checked against each other
   compile and/or runtime.
4. The `ClientTransport` interface MUST be publicly documented to allow for
   extension.

```java
@PubliclyDocumentedApi
public interface ClientTransport<RequestT, ResponseT> {
    Class<RequestT> getRequestType();
    Class<ResponseT> getResponseType();

    /**
     * This method SHOULD be async if possible, using
     * CompletableFuture any idiomatic async construct such as
     * std::future, Promise, async keyword etc.
     */
    CompletableFuture<ResponseT> send(Context context, RequestT request);
}
```

## Schema Trait Inclusion Table

Recommended actions for specific traits w.r.t. schemas.

This table is provided as a basis for evaluating what traits should be included.
It MUST NOT be used to hard-code what traits to generate for schemas. The
process for determining trait inclusion is described in
[Schema trait inclusion](#schema-trait-inclusion).

This table is for the expected most-common premise where operations are code
generated and the set of operation i/o structure shapes and their closure are
what have schemas. It does not assume that operation shapes have schemas, which
was an OPTIONAL specification. It also largely does not apply to dynamic
clients, which need a larger set of behavioral traits to be visible.

The selection of which traits are generated into schemas is ultimately at the
discretion of the implementer.

**(asterisk \*)** - conditional, check notes

**SERVICE**, **OPERATION** - the trait is placed on service or operation shape
schemas only. It MUST be included if the implementation includes schemas for
those shapes, and is not applicable otherwise.

### Recommended Inclusions

|                                                                                                                                    | Schema Inclusion | Notes                                                                                   |
| ---------------------------------------------------------------------------------------------------------------------------------- | ---------------- | --------------------------------------------------------------------------------------- |
| Constraint traits                                                                                                                  |                  |                                                                                         |
| [_smithy.api#length_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-length-trait)                                   | YES \*           | only if pre-existing enforcement                                                        |
| [_smithy.api#pattern_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-pattern-trait)                                 | YES \*           | only if pre-existing enforcement                                                        |
| [_smithy.api#range_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-range-trait)                                     | YES \*           | only if pre-existing enforcement                                                        |
| [_smithy.api#uniqueItems_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-uniqueitems-trait)                         | YES \*           | only if pre-existing enforcement                                                        |
| [_smithy.api#enum_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-enum-trait)                                       | YES \*           | deprecated, only if pre-existing enforcement                                            |
| Type refinement traits                                                                                                             |                  |                                                                                         |
| [_smithy.api#default_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-default-trait)                            | YES \*           | if your client populates default values                                                    |
| [_smithy.api#required_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-required-trait)                          | YES \*           | only if pre-existing enforcement                                                        |
| [_smithy.api#sparse_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-sparse-trait)                              | YES \*           | only if pre-existing enforcement                                                        |
| [_smithy.api#error_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-error-trait)                                | YES              | fault classification used by error handling and retries                                 |
| Documentation traits                                                                                                               |                  |                                                                                         |
| [_smithy.api#sensitive_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-sensitive-trait)                          | YES              | for default logging redaction and other uses                                            |
| Behavior traits                                                                                                                    |                  |                                                                                         |
| [_smithy.api#idempotencyToken_](https://smithy.io/2.0/spec/behavior-traits.html#smithy-api-idempotencytoken-trait)                 | YES \*           | if your implementation generates tokens automatically                                   |
| [_smithy.api#retryable_](https://smithy.io/2.0/spec/behavior-traits.html#smithy-api-retryable-trait)                               | YES              | retry and throttling classification of error shapes                                     |
| Resource traits                                                                                                                    |                  |                                                                                         |
| (none)                                                                                                                             |                  |                                                                                         |
| Authentication                                                                                                                     |                  |                                                                                         |
| (none)                                                                                                                             |                  |                                                                                         |
| Serialization and Protocol traits                                                                                                  |                  |                                                                                         |
| [_smithy.api#discriminated_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-discriminated-trait)                       | YES              | changes the serialized form of unions                                                   |
| [_smithy.api#jsonName_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-jsonname-trait)                                 | YES              |                                                                                         |
| [_smithy.api#mediaType_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-mediatype-trait)                               | YES              |                                                                                         |
| [_smithy.api#timestampFormat_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-timestampformat-trait)                   | YES              |                                                                                         |
| [_smithy.api#xmlAttribute_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-xmlattribute-trait)                         | YES              |                                                                                         |
| [_smithy.api#xmlFlattened_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-xmlflattened-trait)                         | YES              |                                                                                         |
| [_smithy.api#xmlName_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-xmlname-trait)                                   | YES              |                                                                                         |
| [_smithy.api#xmlNamespace_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-xmlnamespace-trait)                         | YES              |                                                                                         |
| Streaming                                                                                                                          |                  |                                                                                         |
| [_smithy.api#eventHeader_](https://smithy.io/2.0/spec/streaming.html#smithy-api-eventheader-trait)                                 | YES              |                                                                                         |
| [_smithy.api#eventPayload_](https://smithy.io/2.0/spec/streaming.html#smithy-api-eventpayload-trait)                               | YES              |                                                                                         |
| [_smithy.api#streaming_](https://smithy.io/2.0/spec/streaming.html#smithy-api-streaming-trait)                                     | YES              |                                                                                         |
| [_smithy.api#requiresLength_](https://smithy.io/2.0/spec/streaming.html#smithy-api-requireslength-trait)                           | YES \*           | only if pre-existing enforcement                                                        |
| HTTP bindings                                                                                                                      |                  |                                                                                         |
| [_smithy.api#httpError_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httperror-trait)                                 | OPTIONAL         |                                                                                         |
| [_smithy.api#httpHeader_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httpheader-trait)                               | YES              |                                                                                         |
| [_smithy.api#httpLabel_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httplabel-trait)                                 | YES              |                                                                                         |
| [_smithy.api#httpPayload_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httppayload-trait)                             | YES              |                                                                                         |
| [_smithy.api#httpPrefixHeaders_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httpprefixheaders-trait)                 | YES              |                                                                                         |
| [_smithy.api#httpQuery_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httpquery-trait)                                 | YES              |                                                                                         |
| [_smithy.api#httpQueryParams_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httpqueryparams-trait)                     | YES              |                                                                                         |
| [_smithy.api#httpResponseCode_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httpresponsecode-trait)                   | YES              |                                                                                         |
| Endpoint Traits                                                                                                                    |                  |                                                                                         |
| [_smithy.api#hostLabel_](https://smithy.io/2.0/spec/endpoint-traits.html#smithy-api-hostlabel-trait)                               | YES              |                                                                                         |
| Other traits                                                                                                                       |                  |                                                                                         |
| [_aws.api#arn_](https://smithy.io/2.0/aws/aws-core.html#aws-api-arn-trait)                                                         | YES \*           | if your client supports automatic ARN creation                                             |
| [_smithy.mqtt#topicLabel_](https://smithy.io/2.0/additional-specs/mqtt.html#smithy-mqtt-topiclabel-trait)                          | YES \*           | if supported                                                                            |
| [_smithy.rules#contextParam_](https://smithy.io/2.0/additional-specs/rules-engine/parameters.html#smithy-rules-contextparam-trait) | YES              |                                                                                         |
| [_aws.protocols#awsQueryError_](https://smithy.io/2.0/aws/protocols/aws-query-protocol.html#aws-protocols-awsqueryerror-trait)     | YES              | needed if you want to scan for the error shape schema using only the awsQueryError code |
| [_aws.api#clientEndpointDiscoveryId_](https://smithy.io/2.0/aws/aws-core.html#aws-api-clientendpointdiscoveryid-trait)             | YES              | identifies the member used as the endpoint discovery key                                |
| [_aws.protocols#ec2QueryName_](https://smithy.io/2.0/aws/protocols/aws-ec2-query-protocol.html#aws-protocols-ec2queryname-trait)   | YES              | included through the ec2Query protocolDefinition traits; changes the serialized member name |
| Service and operation shape traits                                                                                                 |                  |                                                                                         |
| [_aws.api#service_](https://smithy.io/2.0/aws/aws-core.html#aws-api-service-trait)                                                 | SERVICE          | supplies client ID, endpoint prefix and ARN namespace; only if including service shape schemas |
| [_aws.api#clientEndpointDiscovery_](https://smithy.io/2.0/aws/aws-core.html#aws-api-clientendpointdiscovery-trait)                 | SERVICE          | enables endpoint discovery; only if including service shape schemas                     |
| [_aws.protocols#awsQueryCompatible_](https://smithy.io/2.0/aws/protocols/aws-query-protocol.html#aws-protocols-awsquerycompatible-trait) | SERVICE          | changes error code resolution; only if including service shape schemas                  |
| [_aws.protocols#awsJson1_0_](https://smithy.io/2.0/aws/protocols/aws-json-1_0-protocol.html#aws-protocols-awsjson1_0-trait)        | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_aws.protocols#awsJson1_1_](https://smithy.io/2.0/aws/protocols/aws-json-1_1-protocol.html#aws-protocols-awsjson1_1-trait)        | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_aws.protocols#awsQuery_](https://smithy.io/2.0/aws/protocols/aws-query-protocol.html#aws-protocols-awsquery-trait)               | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_aws.protocols#ec2Query_](https://smithy.io/2.0/aws/protocols/aws-ec2-query-protocol.html#aws-protocols-ec2query-trait)           | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_aws.protocols#restJson1_](https://smithy.io/2.0/aws/protocols/aws-restjson1-protocol.html#aws-protocols-restjson1-trait)         | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_aws.protocols#restXml_](https://smithy.io/2.0/aws/protocols/aws-restxml-protocol.html#aws-protocols-restxml-trait)               | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_smithy.protocols#rpcv2Cbor_](https://smithy.io/2.0/additional-specs/protocols/smithy-rpc-v2-cbor.html#smithy-protocols-rpcv2cbor-trait) | SERVICE          | selects the protocol; only if including service shape schemas                           |
| [_smithy.rules#endpointRuleSet_](https://smithy.io/2.0/additional-specs/rules-engine/specification.html#smithy-rules-endpointruleset-trait) | SERVICE          | endpoint resolution; only if including service shape schemas                            |
| [_smithy.rules#clientContextParams_](https://smithy.io/2.0/additional-specs/rules-engine/parameters.html#smithy-rules-clientcontextparams-trait) | SERVICE          | endpoint resolution inputs; only if including service shape schemas                     |
| [_aws.auth#sigv4_](https://smithy.io/2.0/aws/aws-auth.html#aws-auth-sigv4-trait)                                                   | SERVICE          | signing name and algorithm; only if including service shape schemas                     |
| [_aws.auth#sigv4a_](https://smithy.io/2.0/aws/aws-auth.html#aws-auth-sigv4a-trait)                                                 | SERVICE          | signing name and algorithm; only if including service shape schemas                     |
| [_smithy.api#httpBasicAuth_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-httpbasicauth-trait)                 | SERVICE          | auth scheme selection; only if including service shape schemas                          |
| [_smithy.api#httpDigestAuth_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-httpdigestauth-trait)               | SERVICE          | auth scheme selection; only if including service shape schemas                          |
| [_smithy.api#httpBearerAuth_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-httpbearerauth-trait)               | SERVICE          | auth scheme selection; only if including service shape schemas                          |
| [_smithy.api#httpApiKeyAuth_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-httpapikeyauth-trait)               | SERVICE          | auth scheme selection and API key placement; only if including service shape schemas    |
| [_smithy.api#cors_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-cors-trait)                                           | SERVICE          | included through the protocolDefinition traits; only if including service shape schemas |
| [_smithy.api#auth_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-auth-trait)                                   | SERVICE, OPERATION | auth scheme selection; only if including service or operation shape schemas             |
| [_smithy.api#http_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-http-trait)                                           | OPERATION        | HTTP method, URI and status; only if including operation shape schemas                  |
| [_smithy.api#endpoint_](https://smithy.io/2.0/spec/endpoint-traits.html#smithy-api-endpoint-trait)                                 | OPERATION        | host prefix; only if including operation shape schemas                                  |
| [_smithy.api#paginated_](https://smithy.io/2.0/spec/behavior-traits.html#smithy-api-paginated-trait)                               | OPERATION        | paginators; only if including operation shape schemas                                   |
| [_smithy.api#requestCompression_](https://smithy.io/2.0/spec/behavior-traits.html#smithy-api-requestcompression-trait)             | OPERATION        | request compression; also in the rpcv2 protocolDefinition traits; only if including operation shape schemas |
| [_smithy.api#httpChecksumRequired_](https://smithy.io/2.0/spec/http-bindings.html#smithy-api-httpchecksumrequired-trait)           | OPERATION        | included through the protocolDefinition traits; only if including operation shape schemas |
| [_aws.protocols#httpChecksum_](https://smithy.io/2.0/aws/aws-core.html#aws-protocols-httpchecksum-trait)                           | OPERATION        | included through the protocolDefinition traits; only if including operation shape schemas |
| [_aws.auth#unsignedPayload_](https://smithy.io/2.0/aws/aws-auth.html#aws-auth-unsignedpayload-trait)                               | OPERATION        | included through the authDefinition traits; only if including operation shape schemas   |
| [_smithy.api#optionalAuth_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-optionalauth-trait)                   | OPERATION        | anonymous auth; only if including operation shape schemas                               |
| [_aws.api#clientDiscoveredEndpoint_](https://smithy.io/2.0/aws/aws-core.html#aws-api-clientdiscoveredendpoint-trait)               | OPERATION        | endpoint discovery; only if including operation shape schemas                           |
| [_smithy.rules#staticContextParams_](https://smithy.io/2.0/additional-specs/rules-engine/parameters.html#smithy-rules-staticcontextparams-trait) | OPERATION        | endpoint resolution inputs; only if including operation shape schemas                   |
| [_smithy.rules#operationContextParams_](https://smithy.io/2.0/additional-specs/rules-engine/parameters.html#smithy-rules-operationcontextparams-trait) | OPERATION        | endpoint resolution inputs; only if including operation shape schemas                   |
| [_smithy.waiters#waitable_](https://smithy.io/2.0/additional-specs/waiters.html#smithy-waiters-waitable-trait)                     | OPERATION        | waiters; only if including operation shape schemas                                      |
| [_smithy.mqtt#publish_](https://smithy.io/2.0/additional-specs/mqtt.html#smithy-mqtt-publish-trait)                                | OPERATION        | MQTT binding; only if including operation shape schemas and if supported                |
| [_smithy.mqtt#subscribe_](https://smithy.io/2.0/additional-specs/mqtt.html#smithy-mqtt-subscribe-trait)                            | OPERATION        | MQTT binding; only if including operation shape schemas and if supported                |

### Recommended Exclusions

|                                                                                                                                                                   | Schema Inclusion | Notes                                                                                                                                                                      |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Constraint traits                                                                                                                                                 |                  |                                                                                                                                                                            |
| [_smithy.api#idRef_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-idref-trait)                                                                    | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#private_](https://smithy.io/2.0/spec/constraint-traits.html#smithy-api-private-trait)                                                                | NO               | no effect in client runtime                                                                                                                                                |
| Type refinement traits                                                                                                                                            |                  |                                                                                                                                                                            |
| [_smithy.api#addedDefault_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-addeddefault-trait)                                                 | DISCOURAGED      | include only if pre-existing behavior relies on it                                                                                                                         |
| [_smithy.api#clientOptional_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-clientoptional-trait)                                             | DISCOURAGED      | should be preprocessed                                                                                                                                                     |
| [_smithy.api#enumValue_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-enumvalue-trait)                                                       | NO               | n/a                                                                                                                                                                        |
| [_smithy.api#input_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-input-trait)                                                               | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#output_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-output-trait)                                                             | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#mixin_](https://smithy.io/2.0/spec/type-refinement-traits.html#smithy-api-mixin-trait)                                                               | NO               | should be preprocessed                                                                                                                                                     |
| Documentation traits                                                                                                                                              |                  |                                                                                                                                                                            |
| [_smithy.api#deprecated_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-deprecated-trait)                                                       | NO \*            | doc/docblock only, or if language has in-code annotations                                                                                                                  |
| [_smithy.api#documentation_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-documentation-trait)                                                 | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#examples_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-examples-trait)                                                           | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#externalDocumentation_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-externaldocumentation-trait)                                 | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#internal_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-internal-trait)                                                           | NO               | should be preprocessed                                                                                                                                                     |
| [_smithy.api#recommended_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-recommended-trait)                                                     | NO \*            | doc/docblock only, or if language has in-code annotations                                                                                                                  |
| [_smithy.api#since_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-since-trait)                                                                 | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#tags_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-tags-trait)                                                                   | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#title_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-title-trait)                                                                 | NO               | n/a                                                                                                                                                                        |
| [_smithy.api#unstable_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-unstable-trait)                                                           | NO               | no effect in client runtime                                                                                                                                                |
| Behavior traits                                                                                                                                                   |                  |                                                                                                                                                                            |
| [_smithy.api#idempotent_](https://smithy.io/2.0/spec/behavior-traits.html#smithy-api-idempotent-trait)                                                            | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#readonly_](https://smithy.io/2.0/spec/behavior-traits.html#smithy-api-readonly-trait)                                                                | NO               | no effect in client runtime                                                                                                                                                |
| Resource traits                                                                                                                                                   |                  |                                                                                                                                                                            |
| [_smithy.api#nestedProperties_](https://smithy.io/2.0/spec/resource-traits.html#smithy-api-nestedproperties-trait)                                                | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#notProperty_](https://smithy.io/2.0/spec/resource-traits.html#smithy-api-notproperty-trait)                                                          | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#noReplace_](https://smithy.io/2.0/spec/resource-traits.html#smithy-api-noreplace-trait)                                                              | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#property_](https://smithy.io/2.0/spec/resource-traits.html#smithy-api-property-trait)                                                                | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#references_](https://smithy.io/2.0/spec/resource-traits.html#smithy-api-references-trait)                                                            | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#resourceIdentifier_](https://smithy.io/2.0/spec/resource-traits.html#smithy-api-resourceidentifier-trait)                                            | NO               | no effect in client runtime                                                                                                                                                |
| Authentication                                                                                                                                                    |                  |                                                                                                                                                                            |
| [_smithy.api#authDefinition_](https://smithy.io/2.0/spec/authentication-traits.html#smithy-api-authdefinition-trait)                                              | NO               | n/a                                                                                                                                                                        |
| Serialization and Protocol traits                                                                                                                                 |                  |                                                                                                                                                                            |
| [_smithy.api#protocolDefinition_](https://smithy.io/2.0/spec/protocol-traits.html#smithy-api-protocoldefinition-trait)                                            | NO               | n/a                                                                                                                                                                        |
| Streaming                                                                                                                                                         |                  |                                                                                                                                                                            |
| (none)                                                                                                                                                            |                  |                                                                                                                                                                            |
| HTTP bindings                                                                                                                                                     |                  |                                                                                                                                                                            |
| Endpoint Traits                                                                                                                                                   |                  |                                                                                                                                                                            |
| (none)                                                                                                                                                            |                  |                                                                                                                                                                            |
| Other traits                                                                                                                                                      |                  |                                                                                                                                                                            |
| [_aws.api#arnReference_](https://smithy.io/2.0/aws/aws-core.html#aws-api-arnreference-trait)                                                                      | NO               | no effect in client runtime                                                                                                                                                |
| [_aws.api#controlPlane_](https://smithy.io/2.0/aws/aws-core.html#aws-api-controlplane-trait)                                                                      | NO               | n/a                                                                                                                                                                        |
| [_aws.api#data_](https://smithy.io/2.0/aws/aws-core.html#aws-api-data-trait)                                                                                      | DISCOURAGED      | The [_smithy.api#sensitive_](https://smithy.io/2.0/spec/documentation-traits.html#smithy-api-sensitive-trait) trait should be preferred for controlling logging redaction. |
| [_aws.api#dataPlane_](https://smithy.io/2.0/aws/aws-core.html#aws-api-dataplane-trait)                                                                            | NO               | n/a                                                                                                                                                                        |
| [_aws.api#tagEnabled_](https://smithy.io/2.0/aws/aws-core.html#aws-api-tagenabled-trait)                                                                          | NO               | n/a                                                                                                                                                                        |
| [_aws.api#taggable_](https://smithy.io/2.0/aws/aws-core.html#aws-api-taggable-trait)                                                                              | NO               | n/a                                                                                                                                                                        |
| [_aws.apigateway#apiKeySource_](https://smithy.io/2.0/aws/amazon-apigateway.html#aws-apigateway-apikeysource-trait)                                               | NO               | n/a                                                                                                                                                                        |
| [_aws.apigateway#authorizer_](https://smithy.io/2.0/aws/amazon-apigateway.html#aws-apigateway-authorizer-trait)                                                   | NO               | n/a                                                                                                                                                                        |
| [_aws.apigateway#authorizers_](https://smithy.io/2.0/aws/amazon-apigateway.html#aws-apigateway-authorizers-trait)                                                 | NO               | n/a                                                                                                                                                                        |
| [_aws.apigateway#integration_](https://smithy.io/2.0/aws/amazon-apigateway.html#aws-apigateway-integration-trait)                                                 | NO               | n/a                                                                                                                                                                        |
| [_aws.apigateway#mockIntegration_](https://smithy.io/2.0/aws/amazon-apigateway.html#aws-apigateway-mockintegration-trait)                                         | NO               | n/a                                                                                                                                                                        |
| [_aws.apigateway#requestValidator_](https://smithy.io/2.0/aws/amazon-apigateway.html#aws-apigateway-requestvalidator-trait)                                       | NO               | n/a                                                                                                                                                                        |
| [_aws.auth#cognitoUserPools_](https://smithy.io/2.0/aws/aws-auth.html#aws-auth-cognitouserpools-trait)                                                            | NO               | n/a                                                                                                                                                                        |
| [_aws.cloudformation#cfnAdditionalIdentifier_](https://smithy.io/2.0/aws/aws-cloudformation.html#aws-cloudformation-cfnadditionalidentifier-trait)                | NO               | annotation                                                                                                                                                                 |
| [_aws.cloudformation#cfnDefaultValue_](https://smithy.io/2.0/aws/aws-cloudformation.html#aws-cloudformation-cfndefaultvalue-trait)                                | NO               | annotation                                                                                                                                                                 |
| [_aws.cloudformation#cfnExcludeProperty_](https://smithy.io/2.0/aws/aws-cloudformation.html#aws-cloudformation-cfnexcludeproperty-trait)                          | NO               | annotation                                                                                                                                                                 |
| [_aws.cloudformation#cfnMutability_](https://smithy.io/2.0/aws/aws-cloudformation.html#aws-cloudformation-cfnmutability-trait)                                    | NO               | no effect in client runtime                                                                                                                                                |
| [_aws.cloudformation#cfnName_](https://smithy.io/2.0/aws/aws-cloudformation.html#aws-cloudformation-cfnname-trait)                                                | NO               | no effect in client runtime                                                                                                                                                |
| [_aws.cloudformation#cfnResource_](https://smithy.io/2.0/aws/aws-cloudformation.html#aws-cloudformation-cfnresource-trait)                                        | NO               | no effect in client runtime                                                                                                                                                |
| [_aws.endpoints#dualStackOnlyEndpoints_](https://smithy.io/2.0/aws/aws-endpoints-region.html#aws-endpoints-dualstackonlyendpoints-trait)                          | NO               | n/a                                                                                                                                                                        |
| [_aws.endpoints#endpointsModifier_](https://smithy.io/2.0/aws/aws-endpoints-region.html#aws-endpoints-endpointsmodifier-trait)                                    | NO               | n/a                                                                                                                                                                        |
| [_aws.endpoints#rulesBasedEndpoints_](https://smithy.io/2.0/aws/aws-endpoints-region.html#aws-endpoints-rulesbasedendpoints-trait)                                | NO               | n/a                                                                                                                                                                        |
| [_aws.endpoints#standardPartitionalEndpoints_](https://smithy.io/2.0/aws/aws-endpoints-region.html#aws-endpoints-standardpartitionalendpoints-trait)              | NO               | n/a                                                                                                                                                                        |
| [_aws.endpoints#standardRegionalEndpoints_](https://smithy.io/2.0/aws/aws-endpoints-region.html#aws-endpoints-standardregionalendpoints-trait)                    | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#actionName_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-actionname-trait)                                                                           | NO               | deprecated trait and n/a                                                                                                                                                   |
| [_aws.iam#actionPermissionDescription_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-actionpermissiondescription-trait)                                         | NO               | deprecated trait and n/a                                                                                                                                                   |
| [_aws.iam#conditionKeyValue_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-conditionkeyvalue-trait)                                                             | NO               | no effect in client runtime                                                                                                                                                |
| [_aws.iam#conditionKeys_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-conditionkeys-trait)                                                                     | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#defineConditionKeys_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-defineconditionkeys-trait)                                                         | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#disableConditionKeyInference_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-disableconditionkeyinference-trait)                                       | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#iamAction_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-iamaction-trait)                                                                             | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#iamResource_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-iamresource-trait)                                                                         | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#requiredActions_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-requiredactions-trait)                                                                 | NO               | deprecated trait and n/a                                                                                                                                                   |
| [_aws.iam#serviceResolvedConditionKeys_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-serviceresolvedconditionkeys-trait)                                       | NO               | n/a                                                                                                                                                                        |
| [_aws.iam#supportedPrincipalTypes_](https://smithy.io/2.0/aws/aws-iam.html#aws-iam-supportedprincipaltypes-trait)                                                 | NO               | n/a                                                                                                                                                                        |
| [_smithy.api#suppress_](https://smithy.io/2.0/spec/model-validation.html#smithy-api-suppress-trait)                                                               | NO               | n/a                                                                                                                                                                        |
| [_smithy.api#trait_](https://smithy.io/2.0/spec/model.html#smithy-api-trait-trait)                                                                                | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.api#traitValidators_](https://smithy.io/2.0/spec/model-validation.html#smithy-api-traitvalidators-trait)                                                 | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.openapi#specificationExtension_](https://smithy.io/2.0/guides/model-translations/converting-to-openapi.html#smithy-openapi-specificationextension-trait) | NO               | no effect in client runtime                                                                                                                                                |
| [_smithy.test#httpMalformedRequestTests_](https://smithy.io/2.0/additional-specs/http-protocol-compliance-tests.html#smithy-test-httpmalformedrequesttests-trait) | NO               | n/a                                                                                                                                                                        |
| [_smithy.test#httpRequestTests_](https://smithy.io/2.0/additional-specs/http-protocol-compliance-tests.html#smithy-test-httprequesttests-trait)                   | NO               | n/a                                                                                                                                                                        |
| [_smithy.test#httpResponseTests_](https://smithy.io/2.0/additional-specs/http-protocol-compliance-tests.html#smithy-test-httpresponsetests-trait)                 | NO               | n/a                                                                                                                                                                        |
| [_smithy.test#smokeTests_](https://smithy.io/2.0/additional-specs/smoke-tests.html#smithy-test-smoketests-trait)                                                  | NO               | n/a                                                                                                                                                                        |
