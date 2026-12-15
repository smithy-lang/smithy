$version: "2"

namespace smithy.protocoltests.corpus

// XmlTraitsProtocolTestService tests the XML structure traits: @xmlFlattened,
// @xmlAttribute, @xmlNamespace and @xmlName on list and map members. It is
// mixed into every protocol that serializes XML.
//
// The sparse variants of the flattened operations are left out. XML has no
// encoding for a null list element or map value.
@mixin
service XmlTraitsProtocolTestService {
    operations: [
        FlattenedListOfScalars
        FlattenedListOfStructs
        FlattenedListOfLists
        FlattenedListOfMaps
        FlattenedListOfUnions
        FlattenedMapOfScalars
        FlattenedMapOfStructs
        FlattenedMapOfMaps
        FlattenedMapOfLists
        FlattenedMapOfUnions
        XmlAttributeMembers
        XmlNamespaceMembers
        XmlNamespaceOnUnion
        XmlNamedListMembers
        XmlNamedMapMembers
        FlattenedXmlNamedListMembers
        FlattenedXmlNamedMapMembers
        XmlNameOnTargetShape
    ]
}

operation FlattenedListOfScalars {
    input := with [FlattenedListOfScalarsMixin] {}
    output := with [FlattenedListOfScalarsMixin] {}
}

@mixin
structure FlattenedListOfScalarsMixin {
    @xmlFlattened
    booleans: BooleanList

    @xmlFlattened
    bytes: ByteList

    @xmlFlattened
    shorts: ShortList

    @xmlFlattened
    integers: IntegerList

    @xmlFlattened
    longs: LongList

    @xmlFlattened
    floats: FloatList

    @xmlFlattened
    doubles: DoubleList

    @xmlFlattened
    bigIntegers: BigIntegerList

    @xmlFlattened
    bigDecimals: BigDecimalList

    @xmlFlattened
    strings: StringList

    @xmlFlattened
    blobs: BlobList

    @xmlFlattened
    timestamps: TimestampList

    @xmlFlattened
    enums: CorpusStringEnumList

    @xmlFlattened
    intEnums: CorpusIntEnumList
}

operation FlattenedListOfStructs {
    input := with [FlattenedListOfStructsMixin] {}
    output := with [FlattenedListOfStructsMixin] {}
}

@mixin
structure FlattenedListOfStructsMixin {
    @xmlFlattened
    values: SimpleStructList
}

operation FlattenedListOfLists {
    input := with [FlattenedListOfListsMixin] {}
    output := with [FlattenedListOfListsMixin] {}
}

@mixin
structure FlattenedListOfListsMixin {
    @xmlFlattened
    booleans: ListOfBooleanList

    @xmlFlattened
    integers: ListOfIntegerList

    @xmlFlattened
    strings: ListOfStringList

    @xmlFlattened
    blobs: ListOfBlobList

    @xmlFlattened
    timestamps: ListOfTimestampList

    @xmlFlattened
    enums: ListOfCorpusStringEnumList

    @xmlFlattened
    intEnums: ListOfCorpusIntEnumList
}

operation FlattenedListOfMaps {
    input := with [FlattenedListOfMapsMixin] {}
    output := with [FlattenedListOfMapsMixin] {}
}

@mixin
structure FlattenedListOfMapsMixin {
    @xmlFlattened
    booleans: ListOfBooleanMap

    @xmlFlattened
    integers: ListOfIntegerMap

    @xmlFlattened
    strings: ListOfStringMap

    @xmlFlattened
    blobs: ListOfBlobMap

    @xmlFlattened
    timestamps: ListOfTimestampMap

    @xmlFlattened
    enums: ListOfCorpusStringEnumMap

    @xmlFlattened
    intEnums: ListOfCorpusIntEnumMap
}

operation FlattenedListOfUnions {
    input := with [FlattenedListOfUnionsMixin] {}
    output := with [FlattenedListOfUnionsMixin] {}
}

@mixin
structure FlattenedListOfUnionsMixin {
    @xmlFlattened
    values: CorpusUnionList
}

operation FlattenedMapOfScalars {
    input := with [FlattenedMapOfScalarsMixin] {}
    output := with [FlattenedMapOfScalarsMixin] {}
}

