$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use aws.protocoltests.config#ErrorCodeParams
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "Ec2QueryScalarMembersSerializeBoolean"
        documentation: "Serializes a boolean"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BooleanMember=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { booleanMember: true }
    }
    {
        id: "Ec2QueryScalarMembersSerializeBooleanZero"
        documentation: "Serializes a boolean whose value is false"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BooleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { booleanMember: false }
    }
    {
        id: "Ec2QueryScalarMembersSerializeByte"
        documentation: "Serializes a byte"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&ByteMember=5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { byteMember: 5 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeByteZero"
        documentation: "Serializes a byte whose value is zero"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&ByteMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { byteMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeShort"
        documentation: "Serializes a short"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&ShortMember=256"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { shortMember: 256 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeShortZero"
        documentation: "Serializes a short whose value is zero"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&ShortMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { shortMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeInteger"
        documentation: "Serializes a integer"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&IntegerMember=1234"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { integerMember: 1234 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeIntegerZero"
        documentation: "Serializes a integer whose value is zero"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&IntegerMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { integerMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeLong"
        documentation: "Serializes a long"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&LongMember=999999999999"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { longMember: 999999999999 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeLongZero"
        documentation: "Serializes a long whose value is zero"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&LongMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { longMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeFloat"
        documentation: "Serializes a float"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&FloatMember=1.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: 1.5 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeFloatZero"
        documentation: "Serializes a float whose value is zero"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&FloatMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeDouble"
        documentation: "Serializes a double"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&DoubleMember=2.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: 2.5 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeDoubleZero"
        documentation: "Serializes a double whose value is zero"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&DoubleMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeBigInteger"
        tags: ["arbitrary-precision"]
        documentation: "Serializes a bigInteger as a decimal number"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BigIntegerMember=12345"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { bigIntegerMember: 12345 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeBigDecimal"
        tags: ["arbitrary-precision"]
        documentation: "Serializes a bigDecimal as a decimal number"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BigDecimalMember=123.456"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { bigDecimalMember: 123.456 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeString"
        documentation: "Serializes a string"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringMember=hello"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "hello" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeStringZero"
        documentation: "Serializes a string whose value is an empty string"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringMember="
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeBlob"
        documentation: "Serializes a blob as a base64 string"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BlobMember=Zm9v"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "foo" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeBlobZero"
        documentation: "Serializes a blob whose value is an empty blob"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BlobMember="
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeDateTime"
        documentation: "Serializes a timestamp with a date-time format as a date-time string"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&DateTimeMember=2021-01-01T12%3A34%3A56Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeEpochSeconds"
        documentation: "Serializes a timestamp with an epoch-seconds format as epoch seconds"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&EpochSecondsMember=1612325106"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { epochSecondsMember: #timestamp "2021-02-03T04:05:06Z" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeHttpDate"
        documentation: "Serializes a timestamp with a http-date format as a http-date string"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&HttpDateMember=Thu%2C%2004%20Mar%202021%2005%3A06%3A07%20GMT"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { httpDateMember: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeStringEnum"
        documentation: "Serializes a string enum"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringEnum=Foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringEnum: "Foo" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeIntEnum"
        documentation: "Serializes a intEnum"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&IntEnum=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { intEnum: 1 }
    }
    {
        id: "Ec2QueryScalarMembersSerializeFloatNaN"
        tags: ["non-finite-floats"]
        documentation: "Serializes a NaN float as the string NaN"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&FloatMember=NaN"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: "NaN" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeFloatInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a Infinity float as the string Infinity"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&FloatMember=Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: "Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeFloatNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a -Infinity float as the string -Infinity"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&FloatMember=-Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: "-Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeDoubleNaN"
        tags: ["non-finite-floats"]
        documentation: "Serializes a NaN double as the string NaN"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&DoubleMember=NaN"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: "NaN" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeDoubleInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a Infinity double as the string Infinity"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&DoubleMember=Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: "Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersSerializeDoubleNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a -Infinity double as the string -Infinity"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&DoubleMember=-Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: "-Infinity" }
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "Ec2QueryScalarMembersDeserializeBoolean"
        documentation: "Deserializes a boolean"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <booleanMember>true</booleanMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { booleanMember: true }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeBooleanZero"
        documentation: "Deserializes a boolean whose value is false"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <booleanMember>false</booleanMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { booleanMember: false }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeByte"
        documentation: "Deserializes a byte"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <byteMember>5</byteMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { byteMember: 5 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeByteZero"
        documentation: "Deserializes a byte whose value is zero"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <byteMember>0</byteMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { byteMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeShort"
        documentation: "Deserializes a short"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <shortMember>256</shortMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { shortMember: 256 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeShortZero"
        documentation: "Deserializes a short whose value is zero"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <shortMember>0</shortMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { shortMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeInteger"
        documentation: "Deserializes a integer"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <integerMember>1234</integerMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { integerMember: 1234 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeIntegerZero"
        documentation: "Deserializes a integer whose value is zero"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <integerMember>0</integerMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { integerMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeLong"
        documentation: "Deserializes a long"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <longMember>999999999999</longMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { longMember: 999999999999 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeLongZero"
        documentation: "Deserializes a long whose value is zero"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <longMember>0</longMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { longMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeFloat"
        documentation: "Deserializes a float"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <floatMember>1.5</floatMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: 1.5 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeFloatZero"
        documentation: "Deserializes a float whose value is zero"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <floatMember>0</floatMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDouble"
        documentation: "Deserializes a double"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <doubleMember>2.5</doubleMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: 2.5 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDoubleZero"
        documentation: "Deserializes a double whose value is zero"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <doubleMember>0</doubleMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: 0 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeBigInteger"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes a bigInteger from a decimal number"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <bigIntegerMember>12345</bigIntegerMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { bigIntegerMember: 12345 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeBigDecimal"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes a bigDecimal from a decimal number"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <bigDecimalMember>123.456</bigDecimalMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { bigDecimalMember: 123.456 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeString"
        documentation: "Deserializes a string"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>hello</stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "hello" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeStringZero"
        documentation: "Deserializes a string whose value is an empty string"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember></stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeBlob"
        documentation: "Deserializes a blob from a base64 string"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <blobMember>Zm9v</blobMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "foo" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeBlobZero"
        documentation: "Deserializes a blob whose value is an empty blob"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <blobMember></blobMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDateTime"
        documentation: "Deserializes a timestamp with a date-time format from a date-time string"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <dateTimeMember>2021-01-01T12:34:56Z</dateTimeMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeEpochSeconds"
        documentation: "Deserializes a timestamp with an epoch-seconds format from epoch seconds"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <epochSecondsMember>1612325106</epochSecondsMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { epochSecondsMember: #timestamp "2021-02-03T04:05:06Z" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeHttpDate"
        documentation: "Deserializes a timestamp with a http-date format from a http-date string"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <httpDateMember>Thu, 04 Mar 2021 05:06:07 GMT</httpDateMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { httpDateMember: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeStringEnum"
        documentation: "Deserializes a string enum"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringEnum>Foo</stringEnum>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringEnum: "Foo" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeIntEnum"
        documentation: "Deserializes a intEnum"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <intEnum>1</intEnum>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { intEnum: 1 }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeFloatNaN"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a NaN float from the string NaN"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <floatMember>NaN</floatMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: "NaN" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeFloatInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a Infinity float from the string Infinity"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <floatMember>Infinity</floatMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: "Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeFloatNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a -Infinity float from the string -Infinity"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <floatMember>-Infinity</floatMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: "-Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDoubleNaN"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a NaN double from the string NaN"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <doubleMember>NaN</doubleMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: "NaN" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDoubleInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a Infinity double from the string Infinity"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <doubleMember>Infinity</doubleMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: "Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDoubleNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a -Infinity double from the string -Infinity"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <doubleMember>-Infinity</doubleMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: "-Infinity" }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeIgnoresUnknownFields"
        tags: ["unknown-fields"]
        documentation: "Client ignores unrecognized elements in the response"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>hello</stringMember>
                <unknownField>ignored</unknownField>
                <anotherUnknown>42</anotherUnknown>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: { stringMember: "hello" }
    }
])

apply smithy.protocoltests.corpus#ListOfScalars @httpRequestTests([
    {
        id: "Ec2QueryListOfScalarsPopulated"
        documentation: "Serializes all scalar list types"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ListOfScalars&Version=2020-01-08&Booleans.1=true&Booleans.2=false&Bytes.1=5&Bytes.2=6&Shorts.1=256&Shorts.2=257&Integers.1=1&Integers.2=2&Integers.3=3&Longs.1=999999999999&Longs.2=999999999998&Floats.1=1.5&Floats.2=2.5&Doubles.1=3.5&Doubles.2=4.5&Strings.1=foo&Strings.2=bar&Blobs.1=Zm9v&Blobs.2=YmFy&Timestamps.1=2021-01-01T00%3A00%3A00Z&Timestamps.2=2021-01-02T00%3A00%3A00Z&Enums.1=Foo&Enums.2=Bar&IntEnums.1=1&IntEnums.2=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: [true, false]
            bytes: [5, 6]
            shorts: [256, 257]
            integers: [1, 2, 3]
            longs: [999999999999, 999999999998]
            floats: [1.5, 2.5]
            doubles: [3.5, 4.5]
            strings: ["foo", "bar"]
            blobs: ["foo", "bar"]
            timestamps: [#timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z"]
            enums: ["Foo", "Bar"]
            intEnums: [1, 2]
        }
    }
    {
        id: "Ec2QueryListOfScalarsEmpty"
        tags: ["empty"]
        documentation: "Does not serialize empty lists"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ListOfScalars&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: []
            bytes: []
            shorts: []
            integers: []
            longs: []
            floats: []
            doubles: []
            strings: []
            blobs: []
            timestamps: []
            enums: []
            intEnums: []
        }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ListOfScalars @httpResponseTests([
    {
        id: "Ec2QueryListOfScalarsPopulatedResponse"
        documentation: "Deserializes all scalar list types"
        protocol: ec2Query
        code: 200
        body: """
            <ListOfScalarsResponse xmlns="https://example.com/">
                <booleans>
                    <member>true</member>
                    <member>false</member>
                </booleans>
                <bytes>
                    <member>5</member>
                    <member>6</member>
                </bytes>
                <shorts>
                    <member>256</member>
                    <member>257</member>
                </shorts>
                <integers>
                    <member>1</member>
                    <member>2</member>
                    <member>3</member>
                </integers>
                <longs>
                    <member>999999999999</member>
                    <member>999999999998</member>
                </longs>
                <floats>
                    <member>1.5</member>
                    <member>2.5</member>
                </floats>
                <doubles>
                    <member>3.5</member>
                    <member>4.5</member>
                </doubles>
                <strings>
                    <member>foo</member>
                    <member>bar</member>
                </strings>
                <blobs>
                    <member>Zm9v</member>
                    <member>YmFy</member>
                </blobs>
                <timestamps>
                    <member>2021-01-01T00:00:00Z</member>
                    <member>2021-01-02T00:00:00Z</member>
                </timestamps>
                <enums>
                    <member>Foo</member>
                    <member>Bar</member>
                </enums>
                <intEnums>
                    <member>1</member>
                    <member>2</member>
                </intEnums>
            </ListOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: [true, false]
            bytes: [5, 6]
            shorts: [256, 257]
            integers: [1, 2, 3]
            longs: [999999999999, 999999999998]
            floats: [1.5, 2.5]
            doubles: [3.5, 4.5]
            strings: ["foo", "bar"]
            blobs: ["foo", "bar"]
            timestamps: [#timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z"]
            enums: ["Foo", "Bar"]
            intEnums: [1, 2]
        }
    }
    {
        id: "Ec2QueryListOfScalarsEmptyResponse"
        tags: ["empty"]
        documentation: "Deserializes empty lists"
        protocol: ec2Query
        code: 200
        body: """
            <ListOfScalarsResponse xmlns="https://example.com/">
                <booleans/>
                <bytes/>
                <shorts/>
                <integers/>
                <longs/>
                <floats/>
                <doubles/>
                <strings/>
                <blobs/>
                <timestamps/>
                <enums/>
                <intEnums/>
            </ListOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: []
            bytes: []
            shorts: []
            integers: []
            longs: []
            floats: []
            doubles: []
            strings: []
            blobs: []
            timestamps: []
            enums: []
            intEnums: []
        }
    }
])

apply smithy.protocoltests.corpus#MapOfScalars @httpResponseTests([
    {
        id: "Ec2QueryMapOfScalarsPopulatedResponse"
        documentation: "Deserializes all scalar map types"
        protocol: ec2Query
        code: 200
        body: """
            <MapOfScalarsResponse xmlns="https://example.com/">
                <booleans>
                    <entry>
                        <key>a</key>
                        <value>true</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>false</value>
                    </entry>
                </booleans>
                <bytes>
                    <entry>
                        <key>a</key>
                        <value>5</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>6</value>
                    </entry>
                </bytes>
                <shorts>
                    <entry>
                        <key>a</key>
                        <value>256</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>257</value>
                    </entry>
                </shorts>
                <integers>
                    <entry>
                        <key>a</key>
                        <value>1</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>2</value>
                    </entry>
                </integers>
                <longs>
                    <entry>
                        <key>a</key>
                        <value>999999999999</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>999999999998</value>
                    </entry>
                </longs>
                <floats>
                    <entry>
                        <key>a</key>
                        <value>1.5</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>2.5</value>
                    </entry>
                </floats>
                <doubles>
                    <entry>
                        <key>a</key>
                        <value>3.5</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>4.5</value>
                    </entry>
                </doubles>
                <strings>
                    <entry>
                        <key>a</key>
                        <value>foo</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>bar</value>
                    </entry>
                </strings>
                <blobs>
                    <entry>
                        <key>a</key>
                        <value>Zm9v</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>YmFy</value>
                    </entry>
                </blobs>
                <timestamps>
                    <entry>
                        <key>a</key>
                        <value>2021-01-01T00:00:00Z</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>2021-01-02T00:00:00Z</value>
                    </entry>
                </timestamps>
                <enums>
                    <entry>
                        <key>a</key>
                        <value>Foo</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>Bar</value>
                    </entry>
                </enums>
                <intEnums>
                    <entry>
                        <key>a</key>
                        <value>1</value>
                    </entry>
                    <entry>
                        <key>b</key>
                        <value>2</value>
                    </entry>
                </intEnums>
            </MapOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: { a: true, b: false }
            bytes: { a: 5, b: 6 }
            shorts: { a: 256, b: 257 }
            integers: { a: 1, b: 2 }
            longs: { a: 999999999999, b: 999999999998 }
            floats: { a: 1.5, b: 2.5 }
            doubles: { a: 3.5, b: 4.5 }
            strings: { a: "foo", b: "bar" }
            blobs: { a: "foo", b: "bar" }
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: #timestamp "2021-01-02T00:00:00Z" }
            enums: { a: "Foo", b: "Bar" }
            intEnums: { a: 1, b: 2 }
        }
    }
    {
        id: "Ec2QueryMapOfScalarsEmptyResponse"
        tags: ["empty"]
        documentation: "Deserializes empty maps"
        protocol: ec2Query
        code: 200
        body: """
            <MapOfScalarsResponse xmlns="https://example.com/">
                <booleans/>
                <bytes/>
                <shorts/>
                <integers/>
                <longs/>
                <floats/>
                <doubles/>
                <strings/>
                <blobs/>
                <timestamps/>
                <enums/>
                <intEnums/>
            </MapOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: {}
            bytes: {}
            shorts: {}
            integers: {}
            longs: {}
            floats: {}
            doubles: {}
            strings: {}
            blobs: {}
            timestamps: {}
            enums: {}
            intEnums: {}
        }
    }
])

apply smithy.protocoltests.corpus#StructOfScalars @httpRequestTests([
    {
        id: "Ec2QueryStructOfScalarsPopulated"
        documentation: "Serializes a fully populated nested struct"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=StructOfScalars&Version=2020-01-08&Value.BooleanMember=true&Value.ByteMember=5&Value.ShortMember=256&Value.IntegerMember=1234&Value.LongMember=999999999999&Value.FloatMember=1.5&Value.DoubleMember=2.5&Value.StringMember=hello&Value.BlobMember=Zm9v&Value.DateTimeMember=2021-01-01T12%3A34%3A56Z&Value.EpochSecondsMember=1612325106&Value.HttpDateMember=Thu%2C%2004%20Mar%202021%2005%3A06%3A07%20GMT&Value.StringEnum=Foo&Value.IntEnum=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                booleanMember: true
                byteMember: 5
                shortMember: 256
                integerMember: 1234
                longMember: 999999999999
                floatMember: 1.5
                doubleMember: 2.5
                stringMember: "hello"
                blobMember: "foo"
                dateTimeMember: #timestamp "2021-01-01T12:34:56Z"
                epochSecondsMember: #timestamp "2021-02-03T04:05:06Z"
                httpDateMember: #timestamp "2021-03-04T05:06:07Z"
                stringEnum: "Foo"
                intEnum: 1
            }
        }
    }
])

apply smithy.protocoltests.corpus#StructOfScalars @httpResponseTests([
    {
        id: "Ec2QueryStructOfScalarsPopulatedResponse"
        documentation: "Deserializes a fully populated nested struct"
        protocol: ec2Query
        code: 200
        body: """
            <StructOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <booleanMember>true</booleanMember>
                    <byteMember>5</byteMember>
                    <shortMember>256</shortMember>
                    <integerMember>1234</integerMember>
                    <longMember>999999999999</longMember>
                    <floatMember>1.5</floatMember>
                    <doubleMember>2.5</doubleMember>
                    <stringMember>hello</stringMember>
                    <blobMember>Zm9v</blobMember>
                    <dateTimeMember>2021-01-01T12:34:56Z</dateTimeMember>
                    <epochSecondsMember>1612325106</epochSecondsMember>
                    <httpDateMember>Thu, 04 Mar 2021 05:06:07 GMT</httpDateMember>
                    <stringEnum>Foo</stringEnum>
                    <intEnum>1</intEnum>
                </value>
            </StructOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                booleanMember: true
                byteMember: 5
                shortMember: 256
                integerMember: 1234
                longMember: 999999999999
                floatMember: 1.5
                doubleMember: 2.5
                stringMember: "hello"
                blobMember: "foo"
                dateTimeMember: #timestamp "2021-01-01T12:34:56Z"
                epochSecondsMember: #timestamp "2021-02-03T04:05:06Z"
                httpDateMember: #timestamp "2021-03-04T05:06:07Z"
                stringEnum: "Foo"
                intEnum: 1
            }
        }
    }
])

apply smithy.protocoltests.corpus#StructOfScalars @httpRequestTests([
    {
        id: "Ec2QueryStructOfScalarsAllMembersUnset"
        tags: ["empty"]
        documentation: """
            Serializes a nested struct whose members are all unset as no keys"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=StructOfScalars&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {}
        }
    }
    {
        id: "Ec2QueryStructOfScalarsEmptyStruct"
        tags: ["empty"]
        documentation: """
            Serializes a member that targets a structure with no members as no keys"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=StructOfScalars&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            emptyValue: {}
        }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#StructOfScalars @httpResponseTests([
    {
        id: "Ec2QueryStructOfScalarsAllMembersUnsetResponse"
        tags: ["empty"]
        documentation: "Deserializes a nested struct whose members are all absent"
        protocol: ec2Query
        code: 200
        body: """
            <StructOfScalarsResponse xmlns="https://example.com/">
                <value/>
            </StructOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {}
        }
    }
    {
        id: "Ec2QueryStructOfScalarsEmptyStructResponse"
        tags: ["empty"]
        documentation: "Deserializes a member that targets a structure with no members"
        protocol: ec2Query
        code: 200
        body: """
            <StructOfScalarsResponse xmlns="https://example.com/">
                <emptyValue/>
            </StructOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            emptyValue: {}
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfScalars @httpRequestTests([
    {
        id: "Ec2QueryUnionOfScalarsStringSerialize"
        documentation: "Serializes union string variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.StringValue=hello"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { stringValue: "hello" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsBooleanSerialize"
        documentation: "Serializes union boolean variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.BooleanValue=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { booleanValue: true }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsByteSerialize"
        documentation: "Serializes union byte variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.ByteValue=9"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { byteValue: 9 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsShortSerialize"
        documentation: "Serializes union short variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.ShortValue=512"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { shortValue: 512 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsIntegerSerialize"
        documentation: "Serializes union integer variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.IntegerValue=42"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { integerValue: 42 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsLongSerialize"
        documentation: "Serializes union long variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.LongValue=999999999999"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { longValue: 999999999999 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsFloatSerialize"
        documentation: "Serializes union float variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.FloatValue=1.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { floatValue: 1.5 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsDoubleSerialize"
        documentation: "Serializes union double variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.DoubleValue=2.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsBlobSerialize"
        documentation: "Serializes union blob variant (base64 on wire)"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.BlobValue=Zm9v"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { blobValue: "foo" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsTimestampSerialize"
        documentation: "Serializes union timestamp variant (date-time on wire)"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.TimestampValue=2021-01-01T00%3A00%3A00Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { timestampValue: #timestamp "2021-01-01T00:00:00Z" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsEnumSerialize"
        documentation: "Serializes union enum variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.EnumValue=Foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { enumValue: "Foo" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsIntEnumSerialize"
        documentation: "Serializes union intEnum variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.IntEnumValue=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { intEnumValue: 1 }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfScalars @httpResponseTests([
    {
        id: "Ec2QueryUnionOfScalarsStringDeserialize"
        documentation: "Deserializes union string variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <stringValue>hello</stringValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { stringValue: "hello" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsBooleanDeserialize"
        documentation: "Deserializes union boolean variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <booleanValue>true</booleanValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { booleanValue: true }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsByteDeserialize"
        documentation: "Deserializes union byte variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <byteValue>9</byteValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { byteValue: 9 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsShortDeserialize"
        documentation: "Deserializes union short variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <shortValue>512</shortValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { shortValue: 512 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsIntegerDeserialize"
        documentation: "Deserializes union integer variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <integerValue>42</integerValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { integerValue: 42 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsLongDeserialize"
        documentation: "Deserializes union long variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <longValue>999999999999</longValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { longValue: 999999999999 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsFloatDeserialize"
        documentation: "Deserializes union float variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <floatValue>1.5</floatValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { floatValue: 1.5 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsDoubleDeserialize"
        documentation: "Deserializes union double variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <doubleValue>2.5</doubleValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsBlobDeserialize"
        documentation: "Deserializes union blob variant (base64 on wire)"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <blobValue>Zm9v</blobValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { blobValue: "foo" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsTimestampDeserialize"
        documentation: "Deserializes union timestamp variant (date-time on wire)"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <timestampValue>2021-01-01T00:00:00Z</timestampValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { timestampValue: #timestamp "2021-01-01T00:00:00Z" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsEnumDeserialize"
        documentation: "Deserializes union enum variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <enumValue>Foo</enumValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { enumValue: "Foo" }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsIntEnumDeserialize"
        documentation: "Deserializes union intEnum variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <intEnumValue>1</intEnumValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { intEnumValue: 1 }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfStruct @httpRequestTests([
    {
        id: "Ec2QueryUnionOfStructSerialize"
        documentation: "Serializes union struct variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfStruct&Version=2020-01-08&Value.StructValue.StringMember=hello&Value.StructValue.IntegerMember=42&Value.StructValue.BooleanMember=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                structValue: { stringMember: "hello", integerMember: 42, booleanMember: true }
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfStruct @httpResponseTests([
    {
        id: "Ec2QueryUnionOfStructDeserialize"
        documentation: "Deserializes union struct variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfStructResponse xmlns="https://example.com/">
                <value>
                    <structValue>
                        <stringMember>hello</stringMember>
                        <integerMember>42</integerMember>
                        <booleanMember>true</booleanMember>
                    </structValue>
                </value>
            </UnionOfStructResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                structValue: { stringMember: "hello", integerMember: 42, booleanMember: true }
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfList @httpRequestTests([
    {
        id: "Ec2QueryUnionOfListSerialize"
        documentation: "Serializes union list variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfList&Version=2020-01-08&Value.ListValue.1=a&Value.ListValue.2=b&Value.ListValue.3=c"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                listValue: ["a", "b", "c"]
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfList @httpResponseTests([
    {
        id: "Ec2QueryUnionOfListDeserialize"
        documentation: "Deserializes union list variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfListResponse xmlns="https://example.com/">
                <value>
                    <listValue>
                        <member>a</member>
                        <member>b</member>
                        <member>c</member>
                    </listValue>
                </value>
            </UnionOfListResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                listValue: ["a", "b", "c"]
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfMap @httpResponseTests([
    {
        id: "Ec2QueryUnionOfMapDeserialize"
        documentation: "Deserializes union map variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfMapResponse xmlns="https://example.com/">
                <value>
                    <mapValue>
                        <entry>
                            <key>k1</key>
                            <value>v1</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>v2</value>
                        </entry>
                    </mapValue>
                </value>
            </UnionOfMapResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                mapValue: { k1: "v1", k2: "v2" }
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfUnion @httpRequestTests([
    {
        id: "Ec2QueryUnionOfUnionSerialize"
        documentation: "Serializes union containing another union"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfUnion&Version=2020-01-08&Value.UnionValue.StringValue=nested"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                unionValue: { stringValue: "nested" }
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfUnion @httpResponseTests([
    {
        id: "Ec2QueryUnionOfUnionDeserialize"
        documentation: "Deserializes union containing another union"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfUnionResponse xmlns="https://example.com/">
                <value>
                    <unionValue>
                        <stringValue>nested</stringValue>
                    </unionValue>
                </value>
            </UnionOfUnionResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                unionValue: { stringValue: "nested" }
            }
        }
    }
])

apply smithy.protocoltests.corpus#ListOfStructs @httpRequestTests([
    {
        id: "Ec2QueryListOfStructsSerialize"
        documentation: "Serializes a list of structs"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ListOfStructs&Version=2020-01-08&Values.1.StringMember=foo&Values.1.IntegerMember=1&Values.1.BooleanMember=true&Values.2.StringMember=bar&Values.2.IntegerMember=2&Values.2.BooleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#ListOfStructs @httpResponseTests([
    {
        id: "Ec2QueryListOfStructsDeserialize"
        documentation: "Deserializes a list of structs"
        protocol: ec2Query
        code: 200
        body: """
            <ListOfStructsResponse xmlns="https://example.com/">
                <values>
                    <member>
                        <stringMember>foo</stringMember>
                        <integerMember>1</integerMember>
                        <booleanMember>true</booleanMember>
                    </member>
                    <member>
                        <stringMember>bar</stringMember>
                        <integerMember>2</integerMember>
                        <booleanMember>false</booleanMember>
                    </member>
                </values>
            </ListOfStructsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#ListOfMaps @httpResponseTests([
    {
        id: "Ec2QueryListOfMapsDeserialize"
        documentation: "Deserializes lists of maps for all scalar leaf types"
        protocol: ec2Query
        code: 200
        body: """
            <ListOfMapsResponse xmlns="https://example.com/">
                <booleans>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>true</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>false</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>false</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>true</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>true</value>
                        </entry>
                    </member>
                </booleans>
                <integers>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>1</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>2</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>3</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>4</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>5</value>
                        </entry>
                    </member>
                </integers>
                <strings>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>a</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>b</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>c</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>d</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>e</value>
                        </entry>
                    </member>
                </strings>
                <blobs>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>Zm9v</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>YmFy</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>YmF6</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>cXV4</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>cXV1eA==</value>
                        </entry>
                    </member>
                </blobs>
                <timestamps>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>2021-01-01T11:54:56Z</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>2021-01-02T11:54:56Z</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>2021-01-03T11:54:56Z</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>2021-01-04T11:54:56Z</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>2021-01-05T11:54:56Z</value>
                        </entry>
                    </member>
                </timestamps>
                <enums>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>Foo</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>Bar</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>Baz</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>Foo</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>Bar</value>
                        </entry>
                    </member>
                </enums>
                <intEnums>
                    <member>
                        <entry>
                            <key>k1</key>
                            <value>1</value>
                        </entry>
                        <entry>
                            <key>k2</key>
                            <value>2</value>
                        </entry>
                    </member>
                    <member>
                        <entry>
                            <key>k3</key>
                            <value>3</value>
                        </entry>
                        <entry>
                            <key>k4</key>
                            <value>1</value>
                        </entry>
                        <entry>
                            <key>k5</key>
                            <value>2</value>
                        </entry>
                    </member>
                </intEnums>
            </ListOfMapsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: [
                {
                    k1: true
                    k2: false
                }
                {
                    k3: false
                    k4: true
                    k5: true
                }
            ]
            integers: [
                {
                    k1: 1
                    k2: 2
                }
                {
                    k3: 3
                    k4: 4
                    k5: 5
                }
            ]
            strings: [
                {
                    k1: "a"
                    k2: "b"
                }
                {
                    k3: "c"
                    k4: "d"
                    k5: "e"
                }
            ]
            blobs: [
                {
                    k1: "foo"
                    k2: "bar"
                }
                {
                    k3: "baz"
                    k4: "qux"
                    k5: "quux"
                }
            ]
            timestamps: [
                {
                    k1: #timestamp "2021-01-01T11:54:56Z"
                    k2: #timestamp "2021-01-02T11:54:56Z"
                }
                {
                    k3: #timestamp "2021-01-03T11:54:56Z"
                    k4: #timestamp "2021-01-04T11:54:56Z"
                    k5: #timestamp "2021-01-05T11:54:56Z"
                }
            ]
            enums: [
                {
                    k1: "Foo"
                    k2: "Bar"
                }
                {
                    k3: "Baz"
                    k4: "Foo"
                    k5: "Bar"
                }
            ]
            intEnums: [
                {
                    k1: 1
                    k2: 2
                }
                {
                    k3: 3
                    k4: 1
                    k5: 2
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#ListOfLists @httpRequestTests([
    {
        id: "Ec2QueryListOfListsSerialize"
        documentation: "Serializes lists of lists for all scalar leaf types"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ListOfLists&Version=2020-01-08&Booleans.1.1=true&Booleans.1.2=false&Booleans.2.1=false&Booleans.2.2=true&Booleans.2.3=true&Integers.1.1=1&Integers.1.2=2&Integers.2.1=3&Integers.2.2=4&Integers.2.3=5&Strings.1.1=a&Strings.1.2=b&Strings.2.1=c&Strings.2.2=d&Strings.2.3=e&Blobs.1.1=Zm9v&Blobs.1.2=YmFy&Blobs.2.1=YmF6&Blobs.2.2=cXV4&Blobs.2.3=cXV1eA%3D%3D&Timestamps.1.1=2021-01-01T11%3A54%3A56Z&Timestamps.1.2=2021-01-02T11%3A54%3A56Z&Timestamps.2.1=2021-01-03T11%3A54%3A56Z&Timestamps.2.2=2021-01-04T11%3A54%3A56Z&Timestamps.2.3=2021-01-05T11%3A54%3A56Z&Enums.1.1=Foo&Enums.1.2=Bar&Enums.2.1=Baz&Enums.2.2=Foo&Enums.2.3=Bar&IntEnums.1.1=1&IntEnums.1.2=2&IntEnums.2.1=3&IntEnums.2.2=1&IntEnums.2.3=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: [
                [true, false]
                [false, true, true]
            ]
            integers: [
                [1, 2]
                [3, 4, 5]
            ]
            strings: [
                ["a", "b"]
                ["c", "d", "e"]
            ]
            blobs: [
                ["foo", "bar"]
                ["baz", "qux", "quux"]
            ]
            timestamps: [
                [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                [#timestamp "2021-01-03T11:54:56Z", #timestamp "2021-01-04T11:54:56Z", #timestamp "2021-01-05T11:54:56Z"]
            ]
            enums: [
                ["Foo", "Bar"]
                ["Baz", "Foo", "Bar"]
            ]
            intEnums: [
                [1, 2]
                [3, 1, 2]
            ]
        }
    }
])

apply smithy.protocoltests.corpus#ListOfLists @httpResponseTests([
    {
        id: "Ec2QueryListOfListsDeserialize"
        documentation: "Deserializes lists of lists for all scalar leaf types"
        protocol: ec2Query
        code: 200
        body: """
            <ListOfListsResponse xmlns="https://example.com/">
                <booleans>
                    <member>
                        <member>true</member>
                        <member>false</member>
                    </member>
                    <member>
                        <member>false</member>
                        <member>true</member>
                        <member>true</member>
                    </member>
                </booleans>
                <integers>
                    <member>
                        <member>1</member>
                        <member>2</member>
                    </member>
                    <member>
                        <member>3</member>
                        <member>4</member>
                        <member>5</member>
                    </member>
                </integers>
                <strings>
                    <member>
                        <member>a</member>
                        <member>b</member>
                    </member>
                    <member>
                        <member>c</member>
                        <member>d</member>
                        <member>e</member>
                    </member>
                </strings>
                <blobs>
                    <member>
                        <member>Zm9v</member>
                        <member>YmFy</member>
                    </member>
                    <member>
                        <member>YmF6</member>
                        <member>cXV4</member>
                        <member>cXV1eA==</member>
                    </member>
                </blobs>
                <timestamps>
                    <member>
                        <member>2021-01-01T11:54:56Z</member>
                        <member>2021-01-02T11:54:56Z</member>
                    </member>
                    <member>
                        <member>2021-01-03T11:54:56Z</member>
                        <member>2021-01-04T11:54:56Z</member>
                        <member>2021-01-05T11:54:56Z</member>
                    </member>
                </timestamps>
                <enums>
                    <member>
                        <member>Foo</member>
                        <member>Bar</member>
                    </member>
                    <member>
                        <member>Baz</member>
                        <member>Foo</member>
                        <member>Bar</member>
                    </member>
                </enums>
                <intEnums>
                    <member>
                        <member>1</member>
                        <member>2</member>
                    </member>
                    <member>
                        <member>3</member>
                        <member>1</member>
                        <member>2</member>
                    </member>
                </intEnums>
            </ListOfListsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: [
                [true, false]
                [false, true, true]
            ]
            integers: [
                [1, 2]
                [3, 4, 5]
            ]
            strings: [
                ["a", "b"]
                ["c", "d", "e"]
            ]
            blobs: [
                ["foo", "bar"]
                ["baz", "qux", "quux"]
            ]
            timestamps: [
                [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                [#timestamp "2021-01-03T11:54:56Z", #timestamp "2021-01-04T11:54:56Z", #timestamp "2021-01-05T11:54:56Z"]
            ]
            enums: [
                ["Foo", "Bar"]
                ["Baz", "Foo", "Bar"]
            ]
            intEnums: [
                [1, 2]
                [3, 1, 2]
            ]
        }
    }
])

apply smithy.protocoltests.corpus#ListOfUnions @httpRequestTests([
    {
        id: "Ec2QueryListOfUnionsSerialize"
        documentation: "Serializes a list of unions with different variants"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ListOfUnions&Version=2020-01-08&Values.1.StringValue=hello&Values.2.IntegerValue=42"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: [
                {
                    stringValue: "hello"
                }
                {
                    integerValue: 42
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#ListOfUnions @httpResponseTests([
    {
        id: "Ec2QueryListOfUnionsDeserialize"
        documentation: "Deserializes a list of unions with different variants"
        protocol: ec2Query
        code: 200
        body: """
            <ListOfUnionsResponse xmlns="https://example.com/">
                <values>
                    <member>
                        <stringValue>hello</stringValue>
                    </member>
                    <member>
                        <integerValue>42</integerValue>
                    </member>
                </values>
            </ListOfUnionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: [
                {
                    stringValue: "hello"
                }
                {
                    integerValue: 42
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#MapOfStructs @httpResponseTests([
    {
        id: "Ec2QueryMapOfStructsDeserialize"
        documentation: "Deserializes a map of structs"
        protocol: ec2Query
        code: 200
        body: """
            <MapOfStructsResponse xmlns="https://example.com/">
                <values>
                    <entry>
                        <key>first</key>
                        <value>
                            <stringMember>foo</stringMember>
                            <integerMember>1</integerMember>
                            <booleanMember>true</booleanMember>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <stringMember>bar</stringMember>
                            <integerMember>2</integerMember>
                            <booleanMember>false</booleanMember>
                        </value>
                    </entry>
                </values>
            </MapOfStructsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: {
                first: { stringMember: "foo", integerMember: 1, booleanMember: true }
                second: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply smithy.protocoltests.corpus#MapOfMaps @httpResponseTests([
    {
        id: "Ec2QueryMapOfMapsDeserialize"
        documentation: "Deserializes maps of maps for all scalar leaf types"
        protocol: ec2Query
        code: 200
        body: """
            <MapOfMapsResponse xmlns="https://example.com/">
                <booleans>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>true</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>false</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>false</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>true</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>true</value>
                            </entry>
                        </value>
                    </entry>
                </booleans>
                <integers>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>1</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>2</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>3</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>4</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>5</value>
                            </entry>
                        </value>
                    </entry>
                </integers>
                <strings>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>a</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>b</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>c</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>d</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>e</value>
                            </entry>
                        </value>
                    </entry>
                </strings>
                <blobs>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>Zm9v</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>YmFy</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>YmF6</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>cXV4</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>cXV1eA==</value>
                            </entry>
                        </value>
                    </entry>
                </blobs>
                <timestamps>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>2021-01-01T11:54:56Z</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>2021-01-02T11:54:56Z</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>2021-01-03T11:54:56Z</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>2021-01-04T11:54:56Z</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>2021-01-05T11:54:56Z</value>
                            </entry>
                        </value>
                    </entry>
                </timestamps>
                <enums>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>Foo</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>Bar</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>Baz</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>Foo</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>Bar</value>
                            </entry>
                        </value>
                    </entry>
                </enums>
                <intEnums>
                    <entry>
                        <key>first</key>
                        <value>
                            <entry>
                                <key>k1</key>
                                <value>1</value>
                            </entry>
                            <entry>
                                <key>k2</key>
                                <value>2</value>
                            </entry>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <entry>
                                <key>k3</key>
                                <value>3</value>
                            </entry>
                            <entry>
                                <key>k4</key>
                                <value>1</value>
                            </entry>
                            <entry>
                                <key>k5</key>
                                <value>2</value>
                            </entry>
                        </value>
                    </entry>
                </intEnums>
            </MapOfMapsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: {
                first: { k1: true, k2: false }
                second: { k3: false, k4: true, k5: true }
            }
            integers: {
                first: { k1: 1, k2: 2 }
                second: { k3: 3, k4: 4, k5: 5 }
            }
            strings: {
                first: { k1: "a", k2: "b" }
                second: { k3: "c", k4: "d", k5: "e" }
            }
            blobs: {
                first: { k1: "foo", k2: "bar" }
                second: { k3: "baz", k4: "qux", k5: "quux" }
            }
            timestamps: {
                first: { k1: #timestamp "2021-01-01T11:54:56Z", k2: #timestamp "2021-01-02T11:54:56Z" }
                second: { k3: #timestamp "2021-01-03T11:54:56Z", k4: #timestamp "2021-01-04T11:54:56Z", k5: #timestamp "2021-01-05T11:54:56Z" }
            }
            enums: {
                first: { k1: "Foo", k2: "Bar" }
                second: { k3: "Baz", k4: "Foo", k5: "Bar" }
            }
            intEnums: {
                first: { k1: 1, k2: 2 }
                second: { k3: 3, k4: 1, k5: 2 }
            }
        }
    }
])

apply smithy.protocoltests.corpus#MapOfLists @httpResponseTests([
    {
        id: "Ec2QueryMapOfListsDeserialize"
        documentation: "Deserializes maps of lists for all scalar leaf types"
        protocol: ec2Query
        code: 200
        body: """
            <MapOfListsResponse xmlns="https://example.com/">
                <booleans>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>true</member>
                            <member>false</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>false</member>
                            <member>true</member>
                            <member>true</member>
                        </value>
                    </entry>
                </booleans>
                <integers>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>1</member>
                            <member>2</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>3</member>
                            <member>4</member>
                            <member>5</member>
                        </value>
                    </entry>
                </integers>
                <strings>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>a</member>
                            <member>b</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>c</member>
                            <member>d</member>
                            <member>e</member>
                        </value>
                    </entry>
                </strings>
                <blobs>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>Zm9v</member>
                            <member>YmFy</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>YmF6</member>
                            <member>cXV4</member>
                            <member>cXV1eA==</member>
                        </value>
                    </entry>
                </blobs>
                <timestamps>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>2021-01-01T11:54:56Z</member>
                            <member>2021-01-02T11:54:56Z</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>2021-01-03T11:54:56Z</member>
                            <member>2021-01-04T11:54:56Z</member>
                            <member>2021-01-05T11:54:56Z</member>
                        </value>
                    </entry>
                </timestamps>
                <enums>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>Foo</member>
                            <member>Bar</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>Baz</member>
                            <member>Foo</member>
                            <member>Bar</member>
                        </value>
                    </entry>
                </enums>
                <intEnums>
                    <entry>
                        <key>first</key>
                        <value>
                            <member>1</member>
                            <member>2</member>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <member>3</member>
                            <member>1</member>
                            <member>2</member>
                        </value>
                    </entry>
                </intEnums>
            </MapOfListsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: {
                first: [true, false]
                second: [false, true, true]
            }
            integers: {
                first: [1, 2]
                second: [3, 4, 5]
            }
            strings: {
                first: ["a", "b"]
                second: ["c", "d", "e"]
            }
            blobs: {
                first: ["foo", "bar"]
                second: ["baz", "qux", "quux"]
            }
            timestamps: {
                first: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                second: [#timestamp "2021-01-03T11:54:56Z", #timestamp "2021-01-04T11:54:56Z", #timestamp "2021-01-05T11:54:56Z"]
            }
            enums: {
                first: ["Foo", "Bar"]
                second: ["Baz", "Foo", "Bar"]
            }
            intEnums: {
                first: [1, 2]
                second: [3, 1, 2]
            }
        }
    }
])

apply smithy.protocoltests.corpus#MapOfUnions @httpResponseTests([
    {
        id: "Ec2QueryMapOfUnionsDeserialize"
        documentation: "Deserializes a map of unions with different variants"
        protocol: ec2Query
        code: 200
        body: """
            <MapOfUnionsResponse xmlns="https://example.com/">
                <values>
                    <entry>
                        <key>first</key>
                        <value>
                            <stringValue>hello</stringValue>
                        </value>
                    </entry>
                    <entry>
                        <key>second</key>
                        <value>
                            <integerValue>42</integerValue>
                        </value>
                    </entry>
                </values>
            </MapOfUnionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: {
                first: { stringValue: "hello" }
                second: { integerValue: 42 }
            }
        }
    }
])

apply smithy.protocoltests.corpus#RecursiveStruct @httpRequestTests([
    {
        id: "Ec2QueryRecursiveStructTwoLevelsDeep"
        documentation: "Serializes recursive struct two levels deep via recursiveMember"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=RecursiveStruct&Version=2020-01-08&Value.StringMember=level1&Value.RecursiveMember.StringMember=level2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                stringMember: "level1"
                recursiveMember: { stringMember: "level2" }
            }
        }
    }
    {
        id: "Ec2QueryRecursiveStructViaList"
        documentation: "Serializes recursive struct via list"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=RecursiveStruct&Version=2020-01-08&Value.RecursiveList.1.StringMember=inList1&Value.RecursiveList.2.StringMember=inList2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                recursiveList: [
                    {
                        stringMember: "inList1"
                    }
                    {
                        stringMember: "inList2"
                    }
                ]
            }
        }
    }
])

apply smithy.protocoltests.corpus#RecursiveStruct @httpResponseTests([
    {
        id: "Ec2QueryRecursiveStructTwoLevelsDeepDeserialize"
        documentation: "Deserializes recursive struct two levels deep via recursiveMember"
        protocol: ec2Query
        code: 200
        body: """
            <RecursiveStructResponse xmlns="https://example.com/">
                <value>
                    <stringMember>level1</stringMember>
                    <recursiveMember>
                        <stringMember>level2</stringMember>
                    </recursiveMember>
                </value>
            </RecursiveStructResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                stringMember: "level1"
                recursiveMember: { stringMember: "level2" }
            }
        }
    }
    {
        id: "Ec2QueryRecursiveStructViaListDeserialize"
        documentation: "Deserializes recursive struct via list"
        protocol: ec2Query
        code: 200
        body: """
            <RecursiveStructResponse xmlns="https://example.com/">
                <value>
                    <recursiveList>
                        <member>
                            <stringMember>inList1</stringMember>
                        </member>
                        <member>
                            <stringMember>inList2</stringMember>
                        </member>
                    </recursiveList>
                </value>
            </RecursiveStructResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                recursiveList: [
                    {
                        stringMember: "inList1"
                    }
                    {
                        stringMember: "inList2"
                    }
                ]
            }
        }
    }
    {
        id: "Ec2QueryRecursiveStructViaMapDeserialize"
        documentation: "Deserializes recursive struct via map"
        protocol: ec2Query
        code: 200
        body: """
            <RecursiveStructResponse xmlns="https://example.com/">
                <value>
                    <recursiveMap>
                        <entry>
                            <key>key1</key>
                            <value>
                                <stringMember>inMap1</stringMember>
                            </value>
                        </entry>
                        <entry>
                            <key>key2</key>
                            <value>
                                <stringMember>inMap2</stringMember>
                            </value>
                        </entry>
                    </recursiveMap>
                </value>
            </RecursiveStructResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                recursiveMap: {
                    key1: { stringMember: "inMap1" }
                    key2: { stringMember: "inMap2" }
                }
            }
        }
    }
])

