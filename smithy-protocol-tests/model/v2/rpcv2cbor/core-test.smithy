$version: "2.0"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersSerializeBoolean"
        documentation: "Serializes a boolean"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW1ib29sZWFuTWVtYmVy9Q=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { booleanMember: true }
    }
    {
        id: "RpcV2CborScalarMembersSerializeBooleanZero"
        documentation: "Serializes a boolean whose value is false"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { booleanMember: false }
    }
    {
        id: "RpcV2CborScalarMembersSerializeByte"
        documentation: "Serializes a byte"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpieXRlTWVtYmVyBQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { byteMember: 5 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeByteZero"
        documentation: "Serializes a byte whose value is zero"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpieXRlTWVtYmVyAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { byteMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeShort"
        documentation: "Serializes a short"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtzaG9ydE1lbWJlchkBAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { shortMember: 256 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeShortZero"
        documentation: "Serializes a short whose value is zero"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtzaG9ydE1lbWJlcgA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { shortMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeInteger"
        documentation: "Serializes a integer"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW1pbnRlZ2VyTWVtYmVyGQTS"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { integerMember: 1234 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeIntegerZero"
        documentation: "Serializes a integer whose value is zero"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW1pbnRlZ2VyTWVtYmVyAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { integerMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeLong"
        documentation: "Serializes a long"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpsb25nTWVtYmVyGwAAAOjUpQ//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { longMember: 999999999999 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeLongZero"
        documentation: "Serializes a long whose value is zero"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpsb25nTWVtYmVyAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { longMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeFloat"
        documentation: "Serializes a float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvo/wAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { floatMember: 1.5 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeFloatZero"
        documentation: "Serializes a float whose value is zero"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvoAAAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { floatMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeDouble"
        documentation: "Serializes a double"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXL6QCAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { doubleMember: 2.5 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeDoubleZero"
        documentation: "Serializes a double whose value is zero"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXL6AAAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { doubleMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeBigInteger"
        documentation: "Serializes a bigInteger as CBOR tag 2 or 3 over its big-endian magnitude"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oXBiaWdJbnRlZ2VyTWVtYmVywkIwOQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { bigIntegerMember: 12345 }
        tags: ["arbitrary-precision"]
    }
    {
        id: "RpcV2CborScalarMembersSerializeBigDecimal"
        documentation: "Serializes a bigDecimal as a CBOR tag 4 decimal fraction"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oXBiaWdEZWNpbWFsTWVtYmVyxIIiGgAB4kA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { bigDecimalMember: 123.456 }
        tags: ["arbitrary-precision"]
    }
    {
        id: "RpcV2CborScalarMembersSerializeString"
        documentation: "Serializes a string"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxzdHJpbmdNZW1iZXJlaGVsbG8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { stringMember: "hello" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeStringZero"
        documentation: "Serializes a string whose value is an empty string"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxzdHJpbmdNZW1iZXJg"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { stringMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeBlob"
        documentation: "Serializes a blob as a base64 string"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpibG9iTWVtYmVyQ2Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { blobMember: "foo" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeBlobZero"
        documentation: "Serializes a blob whose value is an empty blob"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpibG9iTWVtYmVyQA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { blobMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeDateTime"
        documentation: "Serializes a timestamp with a date-time format as epoch seconds"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW5kYXRlVGltZU1lbWJlcsEaX+8W8A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { dateTimeMember: 1609504496 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeEpochSeconds"
        documentation: "Serializes a timestamp with an epoch-seconds format as epoch seconds"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oXJlcG9jaFNlY29uZHNNZW1iZXLBGmAaIPI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { epochSecondsMember: 1612325106 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeHttpDate"
        documentation: "Serializes a timestamp with an http-date format as epoch seconds"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW5odHRwRGF0ZU1lbWJlcsEaYEBqvw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { httpDateMember: 1614834367 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeStringEnum"
        documentation: "Serializes a string enum"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpzdHJpbmdFbnVtY0Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { stringEnum: "Foo" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeIntEnum"
        documentation: "Serializes a intEnum"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWdpbnRFbnVtAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { intEnum: 1 }
    }
    {
        id: "RpcV2CborScalarMembersSerializeFloatNaN"
        tags: ["non-finite-floats"]
        documentation: "Serializes a NaN float as a CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvp/wAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { floatMember: "NaN" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeFloatInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a Infinity float as a CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvp/gAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { floatMember: "Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeFloatNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a -Infinity float as a CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvr/gAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { floatMember: "-Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeDoubleNaN"
        tags: ["non-finite-floats"]
        documentation: "Serializes a NaN double as a CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXL6f8AAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { doubleMember: "NaN" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeDoubleInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a Infinity double as a CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXL6f4AAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { doubleMember: "Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeDoubleNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Serializes a -Infinity double as a CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXL6/4AAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { doubleMember: "-Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersOmitsNullValues"
        tags: ["null-on-wire"]
        documentation: "Non-sparse struct members that are null are omitted"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxzdHJpbmdNZW1iZXJpb25seSB0aGlz"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { stringMember: "only this" }
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersDeserializeBoolean"
        documentation: "Deserializes a boolean"
        protocol: rpcv2Cbor
        code: 200
        body: "oW1ib29sZWFuTWVtYmVy9Q=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { booleanMember: true }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBooleanZero"
        documentation: "Deserializes a boolean whose value is false"
        protocol: rpcv2Cbor
        code: 200
        body: "oW1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { booleanMember: false }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeByte"
        documentation: "Deserializes a byte"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpieXRlTWVtYmVyBQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { byteMember: 5 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeByteZero"
        documentation: "Deserializes a byte whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpieXRlTWVtYmVyAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { byteMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeShort"
        documentation: "Deserializes a short"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtzaG9ydE1lbWJlchkBAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { shortMember: 256 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeShortZero"
        documentation: "Deserializes a short whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtzaG9ydE1lbWJlcgA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { shortMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeInteger"
        documentation: "Deserializes a integer"
        protocol: rpcv2Cbor
        code: 200
        body: "oW1pbnRlZ2VyTWVtYmVyGQTS"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { integerMember: 1234 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIntegerZero"
        documentation: "Deserializes a integer whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: "oW1pbnRlZ2VyTWVtYmVyAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { integerMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeLong"
        documentation: "Deserializes a long"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpsb25nTWVtYmVyGwAAAOjUpQ//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { longMember: 999999999999 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeLongZero"
        documentation: "Deserializes a long whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpsb25nTWVtYmVyAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { longMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloat"
        documentation: "Deserializes a float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvo/wAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 1.5 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatZero"
        documentation: "Deserializes a float whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvoAAAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDouble"
        documentation: "Deserializes a double"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXL6QCAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: 2.5 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleZero"
        documentation: "Deserializes a double whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXL6AAAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBigInteger"
        documentation: "Deserializes a bigInteger from CBOR tag 2 or 3"
        protocol: rpcv2Cbor
        code: 200
        body: "oXBiaWdJbnRlZ2VyTWVtYmVywkIwOQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { bigIntegerMember: 12345 }
        tags: ["arbitrary-precision"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBigDecimal"
        documentation: "Deserializes a bigDecimal from a CBOR tag 4 decimal fraction"
        protocol: rpcv2Cbor
        code: 200
        body: "oXBiaWdEZWNpbWFsTWVtYmVyxIIiGgAB4kA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { bigDecimalMember: 123.456 }
        tags: ["arbitrary-precision"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeString"
        documentation: "Deserializes a string"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxzdHJpbmdNZW1iZXJlaGVsbG8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "hello" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeStringZero"
        documentation: "Deserializes a string whose value is an empty string"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxzdHJpbmdNZW1iZXJg"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBlob"
        documentation: "Deserializes a blob from a base64 string"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpibG9iTWVtYmVyQ2Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "foo" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBlobZero"
        documentation: "Deserializes a blob whose value is an empty blob"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpibG9iTWVtYmVyQA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDateTime"
        documentation: "Deserializes a timestamp with a date-time format from epoch seconds"
        protocol: rpcv2Cbor
        code: 200
        body: "oW5kYXRlVGltZU1lbWJlcsEaX+8W8A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { dateTimeMember: 1609504496 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeEpochSeconds"
        documentation: "Deserializes a timestamp with an epoch-seconds format from epoch seconds"
        protocol: rpcv2Cbor
        code: 200
        body: "oXJlcG9jaFNlY29uZHNNZW1iZXLBGmAaIPI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { epochSecondsMember: 1612325106 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeHttpDate"
        documentation: "Deserializes a timestamp with an http-date format from epoch seconds"
        protocol: rpcv2Cbor
        code: 200
        body: "oW5odHRwRGF0ZU1lbWJlcsEaYEBqvw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { httpDateMember: 1614834367 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeStringEnum"
        documentation: "Deserializes a string enum"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpzdHJpbmdFbnVtY0Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringEnum: "Foo" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIntEnum"
        documentation: "Deserializes a intEnum"
        protocol: rpcv2Cbor
        code: 200
        body: "oWdpbnRFbnVtAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { intEnum: 1 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatNaN"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a NaN float from a CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvp/wAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "NaN" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a Infinity float from a CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvp/gAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a -Infinity float from a CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvr/gAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "-Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleNaN"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a NaN double from a CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXL6f8AAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: "NaN" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a Infinity double from a CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXL6f4AAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: "Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleNegativeInfinity"
        tags: ["non-finite-floats"]
        documentation: "Deserializes a -Infinity double from a CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXL6/4AAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: "-Infinity" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIgnoresNullValues"
        tags: ["null-on-wire"]
        documentation: "Client drops a wire null for a dense struct member"
        protocol: rpcv2Cbor
        code: 200
        body: "o2xzdHJpbmdNZW1iZXJpb25seSB0aGlzbWludGVnZXJNZW1iZXL2bWJvb2xlYW5NZW1iZXL2"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: { stringMember: "only this" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIgnoresUnknownFields"
        tags: ["unknown-fields"]
        documentation: "Client ignores unrecognized fields in the response"
        protocol: rpcv2Cbor
        code: 200
        body: "o2xzdHJpbmdNZW1iZXJlaGVsbG9sdW5rbm93bkZpZWxkZ2lnbm9yZWRuYW5vdGhlclVua25vd24YKg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: { stringMember: "hello" }
    }
])

apply ListOfScalars @httpRequestTests([
    {
        id: "RpcV2CborListOfScalarsPopulated"
        documentation: "Serializes all scalar list types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfScalars"
        body: "rGhib29sZWFuc4L19GVieXRlc4IFBmZzaG9ydHOCGQEAGQEBaGludGVnZXJzgwECA2Vsb25nc4IbAAAA6NSlD/8bAAAA6NSlD/5mZmxvYXRzgvo/wAAA+kAgAABnZG91Ymxlc4L6QGAAAPpAkAAAZ3N0cmluZ3OCY2Zvb2NiYXJlYmxvYnOCQ2Zvb0NiYXJqdGltZXN0YW1wc4LBGl/uZgDBGl/vt4BlZW51bXOCY0Zvb2NCYXJoaW50RW51bXOCAQI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
            timestamps: [1609459200, 1609545600]
            enums: ["Foo", "Bar"]
            intEnums: [1, 2]
        }
    }
    {
        id: "RpcV2CborListOfScalarsEmpty"
        tags: ["empty"]
        documentation: "Serializes empty lists"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfScalars"
        body: "rGhib29sZWFuc4BlYnl0ZXOAZnNob3J0c4BoaW50ZWdlcnOAZWxvbmdzgGZmbG9hdHOAZ2RvdWJsZXOAZ3N0cmluZ3OAZWJsb2JzgGp0aW1lc3RhbXBzgGVlbnVtc4BoaW50RW51bXOA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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

apply ListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborListOfScalarsPopulatedResponse"
        documentation: "Deserializes all scalar list types"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc4L19GVieXRlc4IFBmZzaG9ydHOCGQEAGQEBaGludGVnZXJzgwECA2Vsb25nc4IbAAAA6NSlD/8bAAAA6NSlD/5mZmxvYXRzgvo/wAAA+kAgAABnZG91Ymxlc4L6QGAAAPpAkAAAZ3N0cmluZ3OCY2Zvb2NiYXJlYmxvYnOCQ2Zvb0NiYXJqdGltZXN0YW1wc4LBGl/uZgDBGl/vt4BlZW51bXOCY0Zvb2NCYXJoaW50RW51bXOCAQI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
            timestamps: [1609459200, 1609545600]
            enums: ["Foo", "Bar"]
            intEnums: [1, 2]
        }
    }
    {
        id: "RpcV2CborListOfScalarsEmptyResponse"
        tags: ["empty"]
        documentation: "Deserializes empty lists"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc4BlYnl0ZXOAZnNob3J0c4BoaW50ZWdlcnOAZWxvbmdzgGZmbG9hdHOAZ2RvdWJsZXOAZ3N0cmluZ3OAZWJsb2JzgGp0aW1lc3RhbXBzgGVlbnVtc4BoaW50RW51bXOA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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

apply SparseListOfScalars @httpRequestTests([
    {
        id: "RpcV2CborSparseListOfScalarsNullAtStart"
        documentation: "Serializes sparse lists with a null as the first element"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfScalars"
        body: "rGhib29sZWFuc4P29fRlYnl0ZXOD9gUGZnNob3J0c4P2GQEAGQEBaGludGVnZXJzg/YBAmVsb25nc4P2GwAAAOjUpQ//GwAAAOjUpQ/+ZmZsb2F0c4P2+j/AAAD6QCAAAGdkb3VibGVzg/b6QGAAAPpAkAAAZ3N0cmluZ3OD9mNmb29jYmFyZWJsb2Jzg/ZDZm9vQ2Jhcmp0aW1lc3RhbXBzg/bBGl/uZgDBGl/vt4BlZW51bXOD9mNGb29jQmFyaGludEVudW1zg/YBAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: [null, true, false]
            bytes: [null, 5, 6]
            shorts: [null, 256, 257]
            integers: [null, 1, 2]
            longs: [null, 999999999999, 999999999998]
            floats: [null, 1.5, 2.5]
            doubles: [null, 3.5, 4.5]
            strings: [null, "foo", "bar"]
            blobs: [null, "foo", "bar"]
            timestamps: [null, 1609459200, 1609545600]
            enums: [null, "Foo", "Bar"]
            intEnums: [null, 1, 2]
        }
    }
    {
        id: "RpcV2CborSparseListOfScalarsNullInMiddle"
        documentation: "Serializes sparse lists with a null as the middle element"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfScalars"
        body: "rGhib29sZWFuc4P19vRlYnl0ZXODBfYGZnNob3J0c4MZAQD2GQEBaGludGVnZXJzgwH2AmVsb25nc4MbAAAA6NSlD//2GwAAAOjUpQ/+ZmZsb2F0c4P6P8AAAPb6QCAAAGdkb3VibGVzg/pAYAAA9vpAkAAAZ3N0cmluZ3ODY2Zvb/ZjYmFyZWJsb2Jzg0Nmb2/2Q2Jhcmp0aW1lc3RhbXBzg8EaX+5mAPbBGl/vt4BlZW51bXODY0Zvb/ZjQmFyaGludEVudW1zgwH2Ag=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: [true, null, false]
            bytes: [5, null, 6]
            shorts: [256, null, 257]
            integers: [1, null, 2]
            longs: [999999999999, null, 999999999998]
            floats: [1.5, null, 2.5]
            doubles: [3.5, null, 4.5]
            strings: ["foo", null, "bar"]
            blobs: ["foo", null, "bar"]
            timestamps: [1609459200, null, 1609545600]
            enums: ["Foo", null, "Bar"]
            intEnums: [1, null, 2]
        }
    }
    {
        id: "RpcV2CborSparseListOfScalarsNullAtEnd"
        documentation: "Serializes sparse lists with a null as the last element"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfScalars"
        body: "rGhib29sZWFuc4P19PZlYnl0ZXODBQb2ZnNob3J0c4MZAQAZAQH2aGludGVnZXJzgwEC9mVsb25nc4MbAAAA6NSlD/8bAAAA6NSlD/72ZmZsb2F0c4P6P8AAAPpAIAAA9mdkb3VibGVzg/pAYAAA+kCQAAD2Z3N0cmluZ3ODY2Zvb2NiYXL2ZWJsb2Jzg0Nmb29DYmFy9mp0aW1lc3RhbXBzg8EaX+5mAMEaX++3gPZlZW51bXODY0Zvb2NCYXL2aGludEVudW1zgwEC9g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: [true, false, null]
            bytes: [5, 6, null]
            shorts: [256, 257, null]
            integers: [1, 2, null]
            longs: [999999999999, 999999999998, null]
            floats: [1.5, 2.5, null]
            doubles: [3.5, 4.5, null]
            strings: ["foo", "bar", null]
            blobs: ["foo", "bar", null]
            timestamps: [1609459200, 1609545600, null]
            enums: ["Foo", "Bar", null]
            intEnums: [1, 2, null]
        }
    }
])

apply SparseListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborSparseListOfScalarsNullAtStartResponse"
        documentation: "Deserializes sparse lists with a null as the first element"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc4P29fRlYnl0ZXOD9gUGZnNob3J0c4P2GQEAGQEBaGludGVnZXJzg/YBAmVsb25nc4P2GwAAAOjUpQ//GwAAAOjUpQ/+ZmZsb2F0c4P2+j/AAAD6QCAAAGdkb3VibGVzg/b6QGAAAPpAkAAAZ3N0cmluZ3OD9mNmb29jYmFyZWJsb2Jzg/ZDZm9vQ2Jhcmp0aW1lc3RhbXBzg/bBGl/uZgDBGl/vt4BlZW51bXOD9mNGb29jQmFyaGludEVudW1zg/YBAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: [null, true, false]
            bytes: [null, 5, 6]
            shorts: [null, 256, 257]
            integers: [null, 1, 2]
            longs: [null, 999999999999, 999999999998]
            floats: [null, 1.5, 2.5]
            doubles: [null, 3.5, 4.5]
            strings: [null, "foo", "bar"]
            blobs: [null, "foo", "bar"]
            timestamps: [null, 1609459200, 1609545600]
            enums: [null, "Foo", "Bar"]
            intEnums: [null, 1, 2]
        }
    }
    {
        id: "RpcV2CborSparseListOfScalarsNullInMiddleResponse"
        documentation: "Deserializes sparse lists with a null as the middle element"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc4P19vRlYnl0ZXODBfYGZnNob3J0c4MZAQD2GQEBaGludGVnZXJzgwH2AmVsb25nc4MbAAAA6NSlD//2GwAAAOjUpQ/+ZmZsb2F0c4P6P8AAAPb6QCAAAGdkb3VibGVzg/pAYAAA9vpAkAAAZ3N0cmluZ3ODY2Zvb/ZjYmFyZWJsb2Jzg0Nmb2/2Q2Jhcmp0aW1lc3RhbXBzg8EaX+5mAPbBGl/vt4BlZW51bXODY0Zvb/ZjQmFyaGludEVudW1zgwH2Ag=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: [true, null, false]
            bytes: [5, null, 6]
            shorts: [256, null, 257]
            integers: [1, null, 2]
            longs: [999999999999, null, 999999999998]
            floats: [1.5, null, 2.5]
            doubles: [3.5, null, 4.5]
            strings: ["foo", null, "bar"]
            blobs: ["foo", null, "bar"]
            timestamps: [1609459200, null, 1609545600]
            enums: ["Foo", null, "Bar"]
            intEnums: [1, null, 2]
        }
    }
    {
        id: "RpcV2CborSparseListOfScalarsNullAtEndResponse"
        documentation: "Deserializes sparse lists with a null as the last element"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc4P19PZlYnl0ZXODBQb2ZnNob3J0c4MZAQAZAQH2aGludGVnZXJzgwEC9mVsb25nc4MbAAAA6NSlD/8bAAAA6NSlD/72ZmZsb2F0c4P6P8AAAPpAIAAA9mdkb3VibGVzg/pAYAAA+kCQAAD2Z3N0cmluZ3ODY2Zvb2NiYXL2ZWJsb2Jzg0Nmb29DYmFy9mp0aW1lc3RhbXBzg8EaX+5mAMEaX++3gPZlZW51bXODY0Zvb2NCYXL2aGludEVudW1zgwEC9g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: [true, false, null]
            bytes: [5, 6, null]
            shorts: [256, 257, null]
            integers: [1, 2, null]
            longs: [999999999999, 999999999998, null]
            floats: [1.5, 2.5, null]
            doubles: [3.5, 4.5, null]
            strings: ["foo", "bar", null]
            blobs: ["foo", "bar", null]
            timestamps: [1609459200, 1609545600, null]
            enums: ["Foo", "Bar", null]
            intEnums: [1, 2, null]
        }
    }
])

apply MapOfScalars @httpRequestTests([
    {
        id: "RpcV2CborMapOfScalarsPopulated"
        documentation: "Serializes all scalar map types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfScalars"
        body: "rGhib29sZWFuc6JhYfVhYvRlYnl0ZXOiYWEFYWIGZnNob3J0c6JhYRkBAGFiGQEBaGludGVnZXJzomFhAWFiAmVsb25nc6JhYRsAAADo1KUP/2FiGwAAAOjUpQ/+ZmZsb2F0c6JhYfo/wAAAYWL6QCAAAGdkb3VibGVzomFh+kBgAABhYvpAkAAAZ3N0cmluZ3OiYWFjZm9vYWJjYmFyZWJsb2JzomFhQ2Zvb2FiQ2Jhcmp0aW1lc3RhbXBzomFhwRpf7mYAYWLBGl/vt4BlZW51bXOiYWFjRm9vYWJjQmFyaGludEVudW1zomFhAWFiAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
            timestamps: { a: 1609459200, b: 1609545600 }
            enums: { a: "Foo", b: "Bar" }
            intEnums: { a: 1, b: 2 }
        }
    }
    {
        id: "RpcV2CborMapOfScalarsEmpty"
        tags: ["empty"]
        documentation: "Serializes empty maps"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfScalars"
        body: "rGhib29sZWFuc6BlYnl0ZXOgZnNob3J0c6BoaW50ZWdlcnOgZWxvbmdzoGZmbG9hdHOgZ2RvdWJsZXOgZ3N0cmluZ3OgZWJsb2JzoGp0aW1lc3RhbXBzoGVlbnVtc6BoaW50RW51bXOg"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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

apply MapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborMapOfScalarsPopulatedResponse"
        documentation: "Deserializes all scalar map types"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc6JhYfVhYvRlYnl0ZXOiYWEFYWIGZnNob3J0c6JhYRkBAGFiGQEBaGludGVnZXJzomFhAWFiAmVsb25nc6JhYRsAAADo1KUP/2FiGwAAAOjUpQ/+ZmZsb2F0c6JhYfo/wAAAYWL6QCAAAGdkb3VibGVzomFh+kBgAABhYvpAkAAAZ3N0cmluZ3OiYWFjZm9vYWJjYmFyZWJsb2JzomFhQ2Zvb2FiQ2Jhcmp0aW1lc3RhbXBzomFhwRpf7mYAYWLBGl/vt4BlZW51bXOiYWFjRm9vYWJjQmFyaGludEVudW1zomFhAWFiAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
            timestamps: { a: 1609459200, b: 1609545600 }
            enums: { a: "Foo", b: "Bar" }
            intEnums: { a: 1, b: 2 }
        }
    }
    {
        id: "RpcV2CborMapOfScalarsEmptyResponse"
        tags: ["empty"]
        documentation: "Deserializes empty maps"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc6BlYnl0ZXOgZnNob3J0c6BoaW50ZWdlcnOgZWxvbmdzoGZmbG9hdHOgZ2RvdWJsZXOgZ3N0cmluZ3OgZWJsb2JzoGp0aW1lc3RhbXBzoGVlbnVtc6BoaW50RW51bXOg"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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

apply SparseMapOfScalars @httpRequestTests([
    {
        id: "RpcV2CborSparseMapOfScalarsNullAtStart"
        documentation: "Serializes sparse maps with a null as the first entry"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfScalars"
        body: "rGhib29sZWFuc6NhYfZhYvVhY/RlYnl0ZXOjYWH2YWIFYWMGZnNob3J0c6NhYfZhYhkBAGFjGQEBaGludGVnZXJzo2Fh9mFiAWFjAmVsb25nc6NhYfZhYhsAAADo1KUP/2FjGwAAAOjUpQ/+ZmZsb2F0c6NhYfZhYvo/wAAAYWP6QCAAAGdkb3VibGVzo2Fh9mFi+kBgAABhY/pAkAAAZ3N0cmluZ3OjYWH2YWJjZm9vYWNjYmFyZWJsb2Jzo2Fh9mFiQ2Zvb2FjQ2Jhcmp0aW1lc3RhbXBzo2Fh9mFiwRpf7mYAYWPBGl/vt4BlZW51bXOjYWH2YWJjRm9vYWNjQmFyaGludEVudW1zo2Fh9mFiAWFjAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: { a: null, b: true, c: false }
            bytes: { a: null, b: 5, c: 6 }
            shorts: { a: null, b: 256, c: 257 }
            integers: { a: null, b: 1, c: 2 }
            longs: { a: null, b: 999999999999, c: 999999999998 }
            floats: { a: null, b: 1.5, c: 2.5 }
            doubles: { a: null, b: 3.5, c: 4.5 }
            strings: { a: null, b: "foo", c: "bar" }
            blobs: { a: null, b: "foo", c: "bar" }
            timestamps: { a: null, b: 1609459200, c: 1609545600 }
            enums: { a: null, b: "Foo", c: "Bar" }
            intEnums: { a: null, b: 1, c: 2 }
        }
    }
    {
        id: "RpcV2CborSparseMapOfScalarsNullInMiddle"
        documentation: "Serializes sparse maps with a null as the middle entry"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfScalars"
        body: "rGhib29sZWFuc6NhYfVhYvZhY/RlYnl0ZXOjYWEFYWL2YWMGZnNob3J0c6NhYRkBAGFi9mFjGQEBaGludGVnZXJzo2FhAWFi9mFjAmVsb25nc6NhYRsAAADo1KUP/2Fi9mFjGwAAAOjUpQ/+ZmZsb2F0c6NhYfo/wAAAYWL2YWP6QCAAAGdkb3VibGVzo2Fh+kBgAABhYvZhY/pAkAAAZ3N0cmluZ3OjYWFjZm9vYWL2YWNjYmFyZWJsb2Jzo2FhQ2Zvb2Fi9mFjQ2Jhcmp0aW1lc3RhbXBzo2FhwRpf7mYAYWL2YWPBGl/vt4BlZW51bXOjYWFjRm9vYWL2YWNjQmFyaGludEVudW1zo2FhAWFi9mFjAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: { a: true, b: null, c: false }
            bytes: { a: 5, b: null, c: 6 }
            shorts: { a: 256, b: null, c: 257 }
            integers: { a: 1, b: null, c: 2 }
            longs: { a: 999999999999, b: null, c: 999999999998 }
            floats: { a: 1.5, b: null, c: 2.5 }
            doubles: { a: 3.5, b: null, c: 4.5 }
            strings: { a: "foo", b: null, c: "bar" }
            blobs: { a: "foo", b: null, c: "bar" }
            timestamps: { a: 1609459200, b: null, c: 1609545600 }
            enums: { a: "Foo", b: null, c: "Bar" }
            intEnums: { a: 1, b: null, c: 2 }
        }
    }
    {
        id: "RpcV2CborSparseMapOfScalarsNullAtEnd"
        documentation: "Serializes sparse maps with a null as the last entry"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfScalars"
        body: "rGhib29sZWFuc6NhYfVhYvRhY/ZlYnl0ZXOjYWEFYWIGYWP2ZnNob3J0c6NhYRkBAGFiGQEBYWP2aGludGVnZXJzo2FhAWFiAmFj9mVsb25nc6NhYRsAAADo1KUP/2FiGwAAAOjUpQ/+YWP2ZmZsb2F0c6NhYfo/wAAAYWL6QCAAAGFj9mdkb3VibGVzo2Fh+kBgAABhYvpAkAAAYWP2Z3N0cmluZ3OjYWFjZm9vYWJjYmFyYWP2ZWJsb2Jzo2FhQ2Zvb2FiQ2JhcmFj9mp0aW1lc3RhbXBzo2FhwRpf7mYAYWLBGl/vt4BhY/ZlZW51bXOjYWFjRm9vYWJjQmFyYWP2aGludEVudW1zo2FhAWFiAmFj9g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: { a: true, b: false, c: null }
            bytes: { a: 5, b: 6, c: null }
            shorts: { a: 256, b: 257, c: null }
            integers: { a: 1, b: 2, c: null }
            longs: { a: 999999999999, b: 999999999998, c: null }
            floats: { a: 1.5, b: 2.5, c: null }
            doubles: { a: 3.5, b: 4.5, c: null }
            strings: { a: "foo", b: "bar", c: null }
            blobs: { a: "foo", b: "bar", c: null }
            timestamps: { a: 1609459200, b: 1609545600, c: null }
            enums: { a: "Foo", b: "Bar", c: null }
            intEnums: { a: 1, b: 2, c: null }
        }
    }
])

apply SparseMapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborSparseMapOfScalarsNullAtStartResponse"
        documentation: "Deserializes sparse maps with a null as the first entry"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc6NhYfZhYvVhY/RlYnl0ZXOjYWH2YWIFYWMGZnNob3J0c6NhYfZhYhkBAGFjGQEBaGludGVnZXJzo2Fh9mFiAWFjAmVsb25nc6NhYfZhYhsAAADo1KUP/2FjGwAAAOjUpQ/+ZmZsb2F0c6NhYfZhYvo/wAAAYWP6QCAAAGdkb3VibGVzo2Fh9mFi+kBgAABhY/pAkAAAZ3N0cmluZ3OjYWH2YWJjZm9vYWNjYmFyZWJsb2Jzo2Fh9mFiQ2Zvb2FjQ2Jhcmp0aW1lc3RhbXBzo2Fh9mFiwRpf7mYAYWPBGl/vt4BlZW51bXOjYWH2YWJjRm9vYWNjQmFyaGludEVudW1zo2Fh9mFiAWFjAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: { a: null, b: true, c: false }
            bytes: { a: null, b: 5, c: 6 }
            shorts: { a: null, b: 256, c: 257 }
            integers: { a: null, b: 1, c: 2 }
            longs: { a: null, b: 999999999999, c: 999999999998 }
            floats: { a: null, b: 1.5, c: 2.5 }
            doubles: { a: null, b: 3.5, c: 4.5 }
            strings: { a: null, b: "foo", c: "bar" }
            blobs: { a: null, b: "foo", c: "bar" }
            timestamps: { a: null, b: 1609459200, c: 1609545600 }
            enums: { a: null, b: "Foo", c: "Bar" }
            intEnums: { a: null, b: 1, c: 2 }
        }
    }
    {
        id: "RpcV2CborSparseMapOfScalarsNullInMiddleResponse"
        documentation: "Deserializes sparse maps with a null as the middle entry"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc6NhYfVhYvZhY/RlYnl0ZXOjYWEFYWL2YWMGZnNob3J0c6NhYRkBAGFi9mFjGQEBaGludGVnZXJzo2FhAWFi9mFjAmVsb25nc6NhYRsAAADo1KUP/2Fi9mFjGwAAAOjUpQ/+ZmZsb2F0c6NhYfo/wAAAYWL2YWP6QCAAAGdkb3VibGVzo2Fh+kBgAABhYvZhY/pAkAAAZ3N0cmluZ3OjYWFjZm9vYWL2YWNjYmFyZWJsb2Jzo2FhQ2Zvb2Fi9mFjQ2Jhcmp0aW1lc3RhbXBzo2FhwRpf7mYAYWL2YWPBGl/vt4BlZW51bXOjYWFjRm9vYWL2YWNjQmFyaGludEVudW1zo2FhAWFi9mFjAg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: { a: true, b: null, c: false }
            bytes: { a: 5, b: null, c: 6 }
            shorts: { a: 256, b: null, c: 257 }
            integers: { a: 1, b: null, c: 2 }
            longs: { a: 999999999999, b: null, c: 999999999998 }
            floats: { a: 1.5, b: null, c: 2.5 }
            doubles: { a: 3.5, b: null, c: 4.5 }
            strings: { a: "foo", b: null, c: "bar" }
            blobs: { a: "foo", b: null, c: "bar" }
            timestamps: { a: 1609459200, b: null, c: 1609545600 }
            enums: { a: "Foo", b: null, c: "Bar" }
            intEnums: { a: 1, b: null, c: 2 }
        }
    }
    {
        id: "RpcV2CborSparseMapOfScalarsNullAtEndResponse"
        documentation: "Deserializes sparse maps with a null as the last entry"
        protocol: rpcv2Cbor
        code: 200
        body: "rGhib29sZWFuc6NhYfVhYvRhY/ZlYnl0ZXOjYWEFYWIGYWP2ZnNob3J0c6NhYRkBAGFiGQEBYWP2aGludGVnZXJzo2FhAWFiAmFj9mVsb25nc6NhYRsAAADo1KUP/2FiGwAAAOjUpQ/+YWP2ZmZsb2F0c6NhYfo/wAAAYWL6QCAAAGFj9mdkb3VibGVzo2Fh+kBgAABhYvpAkAAAYWP2Z3N0cmluZ3OjYWFjZm9vYWJjYmFyYWP2ZWJsb2Jzo2FhQ2Zvb2FiQ2JhcmFj9mp0aW1lc3RhbXBzo2FhwRpf7mYAYWLBGl/vt4BhY/ZlZW51bXOjYWFjRm9vYWJjQmFyYWP2aGludEVudW1zo2FhAWFiAmFj9g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: { a: true, b: false, c: null }
            bytes: { a: 5, b: 6, c: null }
            shorts: { a: 256, b: 257, c: null }
            integers: { a: 1, b: 2, c: null }
            longs: { a: 999999999999, b: 999999999998, c: null }
            floats: { a: 1.5, b: 2.5, c: null }
            doubles: { a: 3.5, b: 4.5, c: null }
            strings: { a: "foo", b: "bar", c: null }
            blobs: { a: "foo", b: "bar", c: null }
            timestamps: { a: 1609459200, b: 1609545600, c: null }
            enums: { a: "Foo", b: "Bar", c: null }
            intEnums: { a: 1, b: 2, c: null }
        }
    }
])

apply StructOfScalars @httpRequestTests([
    {
        id: "RpcV2CborStructOfScalarsPopulated"
        documentation: "Serializes a fully populated nested struct"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/StructOfScalars"
        body: "oWV2YWx1Za5tYm9vbGVhbk1lbWJlcvVqYnl0ZU1lbWJlcgVrc2hvcnRNZW1iZXIZAQBtaW50ZWdlck1lbWJlchkE0mpsb25nTWVtYmVyGwAAAOjUpQ//a2Zsb2F0TWVtYmVy+j/AAABsZG91YmxlTWVtYmVy+kAgAABsc3RyaW5nTWVtYmVyZWhlbGxvamJsb2JNZW1iZXJDZm9vbmRhdGVUaW1lTWVtYmVywRpf7xbwcmVwb2NoU2Vjb25kc01lbWJlcsEaYBog8m5odHRwRGF0ZU1lbWJlcsEaYEBqv2pzdHJpbmdFbnVtY0Zvb2dpbnRFbnVtAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
                dateTimeMember: 1609504496
                epochSecondsMember: 1612325106
                httpDateMember: 1614834367
                stringEnum: "Foo"
                intEnum: 1
            }
        }
    }
    {
        id: "RpcV2CborStructOfScalarsAllMembersUnset"
        tags: ["empty"]
        documentation: """
            Serializes a nested struct whose members are all unset as an empty CBOR map"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/StructOfScalars"
        body: "oWV2YWx1ZaA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {}
        }
    }
    {
        id: "RpcV2CborStructOfScalarsEmptyStruct"
        tags: ["empty"]
        documentation: """
            Serializes a member that targets a structure with no members as an empty CBOR map"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/StructOfScalars"
        body: "oWplbXB0eVZhbHVloA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            emptyValue: {}
        }
    }
])

apply StructOfScalars @httpResponseTests([
    {
        id: "RpcV2CborStructOfScalarsPopulatedResponse"
        documentation: "Deserializes a fully populated nested struct"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1Za5tYm9vbGVhbk1lbWJlcvVqYnl0ZU1lbWJlcgVrc2hvcnRNZW1iZXIZAQBtaW50ZWdlck1lbWJlchkE0mpsb25nTWVtYmVyGwAAAOjUpQ//a2Zsb2F0TWVtYmVy+j/AAABsZG91YmxlTWVtYmVy+kAgAABsc3RyaW5nTWVtYmVyZWhlbGxvamJsb2JNZW1iZXJDZm9vbmRhdGVUaW1lTWVtYmVywRpf7xbwcmVwb2NoU2Vjb25kc01lbWJlcsEaYBog8m5odHRwRGF0ZU1lbWJlcsEaYEBqv2pzdHJpbmdFbnVtY0Zvb2dpbnRFbnVtAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
                dateTimeMember: 1609504496
                epochSecondsMember: 1612325106
                httpDateMember: 1614834367
                stringEnum: "Foo"
                intEnum: 1
            }
        }
    }
    {
        id: "RpcV2CborStructOfScalarsAllMembersUnsetResponse"
        tags: ["empty"]
        documentation: "Deserializes a nested struct whose members are all absent"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {}
        }
    }
    {
        id: "RpcV2CborStructOfScalarsEmptyStructResponse"
        tags: ["empty"]
        documentation: "Deserializes a member that targets a structure with no members"
        protocol: rpcv2Cbor
        code: 200
        body: "oWplbXB0eVZhbHVloA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            emptyValue: {}
        }
    }
])

