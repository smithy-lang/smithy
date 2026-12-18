(client-guidance-type-registries)=
# Document types and type registries

This specification extends the "Document" type for generic shape
serialization, allows services to publish packages containing only a selection
of shapes, and defines conversion between flexible Document objects and
explicitly modeled shapes.

## Preface and Terms

This specification builds on the
[schemas specification](project:schemas.md), and uses the terms,
code example conventions, and other conventions established there.

- _Document_ - untyped data that can take on any finite value of the Smithy data
  model.
- _Discriminator_ - an indicator on a document of its intended specific
  non-document type. For example, a JSON response's `__type` field holding an
  absolute or relative ShapeId is a discriminator.
- _Type registry_ - an abstraction to look up implementations of a shape by
  shape IDs.
- _Data object_ or _data carrier object_ - refers to the class instances (e.g.
  of POJOs, of Records) or untyped objects (`dict`s, maps, dynamic objects) in
  some languages used as the runtime instances of modeled structure shapes.

In this specification, unless otherwise qualified, the term Document refers to the
type established here that includes blob and timestamp data representation, and
not any pre-existing definition of Document.

For readers already familiar with the smithy-java implementation, some of the
implementation details such as the `SerializableShape` interface are omitted for
brevity, and method names may differ ("get"-prefixed method names are used in
this document).

## Document Types