apply smithy.protocoltests.corpus#RecursiveUnion @httpRequestTests([
    {
        id: "Ec2QueryRecursiveUnionDirectRecursion"
        documentation: "Serializes recursive union two levels deep"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=RecursiveUnion&Version=2020-01-08&Value.RecursiveValue.StringValue=nested"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                recursiveValue: { stringValue: "nested" }
            }
        }
    }
    {
        id: "Ec2QueryRecursiveUnionThroughStruct"
        documentation: "Serializes recursive union through struct"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=RecursiveUnion&Version=2020-01-08&Value.StructValue.Value.StringValue=deep"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                structValue: {
                    value: { stringValue: "deep" }
                }
            }
        }
    }
])

apply smithy.protocoltests.corpus#RecursiveUnion @httpResponseTests([
    {
        id: "Ec2QueryRecursiveUnionDirectRecursionDeserialize"
        documentation: "Deserializes recursive union two levels deep"
        protocol: ec2Query
        code: 200
        body: """
            <RecursiveUnionResponse xmlns="https://example.com/">
                <value>
                    <recursiveValue>
                        <stringValue>nested</stringValue>
                    </recursiveValue>
                </value>
            </RecursiveUnionResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                recursiveValue: { stringValue: "nested" }
            }
        }
    }
    {
        id: "Ec2QueryRecursiveUnionThroughStructDeserialize"
        documentation: "Deserializes recursive union through struct"
        protocol: ec2Query
        code: 200
        body: """
            <RecursiveUnionResponse xmlns="https://example.com/">
                <value>
                    <structValue>
                        <value>
                            <stringValue>deep</stringValue>
                        </value>
                    </structValue>
                </value>
            </RecursiveUnionResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                structValue: {
                    value: { stringValue: "deep" }
                }
            }
        }
    }
])