@mixin
structure FlattenedMapOfScalarsMixin {
    @xmlFlattened
    booleans: BooleanMap

    @xmlFlattened
    bytes: ByteMap

    @xmlFlattened
    shorts: ShortMap

    @xmlFlattened
    integers: IntegerMap

    @xmlFlattened
    longs: LongMap

    @xmlFlattened
    floats: FloatMap

    @xmlFlattened
    doubles: DoubleMap

    @xmlFlattened
    bigIntegers: BigIntegerMap

    @xmlFlattened
    bigDecimals: BigDecimalMap

    @xmlFlattened
    strings: StringMap

    @xmlFlattened
    blobs: BlobMap

    @xmlFlattened
    timestamps: TimestampMap

    @xmlFlattened
    enums: CorpusStringEnumMap

    @xmlFlattened
    intEnums: CorpusIntEnumMap
}

operation FlattenedMapOfStructs {
    input := with [FlattenedMapOfStructsMixin] {}
    output := with [FlattenedMapOfStructsMixin] {}
}

@mixin
structure FlattenedMapOfStructsMixin {
    @xmlFlattened
    values: SimpleStructMap
}

operation FlattenedMapOfMaps {
    input := with [FlattenedMapOfMapsMixin] {}
    output := with [FlattenedMapOfMapsMixin] {}
}

@mixin
structure FlattenedMapOfMapsMixin {
    @xmlFlattened
    booleans: MapOfBooleanMap

    @xmlFlattened
    integers: MapOfIntegerMap

    @xmlFlattened
    strings: MapOfStringMap

    @xmlFlattened
    blobs: MapOfBlobMap

    @xmlFlattened
    timestamps: MapOfTimestampMap

    @xmlFlattened
    enums: MapOfCorpusStringEnumMap

    @xmlFlattened
    intEnums: MapOfCorpusIntEnumMap
}

operation FlattenedMapOfLists {
    input := with [FlattenedMapOfListsMixin] {}
    output := with [FlattenedMapOfListsMixin] {}
}

@mixin
structure FlattenedMapOfListsMixin {
    @xmlFlattened
    booleans: MapOfBooleanList

    @xmlFlattened
    integers: MapOfIntegerList

    @xmlFlattened
    strings: MapOfStringList

    @xmlFlattened
    blobs: MapOfBlobList

    @xmlFlattened
    timestamps: MapOfTimestampList

    @xmlFlattened
    enums: MapOfCorpusStringEnumList

    @xmlFlattened
    intEnums: MapOfCorpusIntEnumList
}

operation FlattenedMapOfUnions {
    input := with [FlattenedMapOfUnionsMixin] {}
    output := with [FlattenedMapOfUnionsMixin] {}
}

@mixin
structure FlattenedMapOfUnionsMixin {
    @xmlFlattened
    values: CorpusUnionMap
}

operation XmlAttributeMembers {
    input := with [XmlAttributeMembersMixin] {}
    output := with [XmlAttributeMembersMixin] {}
}

@mixin
structure XmlAttributeMembersMixin {
    value: XmlAttributeStruct
}

structure XmlAttributeStruct {
    @xmlAttribute
    booleanAttribute: Boolean

    @xmlAttribute
    byteAttribute: Byte

    @xmlAttribute
    shortAttribute: Short

    @xmlAttribute
    integerAttribute: Integer

    @xmlAttribute
    longAttribute: Long

    @xmlAttribute
    floatAttribute: Float

    @xmlAttribute
    doubleAttribute: Double

    @xmlAttribute
    stringAttribute: String

    @xmlAttribute
    dateTimeAttribute: DateTimeTimestamp

    @xmlAttribute
    epochSecondsAttribute: EpochSecondsTimestamp

    @xmlAttribute
    httpDateAttribute: HttpDateTimestamp

    @xmlAttribute
    enumAttribute: CorpusStringEnum

    @xmlAttribute
    intEnumAttribute: CorpusIntEnum

    @xmlAttribute
    @xmlName("renamed-attribute")
    renamedAttribute: String

    stringMember: String
}

operation XmlNamespaceMembers {
    input := with [XmlNamespaceMembersMixin] {}
    output := with [XmlNamespaceMembersMixin] {}
}

@mixin
structure XmlNamespaceMembersMixin {
    nested: XmlNamespaceNested
}

