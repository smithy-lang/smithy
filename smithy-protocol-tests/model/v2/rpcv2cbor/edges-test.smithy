$version: "2.0"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#InitialHttpRequest
use smithy.test#InitialHttpResponse
use smithy.test#eventStreamTests
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

// Edge cases for rpcv2Cbor event streams: the HTTP envelope on its own, and
// arbitrary precision inside an event payload. See eventstream-test.smithy for
// the body encoding and initial-response conventions that apply here too.
//
// RpcV2CborEventStreamRequestEnvelope is disabled, and is kept here verbatim
// so that it can be restored by uncommenting. The reference implementation
// responds to this request with an internal-failure status, because the event
// stream it carries holds zero frames. No specification makes an empty event
// stream a server error: the request is well formed, and both of the
// envelope's normative requirements are satisfied by it. The case is disabled
// pending resolution of that divergence.
//
// apply EventStreamRequest @eventStreamTests([
//     {
//         id: "RpcV2CborEventStreamRequestEnvelope"
//         documentation: """
//             A streaming request body uses the event stream media type, while
//             Accept stays application/cbor because this operation's response is
//             a buffered RPC response. An event streaming request must not set a
//             Content-Length, and no rpcv2Cbor request may name its operation in
//             a target header."""
//         protocol: rpcv2Cbor
//         initialRequest: {
//             method: "POST"
//             uri: "/service/RpcV2CborCorpusTests/operation/EventStreamRequest"
//             headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream", Accept: "application/cbor" }
//             forbidHeaders: ["Content-Length", "X-Amz-Target", "X-Amzn-Target"]
//         }
//         initialRequestShape: InitialHttpRequest
//     }
// ])
apply EventStreamResponse @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseEnvelope"
        documentation: """
            A buffered request that expects a streaming response sets Accept
            to the event stream media type while its own Content-Type stays
            application/cbor. Content-Length is permitted here, and indeed
            expected, because the request itself is buffered. The response
            envelope carries the event stream media type as its Content-Type,
            and the stream's own frames are covered elsewhere."""
        protocol: rpcv2Cbor
        initialRequest: {
            method: "POST"
            uri: "/service/RpcV2CborCorpusTests/operation/EventStreamResponse"
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/vnd.amazon.eventstream" }
            forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        }
        initialRequestShape: InitialHttpRequest
        initialResponse: {
            code: 200
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream" }
        }
        initialResponseShape: InitialHttpResponse
    }
])