apply UnionOfScalars @httpRequestTests([
    {
        id: "RpcV2CborUnionOfScalarsStringSerialize"
        documentation: "Serializes union string variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFrc3RyaW5nVmFsdWVlaGVsbG8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { stringValue: "hello" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsBooleanSerialize"
        documentation: "Serializes union boolean variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFsYm9vbGVhblZhbHVl9Q=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { booleanValue: true }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsByteSerialize"
        documentation: "Serializes union byte variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFpYnl0ZVZhbHVlCQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { byteValue: 9 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsShortSerialize"
        documentation: "Serializes union short variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFqc2hvcnRWYWx1ZRkCAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { shortValue: 512 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsIntegerSerialize"
        documentation: "Serializes union integer variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFsaW50ZWdlclZhbHVlGCo="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { integerValue: 42 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsLongSerialize"
        documentation: "Serializes union long variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFpbG9uZ1ZhbHVlGwAAAOjUpQ//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { longValue: 999999999999 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsFloatSerialize"
        documentation: "Serializes union float variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFqZmxvYXRWYWx1Zfo/wAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { floatValue: 1.5 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsDoubleSerialize"
        documentation: "Serializes union double variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFrZG91YmxlVmFsdWX6QCAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsBlobSerialize"
        documentation: "Serializes union blob variant (base64 on wire)"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFpYmxvYlZhbHVlQ2Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { blobValue: "foo" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsTimestampSerialize"
        documentation: "Serializes union timestamp variant (epoch seconds on wire)"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFudGltZXN0YW1wVmFsdWXBGl/uZgA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { timestampValue: 1609459200 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsEnumSerialize"
        documentation: "Serializes union enum variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFpZW51bVZhbHVlY0Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { enumValue: "Foo" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsIntEnumSerialize"
        documentation: "Serializes union intEnum variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1ZaFsaW50RW51bVZhbHVlAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { intEnumValue: 1 }
        }
    }
])

apply UnionOfScalars @httpResponseTests([
    {
        id: "RpcV2CborUnionOfScalarsStringDeserialize"
        documentation: "Deserializes union string variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFrc3RyaW5nVmFsdWVlaGVsbG8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { stringValue: "hello" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsBooleanDeserialize"
        documentation: "Deserializes union boolean variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFsYm9vbGVhblZhbHVl9Q=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { booleanValue: true }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsByteDeserialize"
        documentation: "Deserializes union byte variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFpYnl0ZVZhbHVlCQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { byteValue: 9 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsShortDeserialize"
        documentation: "Deserializes union short variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFqc2hvcnRWYWx1ZRkCAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { shortValue: 512 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsIntegerDeserialize"
        documentation: "Deserializes union integer variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFsaW50ZWdlclZhbHVlGCo="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { integerValue: 42 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsLongDeserialize"
        documentation: "Deserializes union long variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFpbG9uZ1ZhbHVlGwAAAOjUpQ//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { longValue: 999999999999 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsFloatDeserialize"
        documentation: "Deserializes union float variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFqZmxvYXRWYWx1Zfo/wAAA"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { floatValue: 1.5 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsDoubleDeserialize"
        documentation: "Deserializes union double variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFrZG91YmxlVmFsdWX6QCAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsBlobDeserialize"
        documentation: "Deserializes union blob variant (base64 on wire)"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFpYmxvYlZhbHVlQ2Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { blobValue: "foo" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsTimestampDeserialize"
        documentation: "Deserializes union timestamp variant (epoch seconds on wire)"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFudGltZXN0YW1wVmFsdWXBGl/uZgA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { timestampValue: 1609459200 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsEnumDeserialize"
        documentation: "Deserializes union enum variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFpZW51bVZhbHVlY0Zvbw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { enumValue: "Foo" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsIntEnumDeserialize"
        documentation: "Deserializes union intEnum variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFsaW50RW51bVZhbHVlAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { intEnumValue: 1 }
        }
    }
])

apply UnionOfStruct @httpRequestTests([
    {
        id: "RpcV2CborUnionOfStructSerialize"
        documentation: "Serializes union struct variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfStruct"
        body: "oWV2YWx1ZaFrc3RydWN0VmFsdWWjbHN0cmluZ01lbWJlcmVoZWxsb21pbnRlZ2VyTWVtYmVyGCptYm9vbGVhbk1lbWJlcvU="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                structValue: { stringMember: "hello", integerMember: 42, booleanMember: true }
            }
        }
    }
])

apply UnionOfStruct @httpResponseTests([
    {
        id: "RpcV2CborUnionOfStructDeserialize"
        documentation: "Deserializes union struct variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFrc3RydWN0VmFsdWWjbHN0cmluZ01lbWJlcmVoZWxsb21pbnRlZ2VyTWVtYmVyGCptYm9vbGVhbk1lbWJlcvU="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                structValue: { stringMember: "hello", integerMember: 42, booleanMember: true }
            }
        }
    }
])

apply UnionOfList @httpRequestTests([
    {
        id: "RpcV2CborUnionOfListSerialize"
        documentation: "Serializes union list variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfList"
        body: "oWV2YWx1ZaFpbGlzdFZhbHVlg2FhYWJhYw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                listValue: ["a", "b", "c"]
            }
        }
    }
])