structure XmlNamespaceNested {
    @xmlNamespace(uri: "https://prefixed.example.com", prefix: "baz")
    prefixedMember: String

    @xmlNamespace(uri: "https://member.example.com")
    unprefixedMember: String

    @xmlNamespace(uri: "https://list.example.com")
    namespacedList: XmlNamespacedList

    @xmlFlattened
    namespacedFlattenedList: XmlNamespacedList

    @xmlFlattened
    @xmlName("KVP")
    @xmlNamespace(uri: "https://map-member.example.com")
    namespacedFlattenedMap: XmlNamespacedMap

    shapeNamespaced: XmlNamespacedStruct

    plainMember: String
}

@xmlNamespace(uri: "https://shape.example.com")
structure XmlNamespacedStruct {
    value: String
}

list XmlNamespacedList {
    @xmlNamespace(uri: "https://list-member.example.com")
    member: String
}

map XmlNamespacedMap {
    @xmlName("K")
    @xmlNamespace(uri: "https://map-key.example.com")
    key: String

    @xmlName("V")
    @xmlNamespace(uri: "https://map-value.example.com")
    value: String
}

operation XmlNamespaceOnUnion {
    input := with [XmlNamespaceOnUnionMixin] {}
    output := with [XmlNamespaceOnUnionMixin] {}
}

@mixin
structure XmlNamespaceOnUnionMixin {
    @xmlNamespace(uri: "https://union-holder.example.com")
    value: XmlNamespacedUnion
}

union XmlNamespacedUnion {
    @xmlNamespace(uri: "https://union-member.example.com")
    namespacedValue: String

    plainValue: String
}

operation XmlNamedListMembers {
    input := with [XmlNamedListMembersMixin] {}
    output := with [XmlNamedListMembersMixin] {}
}

@mixin
structure XmlNamedListMembersMixin {
    renamedMembers: ListWithXmlName
    renamedStructMembers: StructListWithXmlName
}

list ListWithXmlName {
    @xmlName("item")
    member: String
}

list StructListWithXmlName {
    @xmlName("item")
    member: SimpleStruct
}

operation XmlNamedMapMembers {
    input := with [XmlNamedMapMembersMixin] {}
    output := with [XmlNamedMapMembersMixin] {}
}

@mixin
structure XmlNamedMapMembersMixin {
    renamedKeysAndValues: MapWithXmlName
    renamedKeys: MapWithXmlNameKeys
    renamedStructValues: StructMapWithXmlName
}

map MapWithXmlName {
    @xmlName("K")
    key: String

    @xmlName("V")
    value: String
}

map MapWithXmlNameKeys {
    @xmlName("K")
    key: String

    value: String
}

map StructMapWithXmlName {
    @xmlName("K")
    key: String

    @xmlName("V")
    value: SimpleStruct
}

operation FlattenedXmlNamedListMembers {
    input := with [FlattenedXmlNamedListMembersMixin] {}
    output := with [FlattenedXmlNamedListMembersMixin] {}
}

// The @xmlName on the targeted list member is ignored when the list is
// flattened. Only the @xmlName on the member holding the list is used.
@mixin
structure FlattenedXmlNamedListMembersMixin {
    @xmlFlattened
    @xmlName("Hi")
    renamedHolder: ListWithXmlName
}

operation FlattenedXmlNamedMapMembers {
    input := with [FlattenedXmlNamedMapMembersMixin] {}
    output := with [FlattenedXmlNamedMapMembersMixin] {}
}

// A flattened map keeps the @xmlName of its key and value members. The name of
// the entry comes from the member holding the map.
@mixin
structure FlattenedXmlNamedMapMembersMixin {
    @xmlFlattened
    @xmlName("Hi")
    renamedHolder: MapWithXmlName

    @xmlFlattened
    unnamedHolder: MapWithXmlName
}

operation XmlNameOnTargetShape {
    input :=
        @xmlName("IgnoredInput")
        with [XmlNameOnTargetShapeMixin] {}

    output :=
        @xmlName("IgnoredOutput")
        with [XmlNameOnTargetShapeMixin] {}
}

// The query protocols ignore an @xmlName on a shape. A member that targets the
// shape keeps its own name, and the name on an operation's input or output does
// not rename the request or response wrapper. Only an @xmlName on the member
// counts. restXml honors a shape's @xmlName in some positions, so its cases for
// this operation differ.
@mixin
structure XmlNameOnTargetShapeMixin {
    structMember: StructNamedOnShape
    unionMember: UnionNamedOnShape
}

@xmlName("IgnoredStruct")
structure StructNamedOnShape {
    stringMember: String
}

@xmlName("IgnoredUnion")
union UnionNamedOnShape {
    stringValue: String
    integerValue: Integer
}