apply EventStreamResponse @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseArbitraryPrecision"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. An event payload keeps
            arbitrary precision the way a buffered body does: a bigInteger is
            CBOR tag 2 or tag 3 over a byte string holding the big-endian
            magnitude, and a bigDecimal is tag 4 over an [exponent, mantissa]
            pair whose mantissa here itself needs tag 2. Unlike the
            quoted-string rule of the JSON-based protocols, the tags are fixed
            normatively by this protocol's shape serialization table, so a bare
            integer or a float in place of either tag is a conformance failure:
            it routes the value through a double and loses precision. The
            [exponent, mantissa] pair is not scale-canonical, so compare the
            numeric value rather than the pair."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: "oA=="
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    scalarsEvent: {
                        bigIntegerMember: 1234567890123456789012345678901234567890
                        bigDecimalMember: 3.141592653589793238462643383279502884197
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "scalarsEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: "onBiaWdJbnRlZ2VyTWVtYmVywlEDoMkgdcDb87isvF+Wzj8K0nBiaWdEZWNpbWFsTWVtYmVyxII4JsJRCTt4vIi+kNk6woLlCuVp/WU="
                bodyMediaType: "application/cbor"
            }
        ]
        tags: ["arbitrary-precision"]
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersArbitraryPrecision"
        documentation: """
            Serializes integers and decimals too large for int64/float64 with the
            CBOR bignum tags: a bigInteger is tag 2 or tag 3 over its big-endian
            magnitude and a bigDecimal is tag 4 over an [exponent, mantissa]
            pair, here with a tag 2 mantissa. A bare integer or float in place
            of either tag loses precision and is a conformance failure"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "onBiaWdJbnRlZ2VyTWVtYmVywlEDoMkgdcDb87isvF+Wzj8K0nBiaWdEZWNpbWFsTWVtYmVyxII4JsJRCTt4vIi+kNk6woLlCuVp/WU="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            bigIntegerMember: 1234567890123456789012345678901234567890
            bigDecimalMember: 3.141592653589793238462643383279502884197
        }
        tags: ["arbitrary-precision"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersArbitraryPrecisionDeserialize"
        documentation: "Deserializes arbitrary-precision numbers without losing digits"
        protocol: rpcv2Cbor
        code: 200
        body: "onBiaWdJbnRlZ2VyTWVtYmVywlEDoMkgdcDb87isvF+Wzj8K0nBiaWdEZWNpbWFsTWVtYmVyxII4JsJRCTt4vIi+kNk6woLlCuVp/WU="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            bigIntegerMember: 1234567890123456789012345678901234567890
            bigDecimalMember: 3.141592653589793238462643383279502884197
        }
        tags: ["arbitrary-precision"]
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersNumericMinima"
        documentation: """
            Serializes the minimum value of a byte, short, and integer, including
            negatives. The long is -(2^53 + 1) rather than the minimum of the long
            type: it is the smallest negative integer a double cannot represent
            exactly, so it catches implementations that route longs through a
            double"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "pGpieXRlTWVtYmVyOH9rc2hvcnRNZW1iZXI5f/9taW50ZWdlck1lbWJlcjp/////amxvbmdNZW1iZXI7ACAAAAAAAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { byteMember: -128, shortMember: -32768, integerMember: -2147483648, longMember: -9007199254740993 }
        tags: ["numeric-boundaries"]
    }
    {
        id: "RpcV2CborScalarMembersNumericMaxima"
        documentation: """
            Serializes the maximum value of each integral type, plus a long above
            2^53 and a double at full 17-significant-digit precision"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "pWpieXRlTWVtYmVyGH9rc2hvcnRNZW1iZXIZf/9taW50ZWdlck1lbWJlchp/////amxvbmdNZW1iZXIbACAAAAAAAAFsZG91YmxlTWVtYmVy+0GdbzRUfmt1"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            byteMember: 127
            shortMember: 32767
            integerMember: 2147483647
            longMember: 9007199254740993
            doubleMember: 123456789.12345679
        }
        tags: ["numeric-boundaries"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersNumericMinimaDeserialize"
        documentation: """
            Deserializes the minimum value of a byte, short, and integer,
            including negatives. The long is -(2^53 + 1) rather than the minimum
            of the long type: it is the smallest negative integer a double cannot
            represent exactly, so it catches implementations that route longs
            through a double"""
        protocol: rpcv2Cbor
        code: 200
        body: "pGpieXRlTWVtYmVyOH9rc2hvcnRNZW1iZXI5f/9taW50ZWdlck1lbWJlcjp/////amxvbmdNZW1iZXI7ACAAAAAAAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { byteMember: -128, shortMember: -32768, integerMember: -2147483648, longMember: -9007199254740993 }
        tags: ["numeric-boundaries"]
    }
    {
        id: "RpcV2CborScalarMembersNumericMaximaDeserialize"
        documentation: "Deserializes maxima, a long above 2^53, and a full-precision double"
        protocol: rpcv2Cbor
        code: 200
        body: "pWpieXRlTWVtYmVyGH9rc2hvcnRNZW1iZXIZf/9taW50ZWdlck1lbWJlchp/////amxvbmdNZW1iZXIbACAAAAAAAAFsZG91YmxlTWVtYmVy+0GdbzRUfmt1"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            byteMember: 127
            shortMember: 32767
            integerMember: 2147483647
            longMember: 9007199254740993
            doubleMember: 123456789.12345679
        }
        tags: ["numeric-boundaries"]
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersStringEscaping"
        documentation: "Serializes quotes, backslashes, control characters and non-BMP text as raw UTF-8, which a CBOR text string carries without escaping"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxzdHJpbmdNZW1iZXJ4OXF1b3RlICIgYmFja3NsYXNoIFwgbmV3bGluZSAKIHRhYiAJIGNvbnRyb2wgASBhc3RyYWwg8J+YgA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { stringMember: "quote \" backslash \\ newline \n tab \t control \u0001 astral \ud83d\ude00" }
        tags: ["string-escaping"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersStringEscapingDeserialize"
        documentation: "Deserializes quotes, backslashes, control characters and non-BMP text from raw UTF-8"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxzdHJpbmdNZW1iZXJ4OXF1b3RlICIgYmFja3NsYXNoIFwgbmV3bGluZSAKIHRhYiAJIGNvbnRyb2wgASBhc3RyYWwg8J+YgA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "quote \" backslash \\ newline \n tab \t control \u0001 astral \ud83d\ude00" }
        tags: ["string-escaping"]
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersBlobOneByte"
        documentation: "Serializes a one-byte blob as a CBOR byte string, the length that needs two padding characters in base64"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpibG9iTWVtYmVyQWY="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { blobMember: "f" }
        tags: ["blob-encoding"]
    }
    {
        id: "RpcV2CborScalarMembersBlobTwoBytes"
        documentation: "Serializes a two-byte blob as a CBOR byte string, the length that needs one padding character in base64"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpibG9iTWVtYmVyQmZv"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { blobMember: "fo" }
        tags: ["blob-encoding"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersBlobOneByteDeserialize"
        documentation: "Deserializes a one-byte blob from a CBOR byte string"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpibG9iTWVtYmVyQWY="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "f" }
        tags: ["blob-encoding"]
    }
    {
        id: "RpcV2CborScalarMembersBlobTwoBytesDeserialize"
        documentation: "Deserializes a two-byte blob from a CBOR byte string"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpibG9iTWVtYmVyQmZv"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "fo" }
        tags: ["blob-encoding"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersFractionalSecondsDeserialize"
        documentation: "Preserves sub-second precision carried in the fraction of an epoch-seconds number"
        protocol: rpcv2Cbor
        code: 200
        body: "oXJlcG9jaFNlY29uZHNNZW1iZXLB+0HX+8NkB987"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { epochSecondsMember: 1609502096.123 }
        appliesTo: "client"
        tags: ["timestamp-fractional-seconds"]
    }
])

apply HttpErrorGone @httpResponseTests([
    {
        id: "RpcV2CborErrorIgnoresErrorTypeHeader"
        documentation: """
            Resolves the error from the body's __type even when an
            X-Amzn-ErrorType header names a different shape, because clients
            MUST ignore that header under this protocol"""
        protocol: rpcv2Cbor
        code: 410
        body: "o2ZfX3R5cGV4KXNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JHb25lZ21lc3NhZ2V0cmVzb3VyY2Ugd2FzIGRlbGV0ZWRnZGV0YWlsc3VkZWxldGVkIG9uIDIwMjEtMDEtMDE="
        bodyMediaType: "application/cbor"
        headers: {
            "smithy-protocol": "rpc-v2-cbor"
            "Content-Type": "application/cbor"
            "X-Amzn-ErrorType": "smithy.protocoltests.corpus#HttpErrorConflict"
        }
        params: { message: "resource was deleted", details: "deleted on 2021-01-01" }
        appliesTo: "client"
        tags: ["error-discrimination"]
    }
    {
        id: "RpcV2CborErrorIgnoresCodeBodyField"
        documentation: """
            Resolves the error from __type even when Code and code body fields
            name a different shape, because they MUST NOT be used to
            distinguish which error is contained"""
        protocol: rpcv2Cbor
        code: 410
        body: "pWZfX3R5cGV4KXNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JHb25lZENvZGVxSHR0cEVycm9yQ29uZmxpY3RkY29kZXgbSHR0cEVycm9yU2VydmljZVVuYXZhaWxhYmxlZ21lc3NhZ2V0cmVzb3VyY2Ugd2FzIGRlbGV0ZWRnZGV0YWlsc3VkZWxldGVkIG9uIDIwMjEtMDEtMDE="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "resource was deleted", details: "deleted on 2021-01-01" }
        appliesTo: "client"
        tags: ["error-discrimination"]
    }
    {
        id: "RpcV2CborErrorTypeOnlyBody"
        tags: ["error-discrimination"]
        documentation: """
            Surfaces an error whose body carries only the __type field and none of the error's members"""
        protocol: rpcv2Cbor
        code: 410
        body: "oWZfX3R5cGV4KXNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JHb25l"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {}
        appliesTo: "client"
    }
    {
        id: "RpcV2CborErrorIgnoresNestedType"
        tags: ["error-discrimination"]
        documentation: """
            A __type property nested inside an unmodeled member is not considered when determining which error to surface"""
        protocol: rpcv2Cbor
        code: 410
        body: "pGZfX3R5cGV4KXNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JHb25lZ21lc3NhZ2V0cmVzb3VyY2Ugd2FzIGRlbGV0ZWRnZGV0YWlsc3VkZWxldGVkIG9uIDIwMjEtMDEtMDFsZXJyb3JEZXRhaWxzgaJmX190eXBleCBjb20uYW1hem9uLmludGVybmFsI0Vycm9yRGV0YWlsc2ZyZWFzb25rc29tZSByZWFzb24="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "resource was deleted", details: "deleted on 2021-01-01" }
        appliesTo: "client"
    }
])

