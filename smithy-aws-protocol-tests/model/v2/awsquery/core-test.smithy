$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#awsQuery
use aws.protocoltests.config#ErrorCodeParams
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "AwsQueryScalarMembersSerializeBoolean"
        documentation: "Serializes a boolean"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&booleanMember=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { booleanMember: true }
    }
    {
        id: "AwsQueryScalarMembersSerializeBooleanZero"
        documentation: "Serializes a boolean whose value is false"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&booleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { booleanMember: false }
    }
    {
        id: "AwsQueryScalarMembersSerializeByte"
        documentation: "Serializes a byte"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&byteMember=5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { byteMember: 5 }
    }
    {
        id: "AwsQueryScalarMembersSerializeByteZero"
        documentation: "Serializes a byte whose value is zero"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&byteMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { byteMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersSerializeShort"
        documentation: "Serializes a short"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&shortMember=256"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { shortMember: 256 }
    }
    {
        id: "AwsQueryScalarMembersSerializeShortZero"
        documentation: "Serializes a short whose value is zero"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&shortMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { shortMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersSerializeInteger"
        documentation: "Serializes a integer"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&integerMember=1234"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { integerMember: 1234 }
    }
    {
        id: "AwsQueryScalarMembersSerializeIntegerZero"
        documentation: "Serializes a integer whose value is zero"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&integerMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { integerMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersSerializeLong"
        documentation: "Serializes a long"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&longMember=999999999999"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { longMember: 999999999999 }
    }
    {
        id: "AwsQueryScalarMembersSerializeLongZero"
        documentation: "Serializes a long whose value is zero"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&longMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { longMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersSerializeFloat"
        documentation: "Serializes a float"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&floatMember=1.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: 1.5 }
    }
    {
        id: "AwsQueryScalarMembersSerializeFloatZero"
        documentation: "Serializes a float whose value is zero"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&floatMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersSerializeDouble"
        documentation: "Serializes a double"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&doubleMember=2.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: 2.5 }
    }
    {
        id: "AwsQueryScalarMembersSerializeDoubleZero"
        documentation: "Serializes a double whose value is zero"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&doubleMember=0"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersSerializeBigInteger"
        tags: ["arbitrary-precision"]
        documentation: "Serializes a bigInteger as a decimal number"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&bigIntegerMember=12345"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { bigIntegerMember: 12345 }
    }
    {
        id: "AwsQueryScalarMembersSerializeBigDecimal"
        tags: ["arbitrary-precision"]
        documentation: "Serializes a bigDecimal as a decimal number"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&bigDecimalMember=123.456"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { bigDecimalMember: 123.456 }
    }
    {
        id: "AwsQueryScalarMembersSerializeString"
        documentation: "Serializes a string"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringMember=hello"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "hello" }
    }
    {
        id: "AwsQueryScalarMembersSerializeStringZero"
        documentation: "Serializes a string whose value is an empty string"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringMember="
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "" }
    }
    {
        id: "AwsQueryScalarMembersSerializeBlob"
        documentation: "Serializes a blob as a base64 string"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&blobMember=Zm9v"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "foo" }
    }
    {
        id: "AwsQueryScalarMembersSerializeBlobZero"
        documentation: "Serializes a blob whose value is an empty blob"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&blobMember="
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "" }
    }
    {
        id: "AwsQueryScalarMembersSerializeDateTime"
        documentation: "Serializes a timestamp with a date-time format as a date-time string"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&dateTimeMember=2021-01-01T12%3A34%3A56Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
    }
    {
        id: "AwsQueryScalarMembersSerializeEpochSeconds"
        documentation: "Serializes a timestamp with an epoch-seconds format as epoch seconds"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&epochSecondsMember=1612325106"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { epochSecondsMember: #timestamp "2021-02-03T04:05:06Z" }
    }
    {
        id: "AwsQueryScalarMembersSerializeHttpDate"
        documentation: "Serializes a timestamp with a http-date format as a http-date string"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&httpDateMember=Thu%2C%2004%20Mar%202021%2005%3A06%3A07%20GMT"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { httpDateMember: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "AwsQueryScalarMembersSerializeStringEnum"
        documentation: "Serializes a string enum"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringEnum=Foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringEnum: "Foo" }
    }
    {
        id: "AwsQueryScalarMembersSerializeIntEnum"
        documentation: "Serializes a intEnum"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&intEnum=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { intEnum: 1 }
    }
    {
        id: "AwsQueryScalarMembersSerializeFloatNaN"
        tags: ["non-finite-floats"]
        documentation: "Serializes a NaN float as the string NaN"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&floatMember=NaN"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: "NaN" }
    }
    {
        id: "AwsQueryScalarMembersSerializeFloatInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a Infinity float as the string Infinity"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&floatMember=Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: "Infinity" }
    }
    {
        id: "AwsQueryScalarMembersSerializeFloatNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a -Infinity float as the string -Infinity"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&floatMember=-Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { floatMember: "-Infinity" }
    }
    {
        id: "AwsQueryScalarMembersSerializeDoubleNaN"
        tags: ["non-finite-floats"]
        documentation: "Serializes a NaN double as the string NaN"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&doubleMember=NaN"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: "NaN" }
    }
    {
        id: "AwsQueryScalarMembersSerializeDoubleInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a Infinity double as the string Infinity"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&doubleMember=Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: "Infinity" }
    }
    {
        id: "AwsQueryScalarMembersSerializeDoubleNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a -Infinity double as the string -Infinity"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&doubleMember=-Infinity"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { doubleMember: "-Infinity" }
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersDeserializeBoolean"
        documentation: "Deserializes a boolean"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <booleanMember>true</booleanMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { booleanMember: true }
    }
    {
        id: "AwsQueryScalarMembersDeserializeBooleanZero"
        documentation: "Deserializes a boolean whose value is false"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <booleanMember>false</booleanMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { booleanMember: false }
    }
    {
        id: "AwsQueryScalarMembersDeserializeByte"
        documentation: "Deserializes a byte"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <byteMember>5</byteMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { byteMember: 5 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeByteZero"
        documentation: "Deserializes a byte whose value is zero"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <byteMember>0</byteMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { byteMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeShort"
        documentation: "Deserializes a short"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <shortMember>256</shortMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { shortMember: 256 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeShortZero"
        documentation: "Deserializes a short whose value is zero"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <shortMember>0</shortMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { shortMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeInteger"
        documentation: "Deserializes a integer"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <integerMember>1234</integerMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { integerMember: 1234 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeIntegerZero"
        documentation: "Deserializes a integer whose value is zero"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <integerMember>0</integerMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { integerMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeLong"
        documentation: "Deserializes a long"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <longMember>999999999999</longMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { longMember: 999999999999 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeLongZero"
        documentation: "Deserializes a long whose value is zero"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <longMember>0</longMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { longMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeFloat"
        documentation: "Deserializes a float"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <floatMember>1.5</floatMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: 1.5 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeFloatZero"
        documentation: "Deserializes a float whose value is zero"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <floatMember>0</floatMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeDouble"
        documentation: "Deserializes a double"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <doubleMember>2.5</doubleMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: 2.5 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeDoubleZero"
        documentation: "Deserializes a double whose value is zero"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <doubleMember>0</doubleMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: 0 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeBigInteger"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes a bigInteger from a decimal number"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <bigIntegerMember>12345</bigIntegerMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { bigIntegerMember: 12345 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeBigDecimal"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes a bigDecimal from a decimal number"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <bigDecimalMember>123.456</bigDecimalMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { bigDecimalMember: 123.456 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeString"
        documentation: "Deserializes a string"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>hello</stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "hello" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeStringZero"
        documentation: "Deserializes a string whose value is an empty string"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember></stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeBlob"
        documentation: "Deserializes a blob from a base64 string"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <blobMember>Zm9v</blobMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "foo" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeBlobZero"
        documentation: "Deserializes a blob whose value is an empty blob"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <blobMember></blobMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeDateTime"
        documentation: "Deserializes a timestamp with a date-time format from a date-time string"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <dateTimeMember>2021-01-01T12:34:56Z</dateTimeMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeEpochSeconds"
        documentation: "Deserializes a timestamp with an epoch-seconds format from epoch seconds"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <epochSecondsMember>1612325106</epochSecondsMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { epochSecondsMember: #timestamp "2021-02-03T04:05:06Z" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeHttpDate"
        documentation: "Deserializes a timestamp with a http-date format from a http-date string"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <httpDateMember>Thu, 04 Mar 2021 05:06:07 GMT</httpDateMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { httpDateMember: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeStringEnum"
        documentation: "Deserializes a string enum"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringEnum>Foo</stringEnum>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringEnum: "Foo" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeIntEnum"
        documentation: "Deserializes a intEnum"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <intEnum>1</intEnum>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { intEnum: 1 }
    }
    {
        id: "AwsQueryScalarMembersDeserializeFloatNaN"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a NaN float from the string NaN"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <floatMember>NaN</floatMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: "NaN" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeFloatInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a Infinity float from the string Infinity"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <floatMember>Infinity</floatMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: "Infinity" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeFloatNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a -Infinity float from the string -Infinity"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <floatMember>-Infinity</floatMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { floatMember: "-Infinity" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeDoubleNaN"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a NaN double from the string NaN"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <doubleMember>NaN</doubleMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: "NaN" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeDoubleInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a Infinity double from the string Infinity"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <doubleMember>Infinity</doubleMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: "Infinity" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeDoubleNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a -Infinity double from the string -Infinity"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <doubleMember>-Infinity</doubleMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { doubleMember: "-Infinity" }
    }
    {
        id: "AwsQueryScalarMembersDeserializeIgnoresUnknownFields"
        tags: ["unknown-fields"]
        documentation: "Client ignores unrecognized elements in the response"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>hello</stringMember>
                    <unknownField>ignored</unknownField>
                    <anotherUnknown>42</anotherUnknown>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryListOfScalarsPopulated"
        documentation: "Serializes all scalar list types"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ListOfScalars&Version=2020-01-08&booleans.member.1=true&booleans.member.2=false&bytes.member.1=5&bytes.member.2=6&shorts.member.1=256&shorts.member.2=257&integers.member.1=1&integers.member.2=2&integers.member.3=3&longs.member.1=999999999999&longs.member.2=999999999998&floats.member.1=1.5&floats.member.2=2.5&doubles.member.1=3.5&doubles.member.2=4.5&strings.member.1=foo&strings.member.2=bar&blobs.member.1=Zm9v&blobs.member.2=YmFy&timestamps.member.1=2021-01-01T00%3A00%3A00Z&timestamps.member.2=2021-01-02T00%3A00%3A00Z&enums.member.1=Foo&enums.member.2=Bar&intEnums.member.1=1&intEnums.member.2=2"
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
        id: "AwsQueryListOfScalarsEmpty"
        tags: ["empty"]
        documentation: "Serializes empty lists as keys with an empty value"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ListOfScalars&Version=2020-01-08&booleans=&bytes=&shorts=&integers=&longs=&floats=&doubles=&strings=&blobs=&timestamps=&enums=&intEnums="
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
    }
])

apply smithy.protocoltests.corpus#ListOfScalars @httpResponseTests([
    {
        id: "AwsQueryListOfScalarsPopulatedResponse"
        documentation: "Deserializes all scalar list types"
        protocol: awsQuery
        code: 200
        body: """
            <ListOfScalarsResponse xmlns="https://example.com/">
                <ListOfScalarsResult>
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
                </ListOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryListOfScalarsEmptyResponse"
        tags: ["empty"]
        documentation: "Deserializes empty lists"
        protocol: awsQuery
        code: 200
        body: """
            <ListOfScalarsResponse xmlns="https://example.com/">
                <ListOfScalarsResult>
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
                </ListOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#MapOfScalars @httpRequestTests([
    {
        id: "AwsQueryMapOfScalarsPopulated"
        documentation: "Serializes all scalar map types"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=MapOfScalars&Version=2020-01-08&booleans.entry.1.key=a&booleans.entry.1.value=true&booleans.entry.2.key=b&booleans.entry.2.value=false&bytes.entry.1.key=a&bytes.entry.1.value=5&bytes.entry.2.key=b&bytes.entry.2.value=6&shorts.entry.1.key=a&shorts.entry.1.value=256&shorts.entry.2.key=b&shorts.entry.2.value=257&integers.entry.1.key=a&integers.entry.1.value=1&integers.entry.2.key=b&integers.entry.2.value=2&longs.entry.1.key=a&longs.entry.1.value=999999999999&longs.entry.2.key=b&longs.entry.2.value=999999999998&floats.entry.1.key=a&floats.entry.1.value=1.5&floats.entry.2.key=b&floats.entry.2.value=2.5&doubles.entry.1.key=a&doubles.entry.1.value=3.5&doubles.entry.2.key=b&doubles.entry.2.value=4.5&strings.entry.1.key=a&strings.entry.1.value=foo&strings.entry.2.key=b&strings.entry.2.value=bar&blobs.entry.1.key=a&blobs.entry.1.value=Zm9v&blobs.entry.2.key=b&blobs.entry.2.value=YmFy&timestamps.entry.1.key=a&timestamps.entry.1.value=2021-01-01T00%3A00%3A00Z&timestamps.entry.2.key=b&timestamps.entry.2.value=2021-01-02T00%3A00%3A00Z&enums.entry.1.key=a&enums.entry.1.value=Foo&enums.entry.2.key=b&enums.entry.2.value=Bar&intEnums.entry.1.key=a&intEnums.entry.1.value=1&intEnums.entry.2.key=b&intEnums.entry.2.value=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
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
        id: "AwsQueryMapOfScalarsEmpty"
        tags: ["empty"]
        documentation: "Does not serialize empty maps"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=MapOfScalars&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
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
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#MapOfScalars @httpResponseTests([
    {
        id: "AwsQueryMapOfScalarsPopulatedResponse"
        documentation: "Deserializes all scalar map types"
        protocol: awsQuery
        code: 200
        body: """
            <MapOfScalarsResponse xmlns="https://example.com/">
                <MapOfScalarsResult>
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
                </MapOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryMapOfScalarsEmptyResponse"
        tags: ["empty"]
        documentation: "Deserializes empty maps"
        protocol: awsQuery
        code: 200
        body: """
            <MapOfScalarsResponse xmlns="https://example.com/">
                <MapOfScalarsResult>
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
                </MapOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryStructOfScalarsPopulated"
        documentation: "Serializes a fully populated nested struct"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=StructOfScalars&Version=2020-01-08&value.booleanMember=true&value.byteMember=5&value.shortMember=256&value.integerMember=1234&value.longMember=999999999999&value.floatMember=1.5&value.doubleMember=2.5&value.stringMember=hello&value.blobMember=Zm9v&value.dateTimeMember=2021-01-01T12%3A34%3A56Z&value.epochSecondsMember=1612325106&value.httpDateMember=Thu%2C%2004%20Mar%202021%2005%3A06%3A07%20GMT&value.stringEnum=Foo&value.intEnum=1"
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
        id: "AwsQueryStructOfScalarsPopulatedResponse"
        documentation: "Deserializes a fully populated nested struct"
        protocol: awsQuery
        code: 200
        body: """
            <StructOfScalarsResponse xmlns="https://example.com/">
                <StructOfScalarsResult>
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
                </StructOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryStructOfScalarsAllMembersUnset"
        tags: ["empty"]
        documentation: """
            Serializes a nested struct whose members are all unset as no keys"""
        protocol: awsQuery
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
        id: "AwsQueryStructOfScalarsEmptyStruct"
        tags: ["empty"]
        documentation: """
            Serializes a member that targets a structure with no members as no keys"""
        protocol: awsQuery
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
        id: "AwsQueryStructOfScalarsAllMembersUnsetResponse"
        tags: ["empty"]
        documentation: "Deserializes a nested struct whose members are all absent"
        protocol: awsQuery
        code: 200
        body: """
            <StructOfScalarsResponse xmlns="https://example.com/">
                <StructOfScalarsResult>
                    <value/>
                </StructOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </StructOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {}
        }
    }
    {
        id: "AwsQueryStructOfScalarsEmptyStructResponse"
        tags: ["empty"]
        documentation: "Deserializes a member that targets a structure with no members"
        protocol: awsQuery
        code: 200
        body: """
            <StructOfScalarsResponse xmlns="https://example.com/">
                <StructOfScalarsResult>
                    <emptyValue/>
                </StructOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryUnionOfScalarsStringSerialize"
        documentation: "Serializes union string variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.stringValue=hello"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { stringValue: "hello" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsBooleanSerialize"
        documentation: "Serializes union boolean variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.booleanValue=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { booleanValue: true }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsByteSerialize"
        documentation: "Serializes union byte variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.byteValue=9"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { byteValue: 9 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsShortSerialize"
        documentation: "Serializes union short variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.shortValue=512"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { shortValue: 512 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsIntegerSerialize"
        documentation: "Serializes union integer variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.integerValue=42"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { integerValue: 42 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsLongSerialize"
        documentation: "Serializes union long variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.longValue=999999999999"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { longValue: 999999999999 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsFloatSerialize"
        documentation: "Serializes union float variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.floatValue=1.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { floatValue: 1.5 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsDoubleSerialize"
        documentation: "Serializes union double variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.doubleValue=2.5"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsBlobSerialize"
        documentation: "Serializes union blob variant (base64 on wire)"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.blobValue=Zm9v"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { blobValue: "foo" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsTimestampSerialize"
        documentation: "Serializes union timestamp variant (date-time on wire)"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.timestampValue=2021-01-01T00%3A00%3A00Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { timestampValue: #timestamp "2021-01-01T00:00:00Z" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsEnumSerialize"
        documentation: "Serializes union enum variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.enumValue=Foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { enumValue: "Foo" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsIntEnumSerialize"
        documentation: "Serializes union intEnum variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.intEnumValue=1"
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
        id: "AwsQueryUnionOfScalarsStringDeserialize"
        documentation: "Deserializes union string variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <stringValue>hello</stringValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { stringValue: "hello" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsBooleanDeserialize"
        documentation: "Deserializes union boolean variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <booleanValue>true</booleanValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { booleanValue: true }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsByteDeserialize"
        documentation: "Deserializes union byte variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <byteValue>9</byteValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { byteValue: 9 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsShortDeserialize"
        documentation: "Deserializes union short variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <shortValue>512</shortValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { shortValue: 512 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsIntegerDeserialize"
        documentation: "Deserializes union integer variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <integerValue>42</integerValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { integerValue: 42 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsLongDeserialize"
        documentation: "Deserializes union long variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <longValue>999999999999</longValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { longValue: 999999999999 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsFloatDeserialize"
        documentation: "Deserializes union float variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <floatValue>1.5</floatValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { floatValue: 1.5 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsDoubleDeserialize"
        documentation: "Deserializes union double variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <doubleValue>2.5</doubleValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsBlobDeserialize"
        documentation: "Deserializes union blob variant (base64 on wire)"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <blobValue>Zm9v</blobValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { blobValue: "foo" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsTimestampDeserialize"
        documentation: "Deserializes union timestamp variant (date-time on wire)"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <timestampValue>2021-01-01T00:00:00Z</timestampValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { timestampValue: #timestamp "2021-01-01T00:00:00Z" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsEnumDeserialize"
        documentation: "Deserializes union enum variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <enumValue>Foo</enumValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { enumValue: "Foo" }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsIntEnumDeserialize"
        documentation: "Deserializes union intEnum variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <intEnumValue>1</intEnumValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryUnionOfStructSerialize"
        documentation: "Serializes union struct variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfStruct&Version=2020-01-08&value.structValue.stringMember=hello&value.structValue.integerMember=42&value.structValue.booleanMember=true"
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
        id: "AwsQueryUnionOfStructDeserialize"
        documentation: "Deserializes union struct variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfStructResponse xmlns="https://example.com/">
                <UnionOfStructResult>
                    <value>
                        <structValue>
                            <stringMember>hello</stringMember>
                            <integerMember>42</integerMember>
                            <booleanMember>true</booleanMember>
                        </structValue>
                    </value>
                </UnionOfStructResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryUnionOfListSerialize"
        documentation: "Serializes union list variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfList&Version=2020-01-08&value.listValue.member.1=a&value.listValue.member.2=b&value.listValue.member.3=c"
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
        id: "AwsQueryUnionOfListDeserialize"
        documentation: "Deserializes union list variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfListResponse xmlns="https://example.com/">
                <UnionOfListResult>
                    <value>
                        <listValue>
                            <member>a</member>
                            <member>b</member>
                            <member>c</member>
                        </listValue>
                    </value>
                </UnionOfListResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#UnionOfMap @httpRequestTests([
    {
        id: "AwsQueryUnionOfMapSerialize"
        documentation: "Serializes union map variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfMap&Version=2020-01-08&value.mapValue.entry.1.key=k1&value.mapValue.entry.1.value=v1&value.mapValue.entry.2.key=k2&value.mapValue.entry.2.value=v2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                mapValue: { k1: "v1", k2: "v2" }
            }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfMap @httpResponseTests([
    {
        id: "AwsQueryUnionOfMapDeserialize"
        documentation: "Deserializes union map variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfMapResponse xmlns="https://example.com/">
                <UnionOfMapResult>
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
                </UnionOfMapResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryUnionOfUnionSerialize"
        documentation: "Serializes union containing another union"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfUnion&Version=2020-01-08&value.unionValue.stringValue=nested"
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
        id: "AwsQueryUnionOfUnionDeserialize"
        documentation: "Deserializes union containing another union"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfUnionResponse xmlns="https://example.com/">
                <UnionOfUnionResult>
                    <value>
                        <unionValue>
                            <stringValue>nested</stringValue>
                        </unionValue>
                    </value>
                </UnionOfUnionResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryListOfStructsSerialize"
        documentation: "Serializes a list of structs"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ListOfStructs&Version=2020-01-08&values.member.1.stringMember=foo&values.member.1.integerMember=1&values.member.1.booleanMember=true&values.member.2.stringMember=bar&values.member.2.integerMember=2&values.member.2.booleanMember=false"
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
        id: "AwsQueryListOfStructsDeserialize"
        documentation: "Deserializes a list of structs"
        protocol: awsQuery
        code: 200
        body: """
            <ListOfStructsResponse xmlns="https://example.com/">
                <ListOfStructsResult>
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
                </ListOfStructsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#ListOfMaps @httpRequestTests([
    {
        id: "AwsQueryListOfMapsSerialize"
        documentation: "Serializes lists of maps for all scalar leaf types"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ListOfMaps&Version=2020-01-08&booleans.member.1.entry.1.key=k1&booleans.member.1.entry.1.value=true&booleans.member.1.entry.2.key=k2&booleans.member.1.entry.2.value=false&booleans.member.2.entry.1.key=k3&booleans.member.2.entry.1.value=false&booleans.member.2.entry.2.key=k4&booleans.member.2.entry.2.value=true&booleans.member.2.entry.3.key=k5&booleans.member.2.entry.3.value=true&integers.member.1.entry.1.key=k1&integers.member.1.entry.1.value=1&integers.member.1.entry.2.key=k2&integers.member.1.entry.2.value=2&integers.member.2.entry.1.key=k3&integers.member.2.entry.1.value=3&integers.member.2.entry.2.key=k4&integers.member.2.entry.2.value=4&integers.member.2.entry.3.key=k5&integers.member.2.entry.3.value=5&strings.member.1.entry.1.key=k1&strings.member.1.entry.1.value=a&strings.member.1.entry.2.key=k2&strings.member.1.entry.2.value=b&strings.member.2.entry.1.key=k3&strings.member.2.entry.1.value=c&strings.member.2.entry.2.key=k4&strings.member.2.entry.2.value=d&strings.member.2.entry.3.key=k5&strings.member.2.entry.3.value=e&blobs.member.1.entry.1.key=k1&blobs.member.1.entry.1.value=Zm9v&blobs.member.1.entry.2.key=k2&blobs.member.1.entry.2.value=YmFy&blobs.member.2.entry.1.key=k3&blobs.member.2.entry.1.value=YmF6&blobs.member.2.entry.2.key=k4&blobs.member.2.entry.2.value=cXV4&blobs.member.2.entry.3.key=k5&blobs.member.2.entry.3.value=cXV1eA%3D%3D&timestamps.member.1.entry.1.key=k1&timestamps.member.1.entry.1.value=2021-01-01T11%3A54%3A56Z&timestamps.member.1.entry.2.key=k2&timestamps.member.1.entry.2.value=2021-01-02T11%3A54%3A56Z&timestamps.member.2.entry.1.key=k3&timestamps.member.2.entry.1.value=2021-01-03T11%3A54%3A56Z&timestamps.member.2.entry.2.key=k4&timestamps.member.2.entry.2.value=2021-01-04T11%3A54%3A56Z&timestamps.member.2.entry.3.key=k5&timestamps.member.2.entry.3.value=2021-01-05T11%3A54%3A56Z&enums.member.1.entry.1.key=k1&enums.member.1.entry.1.value=Foo&enums.member.1.entry.2.key=k2&enums.member.1.entry.2.value=Bar&enums.member.2.entry.1.key=k3&enums.member.2.entry.1.value=Baz&enums.member.2.entry.2.key=k4&enums.member.2.entry.2.value=Foo&enums.member.2.entry.3.key=k5&enums.member.2.entry.3.value=Bar&intEnums.member.1.entry.1.key=k1&intEnums.member.1.entry.1.value=1&intEnums.member.1.entry.2.key=k2&intEnums.member.1.entry.2.value=2&intEnums.member.2.entry.1.key=k3&intEnums.member.2.entry.1.value=3&intEnums.member.2.entry.2.key=k4&intEnums.member.2.entry.2.value=1&intEnums.member.2.entry.3.key=k5&intEnums.member.2.entry.3.value=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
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

apply smithy.protocoltests.corpus#ListOfMaps @httpResponseTests([
    {
        id: "AwsQueryListOfMapsDeserialize"
        documentation: "Deserializes lists of maps for all scalar leaf types"
        protocol: awsQuery
        code: 200
        body: """
            <ListOfMapsResponse xmlns="https://example.com/">
                <ListOfMapsResult>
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
                </ListOfMapsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryListOfListsSerialize"
        documentation: "Serializes lists of lists for all scalar leaf types"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ListOfLists&Version=2020-01-08&booleans.member.1.member.1=true&booleans.member.1.member.2=false&booleans.member.2.member.1=false&booleans.member.2.member.2=true&booleans.member.2.member.3=true&integers.member.1.member.1=1&integers.member.1.member.2=2&integers.member.2.member.1=3&integers.member.2.member.2=4&integers.member.2.member.3=5&strings.member.1.member.1=a&strings.member.1.member.2=b&strings.member.2.member.1=c&strings.member.2.member.2=d&strings.member.2.member.3=e&blobs.member.1.member.1=Zm9v&blobs.member.1.member.2=YmFy&blobs.member.2.member.1=YmF6&blobs.member.2.member.2=cXV4&blobs.member.2.member.3=cXV1eA%3D%3D&timestamps.member.1.member.1=2021-01-01T11%3A54%3A56Z&timestamps.member.1.member.2=2021-01-02T11%3A54%3A56Z&timestamps.member.2.member.1=2021-01-03T11%3A54%3A56Z&timestamps.member.2.member.2=2021-01-04T11%3A54%3A56Z&timestamps.member.2.member.3=2021-01-05T11%3A54%3A56Z&enums.member.1.member.1=Foo&enums.member.1.member.2=Bar&enums.member.2.member.1=Baz&enums.member.2.member.2=Foo&enums.member.2.member.3=Bar&intEnums.member.1.member.1=1&intEnums.member.1.member.2=2&intEnums.member.2.member.1=3&intEnums.member.2.member.2=1&intEnums.member.2.member.3=2"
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
        id: "AwsQueryListOfListsDeserialize"
        documentation: "Deserializes lists of lists for all scalar leaf types"
        protocol: awsQuery
        code: 200
        body: """
            <ListOfListsResponse xmlns="https://example.com/">
                <ListOfListsResult>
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
                </ListOfListsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryListOfUnionsSerialize"
        documentation: "Serializes a list of unions with different variants"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ListOfUnions&Version=2020-01-08&values.member.1.stringValue=hello&values.member.2.integerValue=42"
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
        id: "AwsQueryListOfUnionsDeserialize"
        documentation: "Deserializes a list of unions with different variants"
        protocol: awsQuery
        code: 200
        body: """
            <ListOfUnionsResponse xmlns="https://example.com/">
                <ListOfUnionsResult>
                    <values>
                        <member>
                            <stringValue>hello</stringValue>
                        </member>
                        <member>
                            <integerValue>42</integerValue>
                        </member>
                    </values>
                </ListOfUnionsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#MapOfStructs @httpRequestTests([
    {
        id: "AwsQueryMapOfStructsSerialize"
        documentation: "Serializes a map of structs"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=MapOfStructs&Version=2020-01-08&values.entry.1.key=first&values.entry.1.value.stringMember=foo&values.entry.1.value.integerMember=1&values.entry.1.value.booleanMember=true&values.entry.2.key=second&values.entry.2.value.stringMember=bar&values.entry.2.value.integerMember=2&values.entry.2.value.booleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: {
                first: { stringMember: "foo", integerMember: 1, booleanMember: true }
                second: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply smithy.protocoltests.corpus#MapOfStructs @httpResponseTests([
    {
        id: "AwsQueryMapOfStructsDeserialize"
        documentation: "Deserializes a map of structs"
        protocol: awsQuery
        code: 200
        body: """
            <MapOfStructsResponse xmlns="https://example.com/">
                <MapOfStructsResult>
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
                </MapOfStructsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#MapOfMaps @httpRequestTests([
    {
        id: "AwsQueryMapOfMapsSerialize"
        documentation: "Serializes maps of maps for all scalar leaf types"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=MapOfMaps&Version=2020-01-08&booleans.entry.1.key=first&booleans.entry.1.value.entry.1.key=k1&booleans.entry.1.value.entry.1.value=true&booleans.entry.1.value.entry.2.key=k2&booleans.entry.1.value.entry.2.value=false&booleans.entry.2.key=second&booleans.entry.2.value.entry.1.key=k3&booleans.entry.2.value.entry.1.value=false&booleans.entry.2.value.entry.2.key=k4&booleans.entry.2.value.entry.2.value=true&booleans.entry.2.value.entry.3.key=k5&booleans.entry.2.value.entry.3.value=true&integers.entry.1.key=first&integers.entry.1.value.entry.1.key=k1&integers.entry.1.value.entry.1.value=1&integers.entry.1.value.entry.2.key=k2&integers.entry.1.value.entry.2.value=2&integers.entry.2.key=second&integers.entry.2.value.entry.1.key=k3&integers.entry.2.value.entry.1.value=3&integers.entry.2.value.entry.2.key=k4&integers.entry.2.value.entry.2.value=4&integers.entry.2.value.entry.3.key=k5&integers.entry.2.value.entry.3.value=5&strings.entry.1.key=first&strings.entry.1.value.entry.1.key=k1&strings.entry.1.value.entry.1.value=a&strings.entry.1.value.entry.2.key=k2&strings.entry.1.value.entry.2.value=b&strings.entry.2.key=second&strings.entry.2.value.entry.1.key=k3&strings.entry.2.value.entry.1.value=c&strings.entry.2.value.entry.2.key=k4&strings.entry.2.value.entry.2.value=d&strings.entry.2.value.entry.3.key=k5&strings.entry.2.value.entry.3.value=e&blobs.entry.1.key=first&blobs.entry.1.value.entry.1.key=k1&blobs.entry.1.value.entry.1.value=Zm9v&blobs.entry.1.value.entry.2.key=k2&blobs.entry.1.value.entry.2.value=YmFy&blobs.entry.2.key=second&blobs.entry.2.value.entry.1.key=k3&blobs.entry.2.value.entry.1.value=YmF6&blobs.entry.2.value.entry.2.key=k4&blobs.entry.2.value.entry.2.value=cXV4&blobs.entry.2.value.entry.3.key=k5&blobs.entry.2.value.entry.3.value=cXV1eA%3D%3D&timestamps.entry.1.key=first&timestamps.entry.1.value.entry.1.key=k1&timestamps.entry.1.value.entry.1.value=2021-01-01T11%3A54%3A56Z&timestamps.entry.1.value.entry.2.key=k2&timestamps.entry.1.value.entry.2.value=2021-01-02T11%3A54%3A56Z&timestamps.entry.2.key=second&timestamps.entry.2.value.entry.1.key=k3&timestamps.entry.2.value.entry.1.value=2021-01-03T11%3A54%3A56Z&timestamps.entry.2.value.entry.2.key=k4&timestamps.entry.2.value.entry.2.value=2021-01-04T11%3A54%3A56Z&timestamps.entry.2.value.entry.3.key=k5&timestamps.entry.2.value.entry.3.value=2021-01-05T11%3A54%3A56Z&enums.entry.1.key=first&enums.entry.1.value.entry.1.key=k1&enums.entry.1.value.entry.1.value=Foo&enums.entry.1.value.entry.2.key=k2&enums.entry.1.value.entry.2.value=Bar&enums.entry.2.key=second&enums.entry.2.value.entry.1.key=k3&enums.entry.2.value.entry.1.value=Baz&enums.entry.2.value.entry.2.key=k4&enums.entry.2.value.entry.2.value=Foo&enums.entry.2.value.entry.3.key=k5&enums.entry.2.value.entry.3.value=Bar&intEnums.entry.1.key=first&intEnums.entry.1.value.entry.1.key=k1&intEnums.entry.1.value.entry.1.value=1&intEnums.entry.1.value.entry.2.key=k2&intEnums.entry.1.value.entry.2.value=2&intEnums.entry.2.key=second&intEnums.entry.2.value.entry.1.key=k3&intEnums.entry.2.value.entry.1.value=3&intEnums.entry.2.value.entry.2.key=k4&intEnums.entry.2.value.entry.2.value=1&intEnums.entry.2.value.entry.3.key=k5&intEnums.entry.2.value.entry.3.value=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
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

apply smithy.protocoltests.corpus#MapOfMaps @httpResponseTests([
    {
        id: "AwsQueryMapOfMapsDeserialize"
        documentation: "Deserializes maps of maps for all scalar leaf types"
        protocol: awsQuery
        code: 200
        body: """
            <MapOfMapsResponse xmlns="https://example.com/">
                <MapOfMapsResult>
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
                </MapOfMapsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#MapOfLists @httpRequestTests([
    {
        id: "AwsQueryMapOfListsSerialize"
        documentation: "Serializes maps of lists for all scalar leaf types"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=MapOfLists&Version=2020-01-08&booleans.entry.1.key=first&booleans.entry.1.value.member.1=true&booleans.entry.1.value.member.2=false&booleans.entry.2.key=second&booleans.entry.2.value.member.1=false&booleans.entry.2.value.member.2=true&booleans.entry.2.value.member.3=true&integers.entry.1.key=first&integers.entry.1.value.member.1=1&integers.entry.1.value.member.2=2&integers.entry.2.key=second&integers.entry.2.value.member.1=3&integers.entry.2.value.member.2=4&integers.entry.2.value.member.3=5&strings.entry.1.key=first&strings.entry.1.value.member.1=a&strings.entry.1.value.member.2=b&strings.entry.2.key=second&strings.entry.2.value.member.1=c&strings.entry.2.value.member.2=d&strings.entry.2.value.member.3=e&blobs.entry.1.key=first&blobs.entry.1.value.member.1=Zm9v&blobs.entry.1.value.member.2=YmFy&blobs.entry.2.key=second&blobs.entry.2.value.member.1=YmF6&blobs.entry.2.value.member.2=cXV4&blobs.entry.2.value.member.3=cXV1eA%3D%3D&timestamps.entry.1.key=first&timestamps.entry.1.value.member.1=2021-01-01T11%3A54%3A56Z&timestamps.entry.1.value.member.2=2021-01-02T11%3A54%3A56Z&timestamps.entry.2.key=second&timestamps.entry.2.value.member.1=2021-01-03T11%3A54%3A56Z&timestamps.entry.2.value.member.2=2021-01-04T11%3A54%3A56Z&timestamps.entry.2.value.member.3=2021-01-05T11%3A54%3A56Z&enums.entry.1.key=first&enums.entry.1.value.member.1=Foo&enums.entry.1.value.member.2=Bar&enums.entry.2.key=second&enums.entry.2.value.member.1=Baz&enums.entry.2.value.member.2=Foo&enums.entry.2.value.member.3=Bar&intEnums.entry.1.key=first&intEnums.entry.1.value.member.1=1&intEnums.entry.1.value.member.2=2&intEnums.entry.2.key=second&intEnums.entry.2.value.member.1=3&intEnums.entry.2.value.member.2=1&intEnums.entry.2.value.member.3=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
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

apply smithy.protocoltests.corpus#MapOfLists @httpResponseTests([
    {
        id: "AwsQueryMapOfListsDeserialize"
        documentation: "Deserializes maps of lists for all scalar leaf types"
        protocol: awsQuery
        code: 200
        body: """
            <MapOfListsResponse xmlns="https://example.com/">
                <MapOfListsResult>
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
                </MapOfListsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#MapOfUnions @httpRequestTests([
    {
        id: "AwsQueryMapOfUnionsSerialize"
        documentation: "Serializes a map of unions with different variants"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=MapOfUnions&Version=2020-01-08&values.entry.1.key=first&values.entry.1.value.stringValue=hello&values.entry.2.key=second&values.entry.2.value.integerValue=42"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: {
                first: { stringValue: "hello" }
                second: { integerValue: 42 }
            }
        }
    }
])

apply smithy.protocoltests.corpus#MapOfUnions @httpResponseTests([
    {
        id: "AwsQueryMapOfUnionsDeserialize"
        documentation: "Deserializes a map of unions with different variants"
        protocol: awsQuery
        code: 200
        body: """
            <MapOfUnionsResponse xmlns="https://example.com/">
                <MapOfUnionsResult>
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
                </MapOfUnionsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryRecursiveStructTwoLevelsDeep"
        documentation: "Serializes recursive struct two levels deep via recursiveMember"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=RecursiveStruct&Version=2020-01-08&value.stringMember=level1&value.recursiveMember.stringMember=level2"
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
        id: "AwsQueryRecursiveStructViaList"
        documentation: "Serializes recursive struct via list"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=RecursiveStruct&Version=2020-01-08&value.recursiveList.member.1.stringMember=inList1&value.recursiveList.member.2.stringMember=inList2"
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
    {
        id: "AwsQueryRecursiveStructViaMap"
        documentation: "Serializes recursive struct via map"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=RecursiveStruct&Version=2020-01-08&value.recursiveMap.entry.1.key=key1&value.recursiveMap.entry.1.value.stringMember=inMap1&value.recursiveMap.entry.2.key=key2&value.recursiveMap.entry.2.value.stringMember=inMap2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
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

apply smithy.protocoltests.corpus#RecursiveStruct @httpResponseTests([
    {
        id: "AwsQueryRecursiveStructTwoLevelsDeepDeserialize"
        documentation: "Deserializes recursive struct two levels deep via recursiveMember"
        protocol: awsQuery
        code: 200
        body: """
            <RecursiveStructResponse xmlns="https://example.com/">
                <RecursiveStructResult>
                    <value>
                        <stringMember>level1</stringMember>
                        <recursiveMember>
                            <stringMember>level2</stringMember>
                        </recursiveMember>
                    </value>
                </RecursiveStructResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryRecursiveStructViaListDeserialize"
        documentation: "Deserializes recursive struct via list"
        protocol: awsQuery
        code: 200
        body: """
            <RecursiveStructResponse xmlns="https://example.com/">
                <RecursiveStructResult>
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
                </RecursiveStructResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryRecursiveStructViaMapDeserialize"
        documentation: "Deserializes recursive struct via map"
        protocol: awsQuery
        code: 200
        body: """
            <RecursiveStructResponse xmlns="https://example.com/">
                <RecursiveStructResult>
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
                </RecursiveStructResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryRecursiveUnionDirectRecursion"
        documentation: "Serializes recursive union two levels deep"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=RecursiveUnion&Version=2020-01-08&value.recursiveValue.stringValue=nested"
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
        id: "AwsQueryRecursiveUnionThroughStruct"
        documentation: "Serializes recursive union through struct"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=RecursiveUnion&Version=2020-01-08&value.structValue.value.stringValue=deep"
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
        id: "AwsQueryRecursiveUnionDirectRecursionDeserialize"
        documentation: "Deserializes recursive union two levels deep"
        protocol: awsQuery
        code: 200
        body: """
            <RecursiveUnionResponse xmlns="https://example.com/">
                <RecursiveUnionResult>
                    <value>
                        <recursiveValue>
                            <stringValue>nested</stringValue>
                        </recursiveValue>
                    </value>
                </RecursiveUnionResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryRecursiveUnionThroughStructDeserialize"
        documentation: "Deserializes recursive union through struct"
        protocol: awsQuery
        code: 200
        body: """
            <RecursiveUnionResponse xmlns="https://example.com/">
                <RecursiveUnionResult>
                    <value>
                        <structValue>
                            <value>
                                <stringValue>deep</stringValue>
                            </value>
                        </structValue>
                    </value>
                </RecursiveUnionResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryEmptyInputOutputSerialize"
        documentation: "Serializes empty input as no member keys"
        protocol: awsQuery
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
        id: "AwsQueryEmptyInputOutputDeserialize"
        documentation: "Deserializes an empty result element"
        protocol: awsQuery
        code: 200
        body: """
            <EmptyInputOutputResponse xmlns="https://example.com/">
                <EmptyInputOutputResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </EmptyInputOutputResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
    }
    {
        id: "AwsQueryEmptyInputOutputDeserializeEmptyBody"
        tags: ["absent-response-body"]
        documentation: "Deserializes an empty body as valid empty output"
        protocol: awsQuery
        code: 200
        body: ""
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {}
    }
])

apply smithy.protocoltests.corpus#NoInputOutput @httpRequestTests([
    {
        id: "AwsQueryNoInputOutputSerialize"
        documentation: """
            Sends only the Action and Version for an operation whose input targets the Unit shape"""
        protocol: awsQuery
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
        id: "AwsQueryNoInputOutputDeserialize"
        documentation: """
            Accepts a response that holds only ResponseMetadata for an operation whose output targets the Unit shape"""
        protocol: awsQuery
        code: 200
        body: """
            <NoInputOutputResponse xmlns="https://example.com/">
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </NoInputOutputResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
    }
])

apply smithy.protocoltests.corpus#SimpleError @httpResponseTests([
    {
        id: "AwsQuerySimpleErrorDeserialize"
        documentation: "Deserializes a simple client error, resolved from the Code element"
        protocol: awsQuery
        code: 400
        body: """
            <ErrorResponse>
                <Error>
                    <Type>Sender</Type>
                    <Code>SimpleError</Code>
                    <message>oops</message>
                </Error>
                <RequestId>foo-id</RequestId>
            </ErrorResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { message: "oops" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "SimpleError", type: "Sender" }
    }
])

apply smithy.protocoltests.corpus#ComplexError @httpResponseTests([
    {
        id: "AwsQueryComplexErrorDeserialize"
        documentation: "Deserializes a complex server error with a nested structure, resolved from the Code element"
        protocol: awsQuery
        code: 500
        body: """
            <ErrorResponse>
                <Error>
                    <Type>Receiver</Type>
                    <Code>ComplexError</Code>
                    <message>something went wrong</message>
                    <code>42</code>
                    <nested>
                        <stringMember>nestedValue</stringMember>
                        <integerMember>99</integerMember>
                    </nested>
                </Error>
                <RequestId>foo-id</RequestId>
            </ErrorResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            message: "something went wrong"
            code: 42
            nested: { stringMember: "nestedValue", integerMember: 99 }
        }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "ComplexError", type: "Receiver" }
    }
])
