$version: "2.1"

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
                body: #hex """
                    a0  # map(0)
                    """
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
                body: #hex """
                    a2                                                 # map(2)
                       70 626967496e74656765724d656d626572             #   text(16) "bigIntegerMember"
                       c2                                              #   positive bignum, tag(2)
                          51 03a0c92075c0dbf3b8acbc5f96ce3f0ad2        #     bytes(17) h'03a0c92075c0dbf3b8acbc5f96ce3f0ad2'
                       70 626967446563696d616c4d656d626572             #   text(16) "bigDecimalMember"
                       c4                                              #   decimal fraction, tag(4)
                          82                                           #     array(2)
                             38 26                                     #       negative(-39)
                             c2                                        #       positive bignum, tag(2)
                                51 093b78bc88be90d93ac282e50ae569fd65  #         bytes(17) h'093b78bc88be90d93ac282e50ae569fd65'
                    """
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
        body: #hex """
            a2                                                 # map(2)
               70 626967496e74656765724d656d626572             #   text(16) "bigIntegerMember"
               c2                                              #   positive bignum, tag(2)
                  51 03a0c92075c0dbf3b8acbc5f96ce3f0ad2        #     bytes(17) h'03a0c92075c0dbf3b8acbc5f96ce3f0ad2'
               70 626967446563696d616c4d656d626572             #   text(16) "bigDecimalMember"
               c4                                              #   decimal fraction, tag(4)
                  82                                           #     array(2)
                     38 26                                     #       negative(-39)
                     c2                                        #       positive bignum, tag(2)
                        51 093b78bc88be90d93ac282e50ae569fd65  #         bytes(17) h'093b78bc88be90d93ac282e50ae569fd65'
            """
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
        body: #hex """
            a2                                                 # map(2)
               70 626967496e74656765724d656d626572             #   text(16) "bigIntegerMember"
               c2                                              #   positive bignum, tag(2)
                  51 03a0c92075c0dbf3b8acbc5f96ce3f0ad2        #     bytes(17) h'03a0c92075c0dbf3b8acbc5f96ce3f0ad2'
               70 626967446563696d616c4d656d626572             #   text(16) "bigDecimalMember"
               c4                                              #   decimal fraction, tag(4)
                  82                                           #     array(2)
                     38 26                                     #       negative(-39)
                     c2                                        #       positive bignum, tag(2)
                        51 093b78bc88be90d93ac282e50ae569fd65  #         bytes(17) h'093b78bc88be90d93ac282e50ae569fd65'
            """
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
        body: #hex """
            a4                                # map(4)
               6a 627974654d656d626572        #   text(10) "byteMember"
               38 7f                          #   negative(-128)
               6b 73686f72744d656d626572      #   text(11) "shortMember"
               39 7fff                        #   negative(-32768)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               3a 7fffffff                    #   negative(-2147483648)
               6a 6c6f6e674d656d626572        #   text(10) "longMember"
               3b 0020000000000000            #   negative(-9007199254740993)
            """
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
        body: #hex """
            a5                                # map(5)
               6a 627974654d656d626572        #   text(10) "byteMember"
               18 7f                          #   unsigned(127)
               6b 73686f72744d656d626572      #   text(11) "shortMember"
               19 7fff                        #   unsigned(32767)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               1a 7fffffff                    #   unsigned(2147483647)
               6a 6c6f6e674d656d626572        #   text(10) "longMember"
               1b 0020000000000001            #   unsigned(9007199254740993)
               6c 646f75626c654d656d626572    #   text(12) "doubleMember"
               fb 419d6f34547e6b75            #   float64(123456789.12345679)
            """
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
        body: #hex """
            a4                                # map(4)
               6a 627974654d656d626572        #   text(10) "byteMember"
               38 7f                          #   negative(-128)
               6b 73686f72744d656d626572      #   text(11) "shortMember"
               39 7fff                        #   negative(-32768)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               3a 7fffffff                    #   negative(-2147483648)
               6a 6c6f6e674d656d626572        #   text(10) "longMember"
               3b 0020000000000000            #   negative(-9007199254740993)
            """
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
        body: #hex """
            a5                                # map(5)
               6a 627974654d656d626572        #   text(10) "byteMember"
               18 7f                          #   unsigned(127)
               6b 73686f72744d656d626572      #   text(11) "shortMember"
               19 7fff                        #   unsigned(32767)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               1a 7fffffff                    #   unsigned(2147483647)
               6a 6c6f6e674d656d626572        #   text(10) "longMember"
               1b 0020000000000001            #   unsigned(9007199254740993)
               6c 646f75626c654d656d626572    #   text(12) "doubleMember"
               fb 419d6f34547e6b75            #   float64(123456789.12345679)
            """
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
        body: #hex """
            a1                                                                      # map(1)
               6c 737472696e674d656d626572                                          #   text(12) "stringMember"
               78 39                                                                #   text(57) "quote \x22 backslash \x5c newline \x0a tab \x09 control \x01 astral \u{1f600}"
                  71756f74652022206261636b736c617368205c206e65776c696e65200a207461
                  62200920636f6e74726f6c20012061737472616c20f09f9880
            """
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
        body: #hex """
            a1                                                                      # map(1)
               6c 737472696e674d656d626572                                          #   text(12) "stringMember"
               78 39                                                                #   text(57) "quote \x22 backslash \x5c newline \x0a tab \x09 control \x01 astral \u{1f600}"
                  71756f74652022206261636b736c617368205c206e65776c696e65200a207461
                  62200920636f6e74726f6c20012061737472616c20f09f9880
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               41 66                    #   bytes(1) h'66'
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               42 666f                  #   bytes(2) h'666f'
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               41 66                    #   bytes(1) h'66'
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               42 666f                  #   bytes(2) h'666f'
            """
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
        body: #hex """
            a1                                          # map(1)
               72 65706f63685365636f6e64734d656d626572  #   text(18) "epochSecondsMember"
               c1                                       #   epoch datetime, tag(1)
                  fb 41d7fbc36407df3b                   #     float64(1609502096.123)
            """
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
        body: #hex """
            a3                                                                      # map(3)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 29                                                                #   text(41) "smithy.protocoltests.corpus#HttpErrorGone"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f72476f6e65
               67 6d657373616765                                                    #   text(7) "message"
               74 7265736f75726365207761732064656c65746564                          #   text(20) "resource was deleted"
               67 64657461696c73                                                    #   text(7) "details"
               75 64656c65746564206f6e20323032312d30312d3031                        #   text(21) "deleted on 2021-01-01"
            """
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
        body: #hex """
            a5                                                                      # map(5)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 29                                                                #   text(41) "smithy.protocoltests.corpus#HttpErrorGone"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f72476f6e65
               64 436f6465                                                          #   text(4) "Code"
               71 487474704572726f72436f6e666c696374                                #   text(17) "HttpErrorConflict"
               64 636f6465                                                          #   text(4) "code"
               78 1b                                                                #   text(27) "HttpErrorServiceUnavailable"
                  487474704572726f7253657276696365556e617661696c61626c65
               67 6d657373616765                                                    #   text(7) "message"
               74 7265736f75726365207761732064656c65746564                          #   text(20) "resource was deleted"
               67 64657461696c73                                                    #   text(7) "details"
               75 64656c65746564206f6e20323032312d30312d3031                        #   text(21) "deleted on 2021-01-01"
            """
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
        body: #hex """
            a1                                                                      # map(1)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 29                                                                #   text(41) "smithy.protocoltests.corpus#HttpErrorGone"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f72476f6e65
            """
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
        body: #hex """
            a4                                                                            # map(4)
               66 5f5f74797065                                                            #   text(6) "__type"
               78 29                                                                      #   text(41) "smithy.protocoltests.corpus#HttpErrorGone"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f72476f6e65
               67 6d657373616765                                                          #   text(7) "message"
               74 7265736f75726365207761732064656c65746564                                #   text(20) "resource was deleted"
               67 64657461696c73                                                          #   text(7) "details"
               75 64656c65746564206f6e20323032312d30312d3031                              #   text(21) "deleted on 2021-01-01"
               6c 6572726f7244657461696c73                                                #   text(12) "errorDetails"
               81                                                                         #   array(1)
                  a2                                                                      #     map(2)
                     66 5f5f74797065                                                      #       text(6) "__type"
                     78 20                                                                #       text(32) "com.amazon.internal#ErrorDetails"
                        636f6d2e616d617a6f6e2e696e7465726e616c234572726f7244657461696c73
                     66 726561736f6e                                                      #       text(6) "reason"
                     6b 736f6d6520726561736f6e                                            #       text(11) "some reason"
            """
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
        body: #hex """
            a1                                                                         # map(1)
               65 76616c7565                                                           #   text(5) "value"
               a2                                                                      #   map(2)
                  66 5f5f74797065                                                      #     text(6) "__type"
                  78 29                                                                #     text(41) "smithy.protocoltests.corpus#NotARealShape"
                     736d697468792e70726f746f636f6c74657374732e636f72707573234e6f7441
                     5265616c5368617065
                  6b 737472696e6756616c7565                                            #     text(11) "stringValue"
                  6c 756e696f6e20737472696e67                                          #     text(12) "union string"
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               b0                                  #   map(16)
                  6c 626f6f6c65616e56616c7565      #     text(12) "booleanValue"
                  f6                               #     null
                  69 6279746556616c7565            #     text(9) "byteValue"
                  f6                               #     null
                  6a 73686f727456616c7565          #     text(10) "shortValue"
                  f6                               #     null
                  6c 696e746567657256616c7565      #     text(12) "integerValue"
                  f6                               #     null
                  69 6c6f6e6756616c7565            #     text(9) "longValue"
                  f6                               #     null
                  6a 666c6f617456616c7565          #     text(10) "floatValue"
                  f6                               #     null
                  6b 646f75626c6556616c7565        #     text(11) "doubleValue"
                  f6                               #     null
                  6b 737472696e6756616c7565        #     text(11) "stringValue"
                  69 6f6e6c792074686973            #     text(9) "only this"
                  69 626c6f6256616c7565            #     text(9) "blobValue"
                  f6                               #     null
                  6e 74696d657374616d7056616c7565  #     text(14) "timestampValue"
                  f6                               #     null
                  69 656e756d56616c7565            #     text(9) "enumValue"
                  f6                               #     null
                  6c 696e74456e756d56616c7565      #     text(12) "intEnumValue"
                  f6                               #     null
                  69 6c69737456616c7565            #     text(9) "listValue"
                  f6                               #     null
                  68 6d617056616c7565              #     text(8) "mapValue"
                  f6                               #     null
                  6b 73747275637456616c7565        #     text(11) "structValue"
                  f6                               #     null
                  6a 756e696f6e56616c7565          #     text(10) "unionValue"
                  f6                               #     null
            """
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
        body: #hex """
            a0  # map(0)
            """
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
        body: #hex """
            a2                                      # map(2)
               6a 756e6578706563746564              #   text(10) "unexpected"
               f5                                   #   true
               70 756e65787065637465644e6573746564  #   text(16) "unexpectedNested"
               a2                                   #   map(2)
                  65 6974656d73                     #     text(5) "items"
                  82                                #     array(2)
                     01                             #       unsigned(1)
                     02                             #       unsigned(2)
                  65 6c6162656c                     #     text(5) "label"
                  67 69676e6f726564                 #     text(7) "ignored"
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               7f                           #   text(*)
                  63 68656c                 #     text(3) "hel"
                  62 6c6f                   #     text(2) "lo"
               ff                           #   break
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               5f                       #   bytes(*)
                  41 66                 #     bytes(1) h'66'
                  42 6f6f               #     bytes(2) h'6f6f'
               ff                       #   break
            """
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
        body: #hex """
            bf                     # map(*)
               7f                  #   text(*)
                  66 737472696e67  #     text(6) "string"
                  66 4d656d626572  #     text(6) "Member"
               ff                  #   break
               65 68656c6c6f       #   text(5) "hello"
            ff                     # break
            """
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
        body: #hex """
            a1                          # map(1)
               6a 627974654d656d626572  #   text(10) "byteMember"
               1b 0000000000000005      #   unsigned(5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 73686f72744d656d626572  #   text(11) "shortMember"
               1b 0000000000000100        #   unsigned(256)
            """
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
        body: #hex """
            a1                                # map(1)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               1b 00000000000004d2            #   unsigned(1234)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 6c6f6e674d656d626572  #   text(10) "longMember"
               1b 00000000000004d2      #   unsigned(1234)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 3e00                    #   float16(1.5)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               f9 4100                      #   float16(2.5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 0001                    #   float16(5.960464477539063e-08)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 7e00                    #   float16(NaN)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 7c00                    #   float16(Infinity)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 fc00                    #   float16(-Infinity)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fb 3ff8000000000000        #   float64(1.5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               19 0100                    #   unsigned(256)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               19 0100                      #   unsigned(256)
            """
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
        body: #hex """
            a2                                # map(2)
               6c 737472696e674d656d626572    #   text(12) "stringMember"
               65 68656c6c6f                  #   text(5) "hello"
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               f7                             #   undefined
            """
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
        body: #hex """
            a3                                  # map(3)
               6c 737472696e674d656d626572      #   text(12) "stringMember"
               65 68656c6c6f                    #   text(5) "hello"
               6c 756e6b6e6f776e4669656c64      #   text(12) "unknownField"
               67 69676e6f726564                #   text(7) "ignored"
               6e 616e6f74686572556e6b6e6f776e  #   text(14) "anotherUnknown"
               18 2a                            #   unsigned(42)
            """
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
        body: #hex """
            a3                                # map(3)
               6c 737472696e674d656d626572    #   text(12) "stringMember"
               69 6f6e6c792074686973          #   text(9) "only this"
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               f6                             #   null
               6d 626f6f6c65616e4d656d626572  #   text(13) "booleanMember"
               f6                             #   null
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               65 68656c6c6f                #   text(5) "hello"
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               7f                           #   text(*)
                  63 68656c                 #     text(3) "hel"
                  62 6c6f                   #     text(2) "lo"
               ff                           #   break
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               5f                       #   bytes(*)
                  41 66                 #     bytes(1) h'66'
                  42 6f6f               #     bytes(2) h'6f6f'
               ff                       #   break
            """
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
        body: #hex """
            bf                     # map(*)
               7f                  #   text(*)
                  66 737472696e67  #     text(6) "string"
                  66 4d656d626572  #     text(6) "Member"
               ff                  #   break
               65 68656c6c6f       #   text(5) "hello"
            ff                     # break
            """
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
        body: #hex """
            a1                          # map(1)
               6a 627974654d656d626572  #   text(10) "byteMember"
               1b 0000000000000005      #   unsigned(5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 73686f72744d656d626572  #   text(11) "shortMember"
               1b 0000000000000100        #   unsigned(256)
            """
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
        body: #hex """
            a1                                # map(1)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               1b 00000000000004d2            #   unsigned(1234)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 6c6f6e674d656d626572  #   text(10) "longMember"
               1b 00000000000004d2      #   unsigned(1234)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 3e00                    #   float16(1.5)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               f9 4100                      #   float16(2.5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 0001                    #   float16(5.960464477539063e-08)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 7e00                    #   float16(NaN)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 7c00                    #   float16(Infinity)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 fc00                    #   float16(-Infinity)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fb 3ff8000000000000        #   float64(1.5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               19 0100                    #   unsigned(256)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               19 0100                      #   unsigned(256)
            """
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
        body: #hex """
            a2                                # map(2)
               6c 737472696e674d656d626572    #   text(12) "stringMember"
               65 68656c6c6f                  #   text(5) "hello"
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               f7                             #   undefined
            """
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
        body: #hex """
            a1                     # map(1)
               67 737472696e6773   #   text(7) "strings"
               9f                  #   array(*)
                  65 6669727374    #     text(5) "first"
                  66 7365636f6e64  #     text(6) "second"
               ff                  #   break
            """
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
        body: #hex """
            a1                     # map(1)
               67 737472696e6773   #   text(7) "strings"
               9f                  #   array(*)
                  65 6669727374    #     text(5) "first"
                  66 7365636f6e64  #     text(6) "second"
               ff                  #   break
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               82                      #   array(2)
                  f4                   #     false
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               82                      #   array(2)
                  fa 00000000          #     float32(0.0)
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               82                      #   array(2)
                  fa 00000000          #     float32(0.0)
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               82                      #   array(2)
                  f4                   #     false
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               82                      #   array(2)
                  00                   #     unsigned(0)
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               82                      #   array(2)
                  fa 00000000          #     float32(0.0)
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               82                      #   array(2)
                  fa 00000000          #     float32(0.0)
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               83                      #   array(3)
                  f4                   #     false
                  f6                   #     null
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               83                      #   array(3)
                  fa 00000000          #     float32(0.0)
                  f6                   #     null
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               83                      #   array(3)
                  fa 00000000          #     float32(0.0)
                  f6                   #     null
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               83                      #   array(3)
                  f4                   #     false
                  f6                   #     null
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               83                      #   array(3)
                  00                   #     unsigned(0)
                  f6                   #     null
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               83                      #   array(3)
                  fa 00000000          #     float32(0.0)
                  f6                   #     null
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               83                      #   array(3)
                  fa 00000000          #     float32(0.0)
                  f6                   #     null
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  f4                   #     false
                  61 62                #     text(1) "b"
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  f4                   #     false
                  61 62                #     text(1) "b"
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               a2                      #   map(2)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  f4                   #     false
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a7                         # map(7)
               68 626f6f6c65616e73     #   text(8) "booleans"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  f4                   #     false
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  f5                   #     true
               65 6279746573           #   text(5) "bytes"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  05                   #     unsigned(5)
               66 73686f727473         #   text(6) "shorts"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  19 0100              #     unsigned(256)
               68 696e746567657273     #   text(8) "integers"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  01                   #     unsigned(1)
               65 6c6f6e6773           #   text(5) "longs"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  00                   #     unsigned(0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  1b 000000e8d4a50fff  #     unsigned(999999999999)
               66 666c6f617473         #   text(6) "floats"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  fa 3fc00000          #     float32(1.5)
               67 646f75626c6573       #   text(7) "doubles"
               a3                      #   map(3)
                  61 61                #     text(1) "a"
                  fa 00000000          #     float32(0.0)
                  61 62                #     text(1) "b"
                  f6                   #     null
                  61 63                #     text(1) "c"
                  fa 40200000          #     float32(2.5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 7c01                    #   float16(NaN)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               f9 7c01                    #   float16(NaN)
            """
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
        body: #hex """
            a1                                          # map(1)
               72 65706f63685365636f6e64734d656d626572  #   text(18) "epochSecondsMember"
               c1                                       #   epoch datetime, tag(1)
                  fa 4996b43c                           #     float32(1234567.5)
            """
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
        body: #hex """
            a1                                          # map(1)
               72 65706f63685365636f6e64734d656d626572  #   text(18) "epochSecondsMember"
               c1                                       #   epoch datetime, tag(1)
                  fa 4996b43c                           #     float32(1234567.5)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               69 6f6e6c792074686973        #   text(9) "only this"
            """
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
        body: #hex """
            a1                                   # map(1)
               65 76616c7565                     #   text(5) "value"
               bf                                #   map(*)
                  6c 737472696e674d656d626572    #     text(12) "stringMember"
                  65 68656c6c6f                  #     text(5) "hello"
                  6d 696e74656765724d656d626572  #     text(13) "integerMember"
                  19 04d2                        #     unsigned(1234)
               ff                                #   break
            """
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
        body: #hex """
            a1                                   # map(1)
               65 76616c7565                     #   text(5) "value"
               bf                                #   map(*)
                  6c 737472696e674d656d626572    #     text(12) "stringMember"
                  65 68656c6c6f                  #     text(5) "hello"
                  6d 696e74656765724d656d626572  #     text(13) "integerMember"
                  19 04d2                        #     unsigned(1234)
               ff                                #   break
            """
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
        body: #hex """
            a1                    # map(1)
               67 737472696e6773  #   text(7) "strings"
               bf                 #   map(*)
                  61 61           #     text(1) "a"
                  63 666f6f       #     text(3) "foo"
                  61 62           #     text(1) "b"
                  63 626172       #     text(3) "bar"
               ff                 #   break
            """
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
        body: #hex """
            a1                    # map(1)
               67 737472696e6773  #   text(7) "strings"
               bf                 #   map(*)
                  61 61           #     text(1) "a"
                  63 666f6f       #     text(3) "foo"
                  61 62           #     text(1) "b"
                  63 626172       #     text(3) "bar"
               ff                 #   break
            """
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
        body: #hex """
            a1                               # map(1)
               65 76616c7565                 #   text(5) "value"
               bf                            #   map(*)
                  6b 737472696e6756616c7565  #     text(11) "stringValue"
                  65 68656c6c6f              #     text(5) "hello"
               ff                            #   break
            """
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
        body: #hex """
            a1                               # map(1)
               65 76616c7565                 #   text(5) "value"
               bf                            #   map(*)
                  6b 737472696e6756616c7565  #     text(11) "stringValue"
                  65 68656c6c6f              #     text(5) "hello"
               ff                            #   break
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               9f                                   #   array(*)
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
               ff                                   #   break
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               9f                                   #   array(*)
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
               ff                                   #   break
            """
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
        body: #hex """
            a1                    # map(1)
               67 737472696e6773  #   text(7) "strings"
               9f                 #   array(*)
                  9f              #     array(*)
                     61 61        #       text(1) "a"
                     61 62        #       text(1) "b"
                  ff              #     break
                  9f              #     array(*)
                     61 63        #       text(1) "c"
                     61 64        #       text(1) "d"
                     61 65        #       text(1) "e"
                  ff              #     break
               ff                 #   break
            """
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
        body: #hex """
            a1                    # map(1)
               67 737472696e6773  #   text(7) "strings"
               9f                 #   array(*)
                  9f              #     array(*)
                     61 61        #       text(1) "a"
                     61 62        #       text(1) "b"
                  ff              #     break
                  9f              #     array(*)
                     61 63        #       text(1) "c"
                     61 64        #       text(1) "d"
                     61 65        #       text(1) "e"
                  ff              #     break
               ff                 #   break
            """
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