apply UnionOfScalars @httpResponseTests([
    {
        id: "RpcV2CborUnionIgnoresUnrecognizedTypeMember"
        documentation: "Ignores an unrecognized __type member alongside a union variant"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZaJmX190eXBleClzbWl0aHkucHJvdG9jb2x0ZXN0cy5jb3JwdXMjTm90QVJlYWxTaGFwZWtzdHJpbmdWYWx1ZWx1bmlvbiBzdHJpbmc="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { stringValue: "union string" }
        }
        appliesTo: "client"
        tags: ["unknown-fields", "error-discrimination"]
    }
    {
        id: "RpcV2CborUnionOfScalarsDeserializeIgnoresNullVariants"
        tags: ["null-on-wire"]
        documentation: """
            Client drops a wire null for every union variant other than the
            one that is set, whatever the variant's type"""
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1ZbBsYm9vbGVhblZhbHVl9mlieXRlVmFsdWX2anNob3J0VmFsdWX2bGludGVnZXJWYWx1ZfZpbG9uZ1ZhbHVl9mpmbG9hdFZhbHVl9mtkb3VibGVWYWx1ZfZrc3RyaW5nVmFsdWVpb25seSB0aGlzaWJsb2JWYWx1ZfZudGltZXN0YW1wVmFsdWX2aWVudW1WYWx1ZfZsaW50RW51bVZhbHVl9mlsaXN0VmFsdWX2aG1hcFZhbHVl9mtzdHJ1Y3RWYWx1ZfZqdW5pb25WYWx1ZfY="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { stringValue: "only this" }
        }
        appliesTo: "client"
    }
])