apply smithy.protocoltests.corpus#EmptyInputOutput @httpRequestTests([
    {
        id: "Ec2QueryEmptyInputOutputSerialize"
        documentation: "Serializes empty input as no member keys"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=EmptyInputOutput&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["Transfer-Encoding"]
        params: {}
    }
])

apply smithy.protocoltests.corpus#EmptyInputOutput @httpResponseTests([
    {
        id: "Ec2QueryEmptyInputOutputDeserialize"
        documentation: "Deserializes an empty result element"
        protocol: ec2Query
        code: 200
        body: "<EmptyInputOutputResponse xmlns=\"https://example.com/\"/>"
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
    }
    {
        id: "Ec2QueryEmptyInputOutputDeserializeEmptyBody"
        tags: ["absent-response-body"]
        documentation: "Deserializes an empty body as valid empty output"
        protocol: ec2Query
        code: 200
        body: ""
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {}
    }
])

apply smithy.protocoltests.corpus#NoInputOutput @httpRequestTests([
    {
        id: "Ec2QueryNoInputOutputSerialize"
        documentation: """
            Sends only the Action and Version for an operation whose input targets the Unit shape"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NoInputOutput&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {}
    }
])

apply smithy.protocoltests.corpus#NoInputOutput @httpResponseTests([
    {
        id: "Ec2QueryNoInputOutputDeserialize"
        documentation: """
            Accepts a response that holds no members for an operation whose output targets the Unit shape"""
        protocol: ec2Query
        code: 200
        body: "<NoInputOutputResponse xmlns=\"https://example.com/\"/>"
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
    }
])

apply smithy.protocoltests.corpus#SimpleError @httpResponseTests([
    {
        id: "Ec2QuerySimpleErrorDeserialize"
        documentation: "Deserializes a simple client error, resolved from the Code element"
        protocol: ec2Query
        code: 400
        body: """
            <Response>
                <Errors>
                    <Error>
                        <Code>SimpleError</Code>
                        <message>oops</message>
                    </Error>
                </Errors>
                <RequestID>foo-id</RequestID>
            </Response>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { message: "oops" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "SimpleError" }
    }
])

apply smithy.protocoltests.corpus#ComplexError @httpResponseTests([
    {
        id: "Ec2QueryComplexErrorDeserialize"
        documentation: "Deserializes a complex server error with a nested structure, resolved from the Code element"
        protocol: ec2Query
        code: 500
        body: """
            <Response>
                <Errors>
                    <Error>
                        <Code>ComplexError</Code>
                        <message>something went wrong</message>
                        <code>42</code>
                        <nested>
                            <stringMember>nestedValue</stringMember>
                            <integerMember>99</integerMember>
                        </nested>
                    </Error>
                </Errors>
                <RequestID>foo-id</RequestID>
            </Response>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            message: "something went wrong"
            code: 42
            nested: { stringMember: "nestedValue", integerMember: 99 }
        }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "ComplexError" }
    }
])