apply UnionOfList @httpResponseTests([
    {
        id: "RpcV2CborUnionOfListDeserialize"
        documentation: "Deserializes union list variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFpbGlzdFZhbHVlg2FhYWJhYw=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                listValue: ["a", "b", "c"]
            }
        }
    }
])

apply UnionOfMap @httpRequestTests([
    {
        id: "RpcV2CborUnionOfMapSerialize"
        documentation: "Serializes union map variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfMap"
        body: "oWV2YWx1ZaFobWFwVmFsdWWiYmsxYnYxYmsyYnYy"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                mapValue: { k1: "v1", k2: "v2" }
            }
        }
    }
])

apply UnionOfMap @httpResponseTests([
    {
        id: "RpcV2CborUnionOfMapDeserialize"
        documentation: "Deserializes union map variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFobWFwVmFsdWWiYmsxYnYxYmsyYnYy"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                mapValue: { k1: "v1", k2: "v2" }
            }
        }
    }
])

apply UnionOfUnion @httpRequestTests([
    {
        id: "RpcV2CborUnionOfUnionSerialize"
        documentation: "Serializes union containing another union"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfUnion"
        body: "oWV2YWx1ZaFqdW5pb25WYWx1ZaFrc3RyaW5nVmFsdWVmbmVzdGVk"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                unionValue: { stringValue: "nested" }
            }
        }
    }
])