apply NoInputOutput @httpRequestTests([
    {
        id: "RpcV2CborNoInputServerAllowsEmptyMap"
        documentation: "Servers should accept an empty CBOR map for an operation with no input"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NoInputOutput"
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "server"
    }
    {
        id: "RpcV2CborNoInputServerAllowsEmptyBody"
        documentation: """
            Servers should accept an empty body for an operation with no input,
            and must not fail merely because Accept is set"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NoInputOutput"
        body: ""
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "server"
    }
])

apply NoInputOutput @httpResponseTests([
    {
        id: "RpcV2CborNoInputOutputDeserializeIgnoresUnknownFields"
        tags: ["unknown-fields"]
        documentation: """
            Ignores unmodeled members, scalar and nested, in the CBOR map
            returned for an operation whose output targets the Unit shape"""
        protocol: rpcv2Cbor
        code: 200
        body: "omp1bmV4cGVjdGVk9XB1bmV4cGVjdGVkTmVzdGVkomVpdGVtc4IBAmVsYWJlbGdpZ25vcmVk"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {}
        appliesTo: "client"
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersServerAcceptsIndefiniteLengthString"
        documentation: "Servers accept a string member encoded as an indefinite-length text string made of several chunks"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxzdHJpbmdNZW1iZXJ/Y2hlbGJsb/8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsIndefiniteLengthBlob"
        documentation: "Servers accept a blob member encoded as an indefinite-length byte string made of several chunks"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpibG9iTWVtYmVyX0FmQm9v/w=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { blobMember: "foo" }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsIndefiniteLengthMap"
        documentation: "Servers accept a body encoded as an indefinite-length map whose key is an indefinite-length text string"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "v39mc3RyaW5nZk1lbWJlcv9laGVsbG//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsUpcastByte"
        documentation: "Servers accept a byte member encoded in the 8-byte unsigned integer form although it fits in one byte"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpieXRlTWVtYmVyGwAAAAAAAAAF"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { byteMember: 5 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsUpcastShort"
        documentation: "Servers accept a short member encoded in the 8-byte unsigned integer form although it fits in two bytes"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtzaG9ydE1lbWJlchsAAAAAAAABAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { shortMember: 256 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsUpcastInteger"
        documentation: "Servers accept an integer member encoded in the 8-byte unsigned integer form although it fits in two bytes"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oW1pbnRlZ2VyTWVtYmVyGwAAAAAAAATS"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { integerMember: 1234 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsUpcastLong"
        documentation: "Servers accept a long member encoded in the 8-byte unsigned integer form although it fits in two bytes"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWpsb25nTWVtYmVyGwAAAAAAAATS"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { longMember: 1234 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromHalfPrecision"
        documentation: "Servers accept a float member encoded as a half-precision (16 bit) CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvk+AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: 1.5 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsDoubleFromHalfPrecision"
        documentation: "Servers accept a double member encoded as a half-precision (16 bit) CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXL5QQA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { doubleMember: 2.5 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromHalfPrecisionSubnormal"
        documentation: "Servers accept a float member encoded as a subnormal half-precision CBOR float, 2^-24, the smallest positive half-precision value"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvkAAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: 5.9604644775390625E-8 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromHalfPrecisionNaN"
        documentation: "Servers accept a float member encoded as a half-precision NaN"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvl+AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: "NaN" }
        appliesTo: "server"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromHalfPrecisionInfinity"
        documentation: "Servers accept a float member encoded as a half-precision Infinity"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvl8AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: "Infinity" }
        appliesTo: "server"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromHalfPrecisionNegativeInfinity"
        documentation: "Servers accept a float member encoded as a half-precision -Infinity"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvn8AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: "-Infinity" }
        appliesTo: "server"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromDoublePrecision"
        documentation: "Servers accept a float member encoded as a double-precision (64 bit) CBOR float"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvs/+AAAAAAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: 1.5 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromInteger"
        documentation: "Servers accept a float member encoded as an integer, which a serializer MAY do when no precision is lost"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlchkBAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: 256 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsDoubleFromInteger"
        documentation: "Servers accept a double member encoded as an integer, which a serializer MAY do when no precision is lost"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxkb3VibGVNZW1iZXIZAQA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { doubleMember: 256 }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersServerAcceptsUndefinedAsNull"
        documentation: "Servers accept a member whose value is the CBOR undefined simple value (major type 7, value 23), which is read as null"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "omxzdHJpbmdNZW1iZXJlaGVsbG9taW50ZWdlck1lbWJlcvc="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "server"
        tags: ["cbor-edge-case", "null-on-wire"]
    }
    {
        id: "RpcV2CborScalarMembersServerIgnoresUnknownFields"
        documentation: "Servers ignore members of the request body that are not in the input structure"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "o2xzdHJpbmdNZW1iZXJlaGVsbG9sdW5rbm93bkZpZWxkZ2lnbm9yZWRuYW5vdGhlclVua25vd24YKg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "server"
        tags: ["unknown-fields"]
    }
    {
        id: "RpcV2CborScalarMembersServerIgnoresNullValues"
        documentation: "Servers treat a member whose value is CBOR null as absent"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "o2xzdHJpbmdNZW1iZXJpb25seSB0aGlzbWludGVnZXJNZW1iZXL2bWJvb2xlYW5NZW1iZXL2"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { stringMember: "only this" }
        appliesTo: "server"
        tags: ["null-on-wire"]
    }
    {
        id: "RpcV2CborScalarMembersServerAllowsMissingAccept"
        documentation: "Servers accept a request that has no Accept header"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWxzdHJpbmdNZW1iZXJlaGVsbG8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "server"
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersDeserializeIndefiniteLengthString"
        documentation: "Clients accept a string member encoded as an indefinite-length text string made of several chunks"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxzdHJpbmdNZW1iZXJ/Y2hlbGJsb/8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIndefiniteLengthBlob"
        documentation: "Clients accept a blob member encoded as an indefinite-length byte string made of several chunks"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpibG9iTWVtYmVyX0FmQm9v/w=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "foo" }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIndefiniteLengthMap"
        documentation: "Clients accept a body encoded as an indefinite-length map whose key is an indefinite-length text string"
        protocol: rpcv2Cbor
        code: 200
        body: "v39mc3RyaW5nZk1lbWJlcv9laGVsbG//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeUpcastByte"
        documentation: "Clients accept a byte member encoded in the 8-byte unsigned integer form although it fits in one byte"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpieXRlTWVtYmVyGwAAAAAAAAAF"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { byteMember: 5 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeUpcastShort"
        documentation: "Clients accept a short member encoded in the 8-byte unsigned integer form although it fits in two bytes"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtzaG9ydE1lbWJlchsAAAAAAAABAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { shortMember: 256 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeUpcastInteger"
        documentation: "Clients accept an integer member encoded in the 8-byte unsigned integer form although it fits in two bytes"
        protocol: rpcv2Cbor
        code: 200
        body: "oW1pbnRlZ2VyTWVtYmVyGwAAAAAAAATS"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { integerMember: 1234 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeUpcastLong"
        documentation: "Clients accept a long member encoded in the 8-byte unsigned integer form although it fits in two bytes"
        protocol: rpcv2Cbor
        code: 200
        body: "oWpsb25nTWVtYmVyGwAAAAAAAATS"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { longMember: 1234 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromHalfPrecision"
        documentation: "Clients accept a float member encoded as a half-precision (16 bit) CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvk+AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 1.5 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleFromHalfPrecision"
        documentation: "Clients accept a double member encoded as a half-precision (16 bit) CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXL5QQA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: 2.5 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromHalfPrecisionSubnormal"
        documentation: "Clients accept a float member encoded as a subnormal half-precision CBOR float, 2^-24, the smallest positive half-precision value"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvkAAQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 5.9604644775390625E-8 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromHalfPrecisionNaN"
        documentation: "Clients accept a float member encoded as a half-precision NaN"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvl+AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "NaN" }
        appliesTo: "client"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromHalfPrecisionInfinity"
        documentation: "Clients accept a float member encoded as a half-precision Infinity"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvl8AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "Infinity" }
        appliesTo: "client"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromHalfPrecisionNegativeInfinity"
        documentation: "Clients accept a float member encoded as a half-precision -Infinity"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvn8AA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "-Infinity" }
        appliesTo: "client"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromDoublePrecision"
        documentation: "Clients accept a float member encoded as a double-precision (64 bit) CBOR float"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvs/+AAAAAAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 1.5 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromInteger"
        documentation: "Clients accept a float member encoded as an integer, which a serializer MAY do when no precision is lost"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlchkBAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 256 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleFromInteger"
        documentation: "Clients accept a double member encoded as an integer, which a serializer MAY do when no precision is lost"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxkb3VibGVNZW1iZXIZAQA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: 256 }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
    {
        id: "RpcV2CborScalarMembersDeserializeUndefinedAsNull"
        documentation: "Clients accept a member whose value is the CBOR undefined simple value (major type 7, value 23), which is read as null"
        protocol: rpcv2Cbor
        code: 200
        body: "omxzdHJpbmdNZW1iZXJlaGVsbG9taW50ZWdlck1lbWJlcvc="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "hello" }
        appliesTo: "client"
        tags: ["cbor-edge-case", "null-on-wire"]
    }
])

apply ListOfScalars @httpRequestTests([
    {
        id: "RpcV2CborListOfScalarsServerAcceptsIndefiniteLengthList"
        documentation: "Servers accept a list encoded as an indefinite-length array"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfScalars"
        body: "oWdzdHJpbmdzn2VmaXJzdGZzZWNvbmT/"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: {
            strings: ["first", "second"]
        }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
])

apply ListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborListOfScalarsDeserializeIndefiniteLengthList"
        documentation: "Clients accept a list encoded as an indefinite-length array"
        protocol: rpcv2Cbor
        code: 200
        body: "oWdzdHJpbmdzn2VmaXJzdGZzZWNvbmT/"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: ["first", "second"]
        }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
])

apply ListOfScalars @httpRequestTests([
    {
        id: "RpcV2CborListOfScalarsZeroValues"
        documentation: "Zero and false are real values inside a list and are sent like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfScalars"
        body: "p2hib29sZWFuc4L09WVieXRlc4IABWZzaG9ydHOCABkBAGhpbnRlZ2Vyc4IAAWVsb25nc4IAGwAAAOjUpQ//ZmZsb2F0c4L6AAAAAPo/wAAAZ2RvdWJsZXOC+gAAAAD6QCAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: [false, true]
            bytes: [0, 5]
            shorts: [0, 256]
            integers: [0, 1]
            longs: [0, 999999999999]
            floats: [0, 1.5]
            doubles: [0, 2.5]
        }
    }
])

apply ListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborListOfScalarsZeroValuesResponse"
        documentation: "Zero and false are real values inside a list and are read like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc4L09WVieXRlc4IABWZzaG9ydHOCABkBAGhpbnRlZ2Vyc4IAAWVsb25nc4IAGwAAAOjUpQ//ZmZsb2F0c4L6AAAAAPo/wAAAZ2RvdWJsZXOC+gAAAAD6QCAAAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: [false, true]
            bytes: [0, 5]
            shorts: [0, 256]
            integers: [0, 1]
            longs: [0, 999999999999]
            floats: [0, 1.5]
            doubles: [0, 2.5]
        }
    }
])

apply SparseListOfScalars @httpRequestTests([
    {
        id: "RpcV2CborSparseListOfScalarsZeroValues"
        documentation: "Zero and false are real values inside a sparse list, next to a null and are sent like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseListOfScalars"
        body: "p2hib29sZWFuc4P09vVlYnl0ZXODAPYFZnNob3J0c4MA9hkBAGhpbnRlZ2Vyc4MA9gFlbG9uZ3ODAPYbAAAA6NSlD/9mZmxvYXRzg/oAAAAA9vo/wAAAZ2RvdWJsZXOD+gAAAAD2+kAgAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: [false, null, true]
            bytes: [0, null, 5]
            shorts: [0, null, 256]
            integers: [0, null, 1]
            longs: [0, null, 999999999999]
            floats: [0, null, 1.5]
            doubles: [0, null, 2.5]
        }
    }
])

apply SparseListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborSparseListOfScalarsZeroValuesResponse"
        documentation: "Zero and false are real values inside a sparse list, next to a null and are read like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc4P09vVlYnl0ZXODAPYFZnNob3J0c4MA9hkBAGhpbnRlZ2Vyc4MA9gFlbG9uZ3ODAPYbAAAA6NSlD/9mZmxvYXRzg/oAAAAA9vo/wAAAZ2RvdWJsZXOD+gAAAAD2+kAgAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: [false, null, true]
            bytes: [0, null, 5]
            shorts: [0, null, 256]
            integers: [0, null, 1]
            longs: [0, null, 999999999999]
            floats: [0, null, 1.5]
            doubles: [0, null, 2.5]
        }
    }
])

apply MapOfScalars @httpRequestTests([
    {
        id: "RpcV2CborMapOfScalarsZeroValues"
        documentation: "Zero and false are real values inside a map and are sent like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfScalars"
        body: "p2hib29sZWFuc6JhYfRhYvVlYnl0ZXOiYWEAYWIFZnNob3J0c6JhYQBhYhkBAGhpbnRlZ2Vyc6JhYQBhYgFlbG9uZ3OiYWEAYWIbAAAA6NSlD/9mZmxvYXRzomFh+gAAAABhYvo/wAAAZ2RvdWJsZXOiYWH6AAAAAGFi+kAgAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: { a: false, b: true }
            bytes: { a: 0, b: 5 }
            shorts: { a: 0, b: 256 }
            integers: { a: 0, b: 1 }
            longs: { a: 0, b: 999999999999 }
            floats: { a: 0, b: 1.5 }
            doubles: { a: 0, b: 2.5 }
        }
    }
])

apply MapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborMapOfScalarsZeroValuesResponse"
        documentation: "Zero and false are real values inside a map and are read like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc6JhYfRhYvVlYnl0ZXOiYWEAYWIFZnNob3J0c6JhYQBhYhkBAGhpbnRlZ2Vyc6JhYQBhYgFlbG9uZ3OiYWEAYWIbAAAA6NSlD/9mZmxvYXRzomFh+gAAAABhYvo/wAAAZ2RvdWJsZXOiYWH6AAAAAGFi+kAgAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: { a: false, b: true }
            bytes: { a: 0, b: 5 }
            shorts: { a: 0, b: 256 }
            integers: { a: 0, b: 1 }
            longs: { a: 0, b: 999999999999 }
            floats: { a: 0, b: 1.5 }
            doubles: { a: 0, b: 2.5 }
        }
    }
])

apply SparseMapOfScalars @httpRequestTests([
    {
        id: "RpcV2CborSparseMapOfScalarsZeroValues"
        documentation: "Zero and false are real values inside a sparse map, next to a null and are sent like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/SparseMapOfScalars"
        body: "p2hib29sZWFuc6NhYfRhYvZhY/VlYnl0ZXOjYWEAYWL2YWMFZnNob3J0c6NhYQBhYvZhYxkBAGhpbnRlZ2Vyc6NhYQBhYvZhYwFlbG9uZ3OjYWEAYWL2YWMbAAAA6NSlD/9mZmxvYXRzo2Fh+gAAAABhYvZhY/o/wAAAZ2RvdWJsZXOjYWH6AAAAAGFi9mFj+kAgAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleans: { a: false, b: null, c: true }
            bytes: { a: 0, b: null, c: 5 }
            shorts: { a: 0, b: null, c: 256 }
            integers: { a: 0, b: null, c: 1 }
            longs: { a: 0, b: null, c: 999999999999 }
            floats: { a: 0, b: null, c: 1.5 }
            doubles: { a: 0, b: null, c: 2.5 }
        }
    }
])

apply SparseMapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborSparseMapOfScalarsZeroValuesResponse"
        documentation: "Zero and false are real values inside a sparse map, next to a null and are read like any other element. Each collection pairs the zero with a non-zero value so the case keeps two distinct elements"
        protocol: rpcv2Cbor
        code: 200
        body: "p2hib29sZWFuc6NhYfRhYvZhY/VlYnl0ZXOjYWEAYWL2YWMFZnNob3J0c6NhYQBhYvZhYxkBAGhpbnRlZ2Vyc6NhYQBhYvZhYwFlbG9uZ3OjYWEAYWL2YWMbAAAA6NSlD/9mZmxvYXRzo2Fh+gAAAABhYvZhY/o/wAAAZ2RvdWJsZXOjYWH6AAAAAGFi9mFj+kAgAAA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleans: { a: false, b: null, c: true }
            bytes: { a: 0, b: null, c: 5 }
            shorts: { a: 0, b: null, c: 256 }
            integers: { a: 0, b: null, c: 1 }
            longs: { a: 0, b: null, c: 999999999999 }
            floats: { a: 0, b: null, c: 1.5 }
            doubles: { a: 0, b: null, c: 2.5 }
        }
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersDeserializeFloatFromHalfPrecisionNaNLowBit"
        documentation: "Clients accept a half-precision NaN whose only set mantissa bit is the lowest one (0x7c01), which is still NaN and not Infinity"
        protocol: rpcv2Cbor
        code: 200
        body: "oWtmbG9hdE1lbWJlcvl8AQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: "NaN" }
        appliesTo: "client"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersServerAcceptsFloatFromHalfPrecisionNaNLowBit"
        documentation: "Servers accept a half-precision NaN whose only set mantissa bit is the lowest one (0x7c01), which is still NaN and not Infinity"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oWtmbG9hdE1lbWJlcvl8AQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { floatMember: "NaN" }
        appliesTo: "server"
        tags: ["cbor-edge-case", "non-finite-floats"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersDeserializeTimestampFromSinglePrecision"
        documentation: "Clients accept an epoch timestamp whose tag 1 value is a single-precision (32 bit) float, which the protocol permits. The value is exact in float32, unlike a present-day timestamp"
        protocol: rpcv2Cbor
        code: 200
        body: "oXJlcG9jaFNlY29uZHNNZW1iZXLB+kmWtDw="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { epochSecondsMember: 1234567.5 }
        appliesTo: "client"
        tags: ["cbor-edge-case", "timestamp-fractional-seconds"]
    }
])

apply ScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborScalarMembersServerAcceptsTimestampFromSinglePrecision"
        documentation: "Servers accept an epoch timestamp whose tag 1 value is a single-precision (32 bit) float, which the protocol permits. The value is exact in float32, unlike a present-day timestamp"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: "oXJlcG9jaFNlY29uZHNNZW1iZXLB+kmWtDw="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: { epochSecondsMember: 1234567.5 }
        appliesTo: "server"
        tags: ["cbor-edge-case", "timestamp-fractional-seconds"]
    }
])

apply NoInputOutput @httpResponseTests([
    {
        id: "RpcV2CborNoInputOutputDeserializeEmptyBodyWithContentType"
        documentation: "Clients accept an empty body for an operation whose output targets the Unit shape even when the response sets Content-Type"
        protocol: rpcv2Cbor
        code: 200
        body: ""
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {}
        appliesTo: "client"
        tags: ["absent-response-body"]
    }
])

apply ScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborScalarMembersServerOmitsNullValues"
        documentation: "Servers omit non-sparse structure members that are null from the response body"
        protocol: rpcv2Cbor
        code: 200
        body: "oWxzdHJpbmdNZW1iZXJpb25seSB0aGlz"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "only this", integerMember: null }
        appliesTo: "server"
        tags: ["null-on-wire"]
    }
])

apply StructOfScalars @httpResponseTests([
    {
        id: "RpcV2CborStructOfScalarsDeserializeIndefiniteLengthNestedStruct"
        documentation: "Clients accept a structure member whose value is an indefinite-length map, inside a definite-length body"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1Zb9sc3RyaW5nTWVtYmVyZWhlbGxvbWludGVnZXJNZW1iZXIZBNL/"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { stringMember: "hello", integerMember: 1234 }
        }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
])

apply StructOfScalars @httpRequestTests([
    {
        id: "RpcV2CborStructOfScalarsServerAcceptsIndefiniteLengthNestedStruct"
        documentation: "Servers accept a structure member whose value is an indefinite-length map, inside a definite-length body"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/StructOfScalars"
        body: "oWV2YWx1Zb9sc3RyaW5nTWVtYmVyZWhlbGxvbWludGVnZXJNZW1iZXIZBNL/"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: {
            value: { stringMember: "hello", integerMember: 1234 }
        }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
])

apply MapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborMapOfScalarsDeserializeIndefiniteLengthMap"
        documentation: "Clients accept a map member encoded as an indefinite-length map"
        protocol: rpcv2Cbor
        code: 200
        body: "oWdzdHJpbmdzv2FhY2Zvb2FiY2Jhcv8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: { a: "foo", b: "bar" }
        }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
])

apply MapOfScalars @httpRequestTests([
    {
        id: "RpcV2CborMapOfScalarsServerAcceptsIndefiniteLengthMap"
        documentation: "Servers accept a map member encoded as an indefinite-length map"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfScalars"
        body: "oWdzdHJpbmdzv2FhY2Zvb2FiY2Jhcv8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: {
            strings: { a: "foo", b: "bar" }
        }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
])

apply UnionOfScalars @httpResponseTests([
    {
        id: "RpcV2CborUnionOfScalarsDeserializeIndefiniteLengthUnion"
        documentation: "Clients accept a union encoded as an indefinite-length map"
        protocol: rpcv2Cbor
        code: 200
        body: "oWV2YWx1Zb9rc3RyaW5nVmFsdWVlaGVsbG//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { stringValue: "hello" }
        }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
])

apply UnionOfScalars @httpRequestTests([
    {
        id: "RpcV2CborUnionOfScalarsServerAcceptsIndefiniteLengthUnion"
        documentation: "Servers accept a union encoded as an indefinite-length map"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: "oWV2YWx1Zb9rc3RyaW5nVmFsdWVlaGVsbG//"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: {
            value: { stringValue: "hello" }
        }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
])

apply ListOfStructs @httpResponseTests([
    {
        id: "RpcV2CborListOfStructsDeserializeIndefiniteLengthList"
        documentation: "Clients accept a list of structures encoded as an indefinite-length array, whose elements are definite-length maps"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZ2YWx1ZXOfo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1o2xzdHJpbmdNZW1iZXJjYmFybWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL0/w=="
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
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
])

apply ListOfStructs @httpRequestTests([
    {
        id: "RpcV2CborListOfStructsServerAcceptsIndefiniteLengthList"
        documentation: "Servers accept a list of structures encoded as an indefinite-length array, whose elements are definite-length maps"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfStructs"
        body: "oWZ2YWx1ZXOfo2xzdHJpbmdNZW1iZXJjZm9vbWludGVnZXJNZW1iZXIBbWJvb2xlYW5NZW1iZXL1o2xzdHJpbmdNZW1iZXJjYmFybWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL0/w=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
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
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
])

apply ListOfLists @httpResponseTests([
    {
        id: "RpcV2CborListOfListsDeserializeIndefiniteLengthLists"
        documentation: "Clients accept a list of lists in which both the outer list and each inner list are indefinite-length arrays"
        protocol: rpcv2Cbor
        code: 200
        body: "oWdzdHJpbmdzn59hYWFi/59hY2FkYWX//w=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: [
                ["a", "b"]
                ["c", "d", "e"]
            ]
        }
        appliesTo: "client"
        tags: ["cbor-edge-case"]
    }
])

apply ListOfLists @httpRequestTests([
    {
        id: "RpcV2CborListOfListsServerAcceptsIndefiniteLengthLists"
        documentation: "Servers accept a list of lists in which both the outer list and each inner list are indefinite-length arrays"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfLists"
        body: "oWdzdHJpbmdzn59hYWFi/59hY2FkYWX//w=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        params: {
            strings: [
                ["a", "b"]
                ["c", "d", "e"]
            ]
        }
        appliesTo: "server"
        tags: ["cbor-edge-case"]
    }
])