The `Document` (see
[Smithy spec](https://smithy.io/2.0/spec/simple-types.html#document)) type
representing untyped data MUST be extended to include the timestamp and blob
types.

Any data object with a type and schema MUST be deserializable from a `Document`
object by using information from the type's corresponding schema. The conversion
from document to specific type is included in the `Document::asShape` method.

### Document serialization

Document serialization MUST be implemented in each supported `ClientProtocol`
which currently supports `Document`s.

### `Document` interface and type coercion

1. `Document` MUST be serializable by `ShapeSerializer` implementations. If
   you've implemented the `writeDocument` method of `ShapeSerializer`, that
   SHOULD be preferred.
2. `Document` MUST provide methods to coerce into all data types of the Smithy
   data model.
3. `Document` MUST provide methods to access data in the document by member
   name.
4. `Document` MUST provide a method to access the map of member names to member
   values.
5. `Document` MUST provide a method to convert its data into a specific type's
   data object or data class instance.
6. `Document`s MUST support storing a shape discriminator, ensuring that a
   structure Document can be converted to its specific shape's data object
   counterpart, even in isolation from other contextual information. See the
   [TypeRegistry interface](#type-registries) for an example.
7. `Document` implementations, on the deserialization side, MUST retain
   information about what protocol they were received over. This is required for
   schemas with e.g. `xmlName` or `jsonName` traits to know from which members
   of the document data will be read.
8. For the serialization side, `Document` implementation(s) MUST NOT be protocol
   specific, because the protocol's serializer will handle all protocol-specific
   serialization behaviors.
9. `Document` implementations SHOULD iterate map entries in insertion order
   if possible. For a document created from serialized data, insertion order
   is the order in which the entries appear in the source data.

A recommendation for how to handle the difference in serialization-path
documents and deserialization-path documents is given in the
"`Document` interface implementors"
section.

```java
@PubliclyDocumentedApi
public interface Document {
    /**
     * The details of converting a data carrier object into a Document are left to the
     * SDK implementation. In Smithy-Java, SerializableShape is a base interface for
     * SerializableStruct data carrier objects that requires such objects to have a method "serialize"
     * for feeding themselves into an arbitrary ShapeSerializer.
     *
     * In terms of the specification's described interfaces, the equivalent would be to take the Schema of
     * the data object and pass it and the data object into e.g.
     * a DocumentShapeSerializer's `serializeStruct(Schema, SerializableStruct)` signature.
     * The DocumentShapeSerializer's flush method would then return the Document.
     *
     * The general division of concerns for this conversion pipeline is to have the data object
     * and its schema know what members or value to write, and the DocumentShapeSerializer to accept
     * those calls to create a new Document.
     */
    static Document of(SerializableShape dataObject) {
        var serializer = new DocumentShapeSerializer();
        dataObject.serialize(serializer);
        return serializer.flush();
    }

    /**
     * @return null if the document was not created from a more specific type.
     */
    @Nullable
    ShapeId getDiscriminator();

    ShapeType getShapeType();

    // "as" methods throw if the document doesn't match the requested type.
    boolean asBoolean();
    String asString();
    List<Document> asList();
    Map<String, Document> asMap();

    // Numeric accessors SHOULD automatically coerce a value
    // to the requested numeric type.
    // Cast when necessary, following the idioms of the programming
    // language (e.g., JLS 5.1.3 in Java).
    byte asByte();
    short asShort();
    int asInteger();
    long asLong();
    float asFloat();
    double asDouble();
    BigInteger asBigInteger();
    BigDecimal asBigDecimal();

    // Blob and timestamp have no distinct representation in JSON
    // and will be converted from string or number JSON values.
    // This is detailed later in the specification.
    byte[] asBlob();
    Instant asTimestamp();

    /**
     * Convert the document into a typed data object.
     * This signature MAY vary, especially for implementations without
     * the builder pattern.
     *
     * @param <T> a data object type.
     * @param builder - a data object type's builder.
     * @return typed data object.
     */
    default <T> T asShape(ShapeBuilder<T> builder);

    /**
     * @return null or language-idiomatic equivalent for non-existent values.
     */
    Document getMember(String memberName);
    List<String> getMemberNames();

    default void serialize(ShapeSerializer<?> serializer) {
        serializer.writeDocument(this);
    }
}
```

Consider the following JSON data. Here, the document's discriminator is the
value of the `__type` field, and the document itself is a map with a single
member name "greeting", and single member value "hello".

```json5
// Example: a document received from a service response.
{
  __type: "org.namespace#Greeting",
  greeting: "hello",
}
```

Documents returned from a service carry inherent context necessary for
serialization and deserialization. This context includes the service namespace
(used to resolve relative shape IDs in type discriminators) and codec-specific
details, such as whether the `@jsonName` or `@timestampFormat` traits are
applied.

This required context SHOULD be retained through format-specific Document
implementations that handle protocol-specific traits and resolve relative shape
IDs in discriminators.

```java
public class JsonDocuments {
    public static class BooleanDocument implements Document {
        private boolean value;
        private JsonSettings jsonSettings;
    }

    public static class StringDocument implements Document {
        @Override
        public byte[] asBlob() {
            try {
                // Base64 decode JSON blobs.
                return Base64.getDecoder().decode(value);
            } catch (IllegalArgumentException e) {
                throw new SerializationException("Expected a base64 encoded blob value", e);
            }
        }

        @Override
        public Instant asTimestamp() {
            // Always use the default JSON timestamp format with untyped documents.
            return TimestampResolver.readTimestamp(value, settings.timestampResolver().defaultFormat());
        }
    }
    /* etc. with other Document types */
}

/**
 * Contains characteristics of the protocol.
 * It is useful to keep these separate from a protocol so that
 * JSON serde can be used without a client or server context.
 *
 * A ClientProtocol MAY produce a settings object to be used by its subordinate
 * Codecs, ShapeSerializers, and ShapeDeserializers.
 */
@NonNull
public interface JsonSettings {
    boolean useJsonName();

    boolean useTimestampFormat();

    TimestampFormat getDefaultTimestampFormat();

    String getDefaultNamespace();

    // example is not exhaustive.
}
```

Language implementations that do not use classes to represent documents MUST use
an alternate method with equivalent information.

### Document serialization schemas

The use of schemas in (de)serialization extends to documents.

When (de)serializing a data object that is or includes a document,
implementations SHOULD use a corresponding schema from the
[Smithy prelude](https://smithy.io/2.0/spec/model.html#prelude), e.g.,
`smithy.api#String`, `smithy.api#Boolean`, etc.

Recall that in the [schemas specification](project:schemas.md), the signature of
methods in `ShapeSerializer` are of the pattern:

```java
void writeString(Schema schema, String value);
<V> void writeList(Schema schema, List<V> list);
```

That is, every write-step of serialization needs a schema. Although the schema
is not going to make much of a difference in some method signatures, for
uniformity the spec will recommend certain default schemas for documents.

- For lists, create and use a new `Schema` instance having shape id
  `smithy.api#Document`, but having type `list` and a member schema of
  `smithy.api#Document`.
- For maps, create and use a new `Schema` instance also having shape id
  `smithy.api#Document`, but having type `map`, a key schema of
  `smithy.api#String` a value schema of `smithy.api#Document`.

If an implementation has a way to serialize and deserialize documents without
the use of these default document schemas, for example in a dynamically typed
language, these schemas MAY be omitted.

### Structure and union coercion

1. `Document` MUST NOT implement `asStructure()` nor `asUnion()` methods. These
   require schemas to form valid objects, and therefore are covered by
   `asShape(...)`. Without a schema, the hypothetical structure or union would
   be abstract.
2. Structure-typed documents MUST allow coercion into a string-keyed map;
   calling `asMap()` on a structure document MUST return a map of the _member
   names_ (i.e., not the `jsonName` or `xmlName`) to their document values.

### Number coercion

1. Numeric accessors like `asInteger()` SHOULD automatically convert from the
   actual numeric type to the requested numeric type.
   - Any loss of precision MUST be ignored, such as when converting float to
     integer.
   - An overflow SHOULD be handled idiomatically for the programming language.
2. Programming languages that don’t have the same level of granularity for
   numeric types as the Smithy data model MAY choose to expose only the numeric
   coercion methods that correspond to the programming language.

### Format-specific coercion

Custom document types MAY be implemented for formats like JSON that need to
perform coercion because their data models have fewer types than Smithy.

For JSON:

1. Attempting to access a string document as a blob MUST base64 decode the
   string and return the bytes. This is required because JSON encodings need to
   encode binary data as base64 strings.
2. Attempting to access a string as a timestamp MUST verify that the JSON
   deserializer is configured to use a string-based timestamp format, and if so,
   deserialize the value using that format (like date-time).
   - For example, if a JSON deserializer encounters a string document and is
     configured with a default timestampFormat of 'date-time', then when a
     caller accesses the string as a timestamp, the deserializer parses it using
     the date-time format and returns a language-specific timestamp value.
3. Attempting to access a number as a timestamp MUST verify that the JSON
   deserializer is configured to use a number-based timestamp format, and if so,
   deserialize the value using that format (like epoch-seconds).

### Typed Documents

Any data object of a specific type (shape) can be converted to and from a
document. When a structure-typed data object is converted to a document object,
the document MUST retain the discriminator pointing to the source shape id.

### Typed Document Serialization

1. Protocol implementations MUST be aware of discriminator field conventions
   such as `"__type": "com.absolute#ShapeId"`.
   - documents MUST report their discriminator in a normalized way regardless of
     the protocol (the `Document::getDiscriminator() -> ShapeId` method).
   - documents storing the discriminator MUST allow seamless switching of
     protocols where the discriminator's serialized representation can vary.
2. Some protocols' service responses MAY serialize the shape ID of a document
   using just the shape name, i.e. without the namespace.
   - When clients connect to services using one of these protocols, the client
     MUST configure the protocol to use the service namespace as the default
     namespace for documents. When serializing a document, implementations MUST
     always serialize it as an absolute shape ID to make the documents
     context-free for downstream readers (e.g., service to service passing of
     documents).

## Type Registries

A type registry is essentially a map of `ShapeId`s to a way of building those
shapes' data objects. Because the implementation of data objects varies among
languages, with some having class representations and others being untyped, the
stored "registry value type" will also vary based on implementation.

This specification will use the placeholder `RegistryEntry`, which in Java with
its builder-pattern is:

```java
// Consider this interchangeable with whatever set of information
// individual implementations need to create a data object of type <T>.
// In some implementations, this MAY be directly replaced by the Schema objects.
@OptionalApi
class RegistryEntry<T> {
    Class<T> type;
    /**
     * In smithy-java, the entry contains a supplier function that
     * manufactures a builder from the POJO class into which the document's
     * data will be deserialized.
     */
    Supplier<ShapeBuilder<T>> supplier;
}
```

Although not shown explicitly above, the `ShapeBuilder<T>` has a reference to
the `Schema` object for `<T>`. In all cases the `RegistryEntry` or its
equivalent MUST include a way to find the `Schema` object, the central component
of serialization and deserialization.

Below, _register_ used as a verb means to add a registry entry into the type
registry.

### Capabilities of Type Registries

A `TypeRegistry` MUST be able to _register_ individual entries of `ShapeId`
mapped to corresponding `RegistryEntry`. Dynamic registration is not required.
The registration MAY occur as part of the instantiation process for the
registry.

`TypeRegistry`s MUST be able to convert a `Document` object into a specific
shape's data object provided that the document has a discriminator and the
`RegistryEntry` for that discriminator is in the registry.

Type registries MUST support looking up a `RegistryEntry` by its `ShapeId`. This
MUST allow usage of `Document` discriminators to look up the corresponding
`RegistryEntry`.

Type registries MUST support composition with other type registry instances.

### Availability of Type Registries

Type registries MAY be instantiated for general purposes not specified here.

There is one type registry use-case that MUST exist at the package level. It is
the _**primary type registry**_, the registry for a types or client package that
is meant to be imported by consumers.

The primary type registry instance or factory for that instance MUST be publicly
exported from every package containing types, whether it is an client or a
standalone schemas & types package. The registry or its factory MUST be
statically accessible, such as by a static method or static instance exported
from the package.

The exact syntax with which a package-level registry is accessed or created is
not specified to allow for implementation variations. An end user MUST be able
to access the package primary type registry without needing to first access a
client instance. An end user MUST be able to access to registry without other
prerequisites or required arguments.

```java
// examples of how package level registry SHOULD be accessible.
static {
    // static access from the client is OK. Preferred.
    TypeRegistry registry1 = EventBridge.registry();

    // standalone class is OK.
    TypeRegistry registry2 = new EventBridgeRegistry();
}
```

### What to include in the package level Type Registries

Registration of `RegistryEntry`s with a TypeRegistry SHOULD be code generated.
The primary registry for a package MUST include all shapes in the `shapes`
property of a service with type `structure`. `union` is also excluded, despite
its shared characteristics with the `structure` type. See
[Type generation](https://smithy.io/2.0/guides/building-codegen/overview-and-concepts.html#type-generation).
In practice modeled `union` responses have been sent with discriminators such as
the additional `__type` field within the union data, this is a quirk and not an
indication of intended behavior.

- At time of writing (March 28th, 2025) the service-bound shapes property is not
  yet available. If it is not available during implementation, temporarily
  consider the set of shapes to be empty.

An error registry is a package-level registry (which MAY be internal) used to
assist in the deserialization of error responses.

The creation of this registry MAY be omitted if the existing error
deserialization behavior of your client is not compatible with using a
TypeRegistry. If created, this registry SHOULD be used in ClientProtocol
implementations' deserialization path to look up the schema associated with an
error response using its discriminator, e.g. `__type`. The error registry MUST
include all shapes with the
[error trait](https://smithy.io/2.0/spec/type-refinement-traits.html#error-trait).

### The `TypeRegistry` interface

```java

@PubliclyDocumentedApi
@NonNull
public interface TypeRegistry {
    static TypeRegistry compose(TypeRegistry first, TypeRegistry second);

    /**
     * Gets the shape class registered for the given shape ID.
     *
     * @param shapeId Shape ID to check.
     * @return the shape class registered for this ID, or null if not found.
     */
    Class<? extends SerializableStruct> getShapeClass(ShapeId shapeId);

    @Nullable
    ShapeBuilder<?> createBuilder(ShapeId shapeId);
    @Nullable
    ShapeBuilder<T> createBuilder(ShapeId shapeId, Class<T> type);

    /**
     * Deserializes a document into a shape from this registry.
     *
     * @param document Document to deserialize.
     * @return the deserialized data object.
     * @throws DiscriminatorException if the document has no discriminator.
     * @throws UnsupportedOperationException if the document doesn't match a registered shape.
     */
    default <T> T deserialize(Document document) {
        ShapeId shapeId = document.discriminator();
        ShapeBuilder<T> builder = createBuilder(shapeId, getShapeClass(shapeId));
        if (builder == null) {
            throw new UnsupportedOperationException(
                "Cannot find a registered shape to deserialize document: "
                    + shapeId);
        }
        return document.asShape(builder);
    }

    /**
     * Implementations MAY opt to code-generate all entries inline
     * with the initialization of the TypeRegistry. In the ExampleStaticTypeRegistryContainer
     * example this was replaced by the use of builders.
     */
    @OptionalApi
    void register(ShapeId shapeId, RegistryEntry entry);

    /**
     * Since a ShapeId and RegistryEntry form a Map.Entry,
     * you MAY offer a way to iterate these entries.
     */
    @OptionalApi
    Iterator<Map.Entry<ShapeId, RegistryEntry>> iterator();
}
```

```java
// example document lookup and conversion:
TypeRegistry typeRegistry;
Document document;

MyDataStructure myDataStructure = typeRegistry.deserialize(document);
```

## Test cases

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an `id` and a `documentation` sentence.

* [`document-type-tests.json`](https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/guides/client-guidance/tests/document-type-tests.json) and its [schema](https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/guides/client-guidance/tests/document-type-tests.schema.json): Conversion between serialized JSON, documents and data objects of a test model. 6 tests.