apply UnionOfUnion @httpResponseTests([
    {
        id: "RpcV2CborUnionOfUnionDeserialize"
        documentation: "Deserializes union containing another union"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFqdW5pb25WYWx1ZaFrc3RyaW5nVmFsdWVmbmVzdGVk"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                unionValue: { stringValue: "nested" }
            }
        }
    }
])

apply ListOfStructs @httpRequestTests([
    {
        id: "RpcV2CborListOfStructsSerialize"
        documentation: "Serializes a list of structs"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfStructs"
        body: "oWZ2YWx1ZXOCo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1o2xzdHJpbmdNZW1iZXJjYmFybWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL0"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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

apply ListOfStructs @httpResponseTests([
    {
        id: "RpcV2CborListOfStructsDeserialize"
        documentation: "Deserializes a list of structs"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOCo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1o2xzdHJpbmdNZW1iZXJjYmFybWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL0"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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

apply ListOfMaps @httpRequestTests([
    {
        id: "RpcV2CborListOfMapsSerialize"
        documentation: "Serializes lists of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfMaps"
        body: "p2hib29sZWFuc4KiYmsx9WJrMvSjYmsz9GJrNPViazX1aGludGVnZXJzgqJiazEBYmsyAqNiazMDYms0BGJrNQVnc3RyaW5nc4KiYmsxYWFiazJhYqNiazNhY2JrNGFkYms1YWVlYmxvYnOComJrMUNmb29iazJDYmFyo2JrM0NiYXpiazRDcXV4Yms1RHF1dXhqdGltZXN0YW1wc4KiYmsxwRpf7w2QYmsywRpf8F8Qo2JrM8EaX/GwkGJrNMEaX/MCEGJrNcEaX/RTkGVlbnVtc4KiYmsxY0Zvb2JrMmNCYXKjYmszY0JhemJrNGNGb29iazVjQmFyaGludEVudW1zgqJiazEBYmsyAqNiazMDYms0AWJrNQI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
                    k1: 1609502096
                    k2: 1609588496
                }
                {
                    k3: 1609674896
                    k4: 1609761296
                    k5: 1609847696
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

apply ListOfMaps @httpResponseTests([
    {
        id: "RpcV2CborListOfMapsDeserialize"
        documentation: "Deserializes lists of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc4KiYmsx9WJrMvSjYmsz9GJrNPViazX1aGludGVnZXJzgqJiazEBYmsyAqNiazMDYms0BGJrNQVnc3RyaW5nc4KiYmsxYWFiazJhYqNiazNhY2JrNGFkYms1YWVlYmxvYnOComJrMUNmb29iazJDYmFyo2JrM0NiYXpiazRDcXV4Yms1RHF1dXhqdGltZXN0YW1wc4KiYmsxwRpf7w2QYmsywRpf8F8Qo2JrM8EaX/GwkGJrNMEaX/MCEGJrNcEaX/RTkGVlbnVtc4KiYmsxY0Zvb2JrMmNCYXKjYmszY0JhemJrNGNGb29iazVjQmFyaGludEVudW1zgqJiazEBYmsyAqNiazMDYms0AWJrNQI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
                    k1: 1609502096
                    k2: 1609588496
                }
                {
                    k3: 1609674896
                    k4: 1609761296
                    k5: 1609847696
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

apply ListOfLists @httpRequestTests([
    {
        id: "RpcV2CborListOfListsSerialize"
        documentation: "Serializes lists of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfLists"
        body: "p2hib29sZWFuc4KC9fSD9PX1aGludGVnZXJzgoIBAoMDBAVnc3RyaW5nc4KCYWFhYoNhY2FkYWVlYmxvYnOCgkNmb29DYmFyg0NiYXpDcXV4RHF1dXhqdGltZXN0YW1wc4KCwRpf7w2QwRpf8F8Qg8EaX/GwkMEaX/MCEMEaX/RTkGVlbnVtc4KCY0Zvb2NCYXKDY0JhemNGb29jQmFyaGludEVudW1zgoIBAoMDAQI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
                [1609502096, 1609588496]
                [1609674896, 1609761296, 1609847696]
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

apply ListOfLists @httpResponseTests([
    {
        id: "RpcV2CborListOfListsDeserialize"
        documentation: "Deserializes lists of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc4KC9fSD9PX1aGludGVnZXJzgoIBAoMDBAVnc3RyaW5nc4KCYWFhYoNhY2FkYWVlYmxvYnOCgkNmb29DYmFyg0NiYXpDcXV4RHF1dXhqdGltZXN0YW1wc4KCwRpf7w2QwRpf8F8Qg8EaX/GwkMEaX/MCEMEaX/RTkGVlbnVtc4KCY0Zvb2NCYXKDY0JhemNGb29jQmFyaGludEVudW1zgoIBAoMDAQI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
                [1609502096, 1609588496]
                [1609674896, 1609761296, 1609847696]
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

apply ListOfUnions @httpRequestTests([
    {
        id: "RpcV2CborListOfUnionsSerialize"
        documentation: "Serializes a list of unions with different variants"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfUnions"
        body: "oWZ2YWx1ZXOCoWtzdHJpbmdWYWx1ZWVoZWxsb6FsaW50ZWdlclZhbHVlGCo="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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

apply ListOfUnions @httpResponseTests([
    {
        id: "RpcV2CborListOfUnionsDeserialize"
        documentation: "Deserializes a list of unions with different variants"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOCoWtzdHJpbmdWYWx1ZWVoZWxsb6FsaW50ZWdlclZhbHVlGCo="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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

apply MapOfStructs @httpRequestTests([
    {
        id: "RpcV2CborMapOfStructsSerialize"
        documentation: "Serializes a map of structs"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfStructs"
        body: "oWZ2YWx1ZXOiZWZpcnN0o2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1ZnNlY29uZKNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: {
                first: { stringMember: "foo", integerMember: 1, booleanMember: true }
                second: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply MapOfStructs @httpResponseTests([
    {
        id: "RpcV2CborMapOfStructsDeserialize"
        documentation: "Deserializes a map of structs"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOiZWZpcnN0o2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1ZnNlY29uZKNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: {
                first: { stringMember: "foo", integerMember: 1, booleanMember: true }
                second: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply MapOfMaps @httpRequestTests([
    {
        id: "RpcV2CborMapOfMapsSerialize"
        documentation: "Serializes maps of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfMaps"
        body: "p2hib29sZWFuc6JlZmlyc3SiYmsx9WJrMvRmc2Vjb25ko2JrM/RiazT1Yms19WhpbnRlZ2Vyc6JlZmlyc3SiYmsxAWJrMgJmc2Vjb25ko2JrMwNiazQEYms1BWdzdHJpbmdzomVmaXJzdKJiazFhYWJrMmFiZnNlY29uZKNiazNhY2JrNGFkYms1YWVlYmxvYnOiZWZpcnN0omJrMUNmb29iazJDYmFyZnNlY29uZKNiazNDYmF6Yms0Q3F1eGJrNURxdXV4anRpbWVzdGFtcHOiZWZpcnN0omJrMcEaX+8NkGJrMsEaX/BfEGZzZWNvbmSjYmszwRpf8bCQYms0wRpf8wIQYms1wRpf9FOQZWVudW1zomVmaXJzdKJiazFjRm9vYmsyY0JhcmZzZWNvbmSjYmszY0JhemJrNGNGb29iazVjQmFyaGludEVudW1zomVmaXJzdKJiazEBYmsyAmZzZWNvbmSjYmszA2JrNAFiazUC"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
                first: { k1: 1609502096, k2: 1609588496 }
                second: { k3: 1609674896, k4: 1609761296, k5: 1609847696 }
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

apply MapOfMaps @httpResponseTests([
    {
        id: "RpcV2CborMapOfMapsDeserialize"
        documentation: "Deserializes maps of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc6JlZmlyc3SiYmsx9WJrMvRmc2Vjb25ko2JrM/RiazT1Yms19WhpbnRlZ2Vyc6JlZmlyc3SiYmsxAWJrMgJmc2Vjb25ko2JrMwNiazQEYms1BWdzdHJpbmdzomVmaXJzdKJiazFhYWJrMmFiZnNlY29uZKNiazNhY2JrNGFkYms1YWVlYmxvYnOiZWZpcnN0omJrMUNmb29iazJDYmFyZnNlY29uZKNiazNDYmF6Yms0Q3F1eGJrNURxdXV4anRpbWVzdGFtcHOiZWZpcnN0omJrMcEaX+8NkGJrMsEaX/BfEGZzZWNvbmSjYmszwRpf8bCQYms0wRpf8wIQYms1wRpf9FOQZWVudW1zomVmaXJzdKJiazFjRm9vYmsyY0JhcmZzZWNvbmSjYmszY0JhemJrNGNGb29iazVjQmFyaGludEVudW1zomVmaXJzdKJiazEBYmsyAmZzZWNvbmSjYmszA2JrNAFiazUC"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
                first: { k1: 1609502096, k2: 1609588496 }
                second: { k3: 1609674896, k4: 1609761296, k5: 1609847696 }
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

apply MapOfLists @httpRequestTests([
    {
        id: "RpcV2CborMapOfListsSerialize"
        documentation: "Serializes maps of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfLists"
        body: "p2hib29sZWFuc6JlZmlyc3SC9fRmc2Vjb25kg/T19WhpbnRlZ2Vyc6JlZmlyc3SCAQJmc2Vjb25kgwMEBWdzdHJpbmdzomVmaXJzdIJhYWFiZnNlY29uZINhY2FkYWVlYmxvYnOiZWZpcnN0gkNmb29DYmFyZnNlY29uZINDYmF6Q3F1eERxdXV4anRpbWVzdGFtcHOiZWZpcnN0gsEaX+8NkMEaX/BfEGZzZWNvbmSDwRpf8bCQwRpf8wIQwRpf9FOQZWVudW1zomVmaXJzdIJjRm9vY0JhcmZzZWNvbmSDY0JhemNGb29jQmFyaGludEVudW1zomVmaXJzdIIBAmZzZWNvbmSDAwEC"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
                first: [1609502096, 1609588496]
                second: [1609674896, 1609761296, 1609847696]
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

apply MapOfLists @httpResponseTests([
    {
        id: "RpcV2CborMapOfListsDeserialize"
        documentation: "Deserializes maps of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc6JlZmlyc3SC9fRmc2Vjb25kg/T19WhpbnRlZ2Vyc6JlZmlyc3SCAQJmc2Vjb25kgwMEBWdzdHJpbmdzomVmaXJzdIJhYWFiZnNlY29uZINhY2FkYWVlYmxvYnOiZWZpcnN0gkNmb29DYmFyZnNlY29uZINDYmF6Q3F1eERxdXV4anRpbWVzdGFtcHOiZWZpcnN0gsEaX+8NkMEaX/BfEGZzZWNvbmSDwRpf8bCQwRpf8wIQwRpf9FOQZWVudW1zomVmaXJzdIJjRm9vY0JhcmZzZWNvbmSDY0JhemNGb29jQmFyaGludEVudW1zomVmaXJzdIIBAmZzZWNvbmSDAwEC"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
                first: [1609502096, 1609588496]
                second: [1609674896, 1609761296, 1609847696]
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

apply MapOfUnions @httpRequestTests([
    {
        id: "RpcV2CborMapOfUnionsSerialize"
        documentation: "Serializes a map of unions with different variants"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfUnions"
        body: "oWZ2YWx1ZXOiZWZpcnN0oWtzdHJpbmdWYWx1ZWVoZWxsb2ZzZWNvbmShbGludGVnZXJWYWx1ZRgq"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: {
                first: { stringValue: "hello" }
                second: { integerValue: 42 }
            }
        }
    }
])

apply MapOfUnions @httpResponseTests([
    {
        id: "RpcV2CborMapOfUnionsDeserialize"
        documentation: "Deserializes a map of unions with different variants"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOiZWZpcnN0oWtzdHJpbmdWYWx1ZWVoZWxsb2ZzZWNvbmShbGludGVnZXJWYWx1ZRgq"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: {
                first: { stringValue: "hello" }
                second: { integerValue: 42 }
            }
        }
    }
])

apply SparseListOfStructs @httpRequestTests([
    {
        id: "RpcV2CborSparseListOfStructsNullAtStart"
        documentation: "Serializes a sparse list with a null as the first element"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfStructs"
        body: "oWZ2YWx1ZXOD9qNsc3RyaW5nTWVtYmVyY2Zvb21pbnRlZ2VyTWVtYmVyAW1ib29sZWFuTWVtYmVy9aNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: [
                null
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
    {
        id: "RpcV2CborSparseListOfStructsNullInMiddle"
        documentation: "Serializes a sparse list with a null as the middle element"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfStructs"
        body: "oWZ2YWx1ZXODo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL19qNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                null
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
    {
        id: "RpcV2CborSparseListOfStructsNullAtEnd"
        documentation: "Serializes a sparse list with a null as the last element"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfStructs"
        body: "oWZ2YWx1ZXODo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1o2xzdHJpbmdNZW1iZXJjYmFybWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL09g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
                null
            ]
        }
    }
])

apply SparseListOfStructs @httpResponseTests([
    {
        id: "RpcV2CborSparseListOfStructsNullAtStartResponse"
        documentation: "Deserializes a sparse list with a null as the first element"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOD9qNsc3RyaW5nTWVtYmVyY2Zvb21pbnRlZ2VyTWVtYmVyAW1ib29sZWFuTWVtYmVy9aNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: [
                null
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
    {
        id: "RpcV2CborSparseListOfStructsNullInMiddleResponse"
        documentation: "Deserializes a sparse list with a null as the middle element"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXODo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL19qNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                null
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
    {
        id: "RpcV2CborSparseListOfStructsNullAtEndResponse"
        documentation: "Deserializes a sparse list with a null as the last element"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXODo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1o2xzdHJpbmdNZW1iZXJjYmFybWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL09g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
                null
            ]
        }
    }
])

apply SparseMapOfStructs @httpRequestTests([
    {
        id: "RpcV2CborSparseMapOfStructsNullAtStart"
        documentation: "Serializes a sparse map with a null as the first entry"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfStructs"
        body: "oWZ2YWx1ZXOjYWH2YWKjbHN0cmluZ01lbWJlcmNmb29taW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVhY6Nsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: {
                a: null
                b: { stringMember: "foo", integerMember: 1, booleanMember: true }
                c: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
    {
        id: "RpcV2CborSparseMapOfStructsNullInMiddle"
        documentation: "Serializes a sparse map with a null as the middle entry"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfStructs"
        body: "oWZ2YWx1ZXOjYWGjbHN0cmluZ01lbWJlcmNmb29taW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVhYvZhY6Nsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: {
                a: { stringMember: "foo", integerMember: 1, booleanMember: true }
                b: null
                c: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
    {
        id: "RpcV2CborSparseMapOfStructsNullAtEnd"
        documentation: "Serializes a sparse map with a null as the last entry"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfStructs"
        body: "oWZ2YWx1ZXOjYWGjbHN0cmluZ01lbWJlcmNmb29taW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVhYqNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9GFj9g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            values: {
                a: { stringMember: "foo", integerMember: 1, booleanMember: true }
                b: { stringMember: "bar", integerMember: 2, booleanMember: false }
                c: null
            }
        }
    }
])

apply SparseMapOfStructs @httpResponseTests([
    {
        id: "RpcV2CborSparseMapOfStructsNullAtStartResponse"
        documentation: "Deserializes a sparse map with a null as the first entry"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOjYWH2YWKjbHN0cmluZ01lbWJlcmNmb29taW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVhY6Nsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: {
                a: null
                b: { stringMember: "foo", integerMember: 1, booleanMember: true }
                c: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
    {
        id: "RpcV2CborSparseMapOfStructsNullInMiddleResponse"
        documentation: "Deserializes a sparse map with a null as the middle entry"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOjYWGjbHN0cmluZ01lbWJlcmNmb29taW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVhYvZhY6Nsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9A=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: {
                a: { stringMember: "foo", integerMember: 1, booleanMember: true }
                b: null
                c: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
    {
        id: "RpcV2CborSparseMapOfStructsNullAtEndResponse"
        documentation: "Deserializes a sparse map with a null as the last entry"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOjYWGjbHN0cmluZ01lbWJlcmNmb29taW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVhYqNsc3RyaW5nTWVtYmVyY2Jhcm1pbnRlZ2VyTWVtYmVyAm1ib29sZWFuTWVtYmVy9GFj9g=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            values: {
                a: { stringMember: "foo", integerMember: 1, booleanMember: true }
                b: { stringMember: "bar", integerMember: 2, booleanMember: false }
                c: null
            }
        }
    }
])

apply RecursiveStruct @httpRequestTests([
    {
        id: "RpcV2CborRecursiveStructTwoLevelsDeep"
        documentation: "Serializes recursive struct two levels deep via recursiveMember"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/RecursiveStruct"
        body: "oWV2YWx1ZaJsc3RyaW5nTWVtYmVyZmxldmVsMW9yZWN1cnNpdmVNZW1iZXKhbHN0cmluZ01lbWJlcmZsZXZlbDI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                stringMember: "level1"
                recursiveMember: { stringMember: "level2" }
            }
        }
    }
    {
        id: "RpcV2CborRecursiveStructViaList"
        documentation: "Serializes recursive struct via list"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/RecursiveStruct"
        body: "oWV2YWx1ZaFtcmVjdXJzaXZlTGlzdIKhbHN0cmluZ01lbWJlcmdpbkxpc3QxoWxzdHJpbmdNZW1iZXJnaW5MaXN0Mg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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
        id: "RpcV2CborRecursiveStructViaMap"
        documentation: "Serializes recursive struct via map"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/RecursiveStruct"
        body: "oWV2YWx1ZaFscmVjdXJzaXZlTWFwomRrZXkxoWxzdHJpbmdNZW1iZXJmaW5NYXAxZGtleTKhbHN0cmluZ01lbWJlcmZpbk1hcDI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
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

apply RecursiveStruct @httpResponseTests([
    {
        id: "RpcV2CborRecursiveStructTwoLevelsDeepDeserialize"
        documentation: "Deserializes recursive struct two levels deep via recursiveMember"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaJsc3RyaW5nTWVtYmVyZmxldmVsMW9yZWN1cnNpdmVNZW1iZXKhbHN0cmluZ01lbWJlcmZsZXZlbDI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                stringMember: "level1"
                recursiveMember: { stringMember: "level2" }
            }
        }
    }
    {
        id: "RpcV2CborRecursiveStructViaListDeserialize"
        documentation: "Deserializes recursive struct via list"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFtcmVjdXJzaXZlTGlzdIKhbHN0cmluZ01lbWJlcmdpbkxpc3QxoWxzdHJpbmdNZW1iZXJnaW5MaXN0Mg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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
        id: "RpcV2CborRecursiveStructViaMapDeserialize"
        documentation: "Deserializes recursive struct via map"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFscmVjdXJzaXZlTWFwomRrZXkxoWxzdHJpbmdNZW1iZXJmaW5NYXAxZGtleTKhbHN0cmluZ01lbWJlcmZpbk1hcDI="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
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

apply RecursiveUnion @httpRequestTests([
    {
        id: "RpcV2CborRecursiveUnionDirectRecursion"
        documentation: "Serializes recursive union two levels deep"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/RecursiveUnion"
        body: "oWV2YWx1ZaFucmVjdXJzaXZlVmFsdWWha3N0cmluZ1ZhbHVlZm5lc3RlZA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                recursiveValue: { stringValue: "nested" }
            }
        }
    }
    {
        id: "RpcV2CborRecursiveUnionThroughStruct"
        documentation: "Serializes recursive union through struct"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/RecursiveUnion"
        body: "oWV2YWx1ZaFrc3RydWN0VmFsdWWhZXZhbHVloWtzdHJpbmdWYWx1ZWRkZWVw"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                structValue: {
                    value: { stringValue: "deep" }
                }
            }
        }
    }
])

apply RecursiveUnion @httpResponseTests([
    {
        id: "RpcV2CborRecursiveUnionDirectRecursionDeserialize"
        documentation: "Deserializes recursive union two levels deep"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFucmVjdXJzaXZlVmFsdWWha3N0cmluZ1ZhbHVlZm5lc3RlZA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                recursiveValue: { stringValue: "nested" }
            }
        }
    }
    {
        id: "RpcV2CborRecursiveUnionThroughStructDeserialize"
        documentation: "Deserializes recursive union through struct"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaFrc3RydWN0VmFsdWWhZXZhbHVloWtzdHJpbmdWYWx1ZWRkZWVw"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                structValue: {
                    value: { stringValue: "deep" }
                }
            }
        }
    }
])

apply EmptyInputOutput @httpRequestTests([
    {
        id: "RpcV2CborEmptyInputOutputSerialize"
        documentation: "Serializes empty input as empty CBOR map"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/EmptyInputOutput"
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {}
    }
    {
        id: "RpcV2CborEmptyInputOutputServerAllowsEmptyBody"
        tags: ["absent-request-body"]
        documentation: """
            Servers accept an empty body for an operation with an empty input
            structure, the request counterpart to clients accepting an empty
            response body"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/EmptyInputOutput"
        body: ""
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "server"
        params: {}
    }
])

apply EmptyInputOutput @httpResponseTests([
    {
        id: "RpcV2CborEmptyInputOutputDeserialize"
        documentation: "Deserializes empty CBOR map body"
        protocol: rpcv2Cbor
        code: 200
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {}
    }
    {
        id: "RpcV2CborEmptyInputOutputDeserializeEmptyBody"
        tags: ["absent-response-body"]
        documentation: "Deserializes empty string body as valid empty output"
        protocol: rpcv2Cbor
        code: 200
        body: ""
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {}
    }
])

apply NoInputOutput @httpRequestTests([
    {
        id: "RpcV2CborNoInputOutputSerialize"
        documentation: """
            Sends no body at all for an operation whose input targets the Unit
            shape, and omits Content-Type accordingly"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NoInputOutput"
        body: ""
        headers: { "smithy-protocol": "rpc-v2-cbor", Accept: "application/cbor" }
        forbidHeaders: ["Content-Type", "X-Amz-Target", "X-Amzn-Target"]
        params: {}
    }
])

apply NoInputOutput @httpResponseTests([
    {
        id: "RpcV2CborNoInputOutputDeserialize"
        documentation: """
            Sends no body at all for an operation whose output targets the Unit
            shape, and omits Content-Type accordingly"""
        protocol: rpcv2Cbor
        code: 200
        body: ""
        headers: { "smithy-protocol": "rpc-v2-cbor" }
        forbidHeaders: ["Content-Type"]
        params: {}
    }
    {
        id: "RpcV2CborNoInputOutputDeserializeEmptyObject"
        documentation: """
            Accepts an empty CBOR map for an operation whose output targets
            the Unit shape"""
        protocol: rpcv2Cbor
        code: 200
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {}
        appliesTo: "client"
    }
])

apply SimpleError @httpResponseTests([
    {
        id: "RpcV2CborSimpleErrorDeserialize"
        documentation: "Deserializes simple client error with __type discrimination"
        protocol: rpcv2Cbor
        code: 400
        body: "omZfX3R5cGV4J3NtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNTaW1wbGVFcnJvcmdtZXNzYWdlZG9vcHM="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "oops" }
    }
])

apply ComplexError @httpResponseTests([
    {
        id: "RpcV2CborComplexErrorDeserialize"
        documentation: "Deserializes complex server error with nested struct"
        protocol: rpcv2Cbor
        code: 500
        body: "pGZfX3R5cGV4KHNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNDb21wbGV4RXJyb3JnbWVzc2FnZXRzb21ldGhpbmcgd2VudCB3cm9uZ2Rjb2RlGCpmbmVzdGVkomxzdHJpbmdNZW1iZXJrbmVzdGVkVmFsdWVtaW50ZWdlck1lbWJlchhj"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            message: "something went wrong"
            code: 42
            nested: { stringMember: "nestedValue", integerMember: 99 }
        }
    }
])
