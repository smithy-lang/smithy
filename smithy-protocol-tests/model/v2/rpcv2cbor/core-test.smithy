$version: "2"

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
        body: #hex """
            a1                                # map(1)
               6d 626f6f6c65616e4d656d626572  #   text(13) "booleanMember"
               f5                             #   true
            """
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
        body: #hex """
            a1                                # map(1)
               6d 626f6f6c65616e4d656d626572  #   text(13) "booleanMember"
               f4                             #   false
            """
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
        body: #hex """
            a1                          # map(1)
               6a 627974654d656d626572  #   text(10) "byteMember"
               05                       #   unsigned(5)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 627974654d656d626572  #   text(10) "byteMember"
               00                       #   unsigned(0)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 73686f72744d656d626572  #   text(11) "shortMember"
               19 0100                    #   unsigned(256)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 73686f72744d656d626572  #   text(11) "shortMember"
               00                         #   unsigned(0)
            """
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
        body: #hex """
            a1                                # map(1)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               19 04d2                        #   unsigned(1234)
            """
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
        body: #hex """
            a1                                # map(1)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               00                             #   unsigned(0)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 6c6f6e674d656d626572  #   text(10) "longMember"
               1b 000000e8d4a50fff      #   unsigned(999999999999)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 6c6f6e674d656d626572  #   text(10) "longMember"
               00                       #   unsigned(0)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 3fc00000                #   float32(1.5)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 00000000                #   float32(0.0)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 40200000                  #   float32(2.5)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 00000000                  #   float32(0.0)
            """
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
        body: #hex """
            a1                                      # map(1)
               70 626967496e74656765724d656d626572  #   text(16) "bigIntegerMember"
               c2                                   #   positive bignum, tag(2)
                  42 3039                           #     bytes(2) h'3039'
            """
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
        body: #hex """
            a1                                      # map(1)
               70 626967446563696d616c4d656d626572  #   text(16) "bigDecimalMember"
               c4                                   #   decimal fraction, tag(4)
                  82                                #     array(2)
                     22                             #       negative(-3)
                     1a 0001e240                    #       unsigned(123456)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               65 68656c6c6f                #   text(5) "hello"
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               60                           #   text(0) ""
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { stringMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeBlob"
        documentation: "Serializes a blob as a CBOR byte string"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               43 666f6f                #   bytes(3) h'666f6f'
            """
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
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               40                       #   bytes(0)
            """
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
        body: #hex """
            a1                                  # map(1)
               6e 6461746554696d654d656d626572  #   text(14) "dateTimeMember"
               c1                               #   epoch datetime, tag(1)
                  1a 5fef16f0                   #     unsigned(1609504496)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeEpochSeconds"
        documentation: "Serializes a timestamp with an epoch-seconds format as epoch seconds"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: #hex """
            a1                                          # map(1)
               72 65706f63685365636f6e64734d656d626572  #   text(18) "epochSecondsMember"
               c1                                       #   epoch datetime, tag(1)
                  1a 601a20f2                           #     unsigned(1612325106)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { epochSecondsMember: #timestamp "2021-02-03T04:05:06Z" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeHttpDate"
        documentation: "Serializes a timestamp with an http-date format as epoch seconds"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: #hex """
            a1                                  # map(1)
               6e 68747470446174654d656d626572  #   text(14) "httpDateMember"
               c1                               #   epoch datetime, tag(1)
                  1a 60406abf                   #     unsigned(1614834367)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { httpDateMember: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "RpcV2CborScalarMembersSerializeStringEnum"
        documentation: "Serializes a string enum"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ScalarMembers"
        body: #hex """
            a1                          # map(1)
               6a 737472696e67456e756d  #   text(10) "stringEnum"
               63 466f6f                #   text(3) "Foo"
            """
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
        body: #hex """
            a1                    # map(1)
               67 696e74456e756d  #   text(7) "intEnum"
               01                 #   unsigned(1)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 7fc00000                #   float32(NaN)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 7f800000                #   float32(Infinity)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa ff800000                #   float32(-Infinity)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 7fc00000                  #   float32(NaN)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 7f800000                  #   float32(Infinity)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa ff800000                  #   float32(-Infinity)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               69 6f6e6c792074686973        #   text(9) "only this"
            """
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
        body: #hex """
            a1                                # map(1)
               6d 626f6f6c65616e4d656d626572  #   text(13) "booleanMember"
               f5                             #   true
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { booleanMember: true }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBooleanZero"
        documentation: "Deserializes a boolean whose value is false"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                # map(1)
               6d 626f6f6c65616e4d656d626572  #   text(13) "booleanMember"
               f4                             #   false
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { booleanMember: false }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeByte"
        documentation: "Deserializes a byte"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 627974654d656d626572  #   text(10) "byteMember"
               05                       #   unsigned(5)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { byteMember: 5 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeByteZero"
        documentation: "Deserializes a byte whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 627974654d656d626572  #   text(10) "byteMember"
               00                       #   unsigned(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { byteMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeShort"
        documentation: "Deserializes a short"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                            # map(1)
               6b 73686f72744d656d626572  #   text(11) "shortMember"
               19 0100                    #   unsigned(256)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { shortMember: 256 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeShortZero"
        documentation: "Deserializes a short whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                            # map(1)
               6b 73686f72744d656d626572  #   text(11) "shortMember"
               00                         #   unsigned(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { shortMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeInteger"
        documentation: "Deserializes a integer"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                # map(1)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               19 04d2                        #   unsigned(1234)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { integerMember: 1234 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIntegerZero"
        documentation: "Deserializes a integer whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                # map(1)
               6d 696e74656765724d656d626572  #   text(13) "integerMember"
               00                             #   unsigned(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { integerMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeLong"
        documentation: "Deserializes a long"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 6c6f6e674d656d626572  #   text(10) "longMember"
               1b 000000e8d4a50fff      #   unsigned(999999999999)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { longMember: 999999999999 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeLongZero"
        documentation: "Deserializes a long whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 6c6f6e674d656d626572  #   text(10) "longMember"
               00                       #   unsigned(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { longMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloat"
        documentation: "Deserializes a float"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 3fc00000                #   float32(1.5)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 1.5 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeFloatZero"
        documentation: "Deserializes a float whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 00000000                #   float32(0.0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { floatMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDouble"
        documentation: "Deserializes a double"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 40200000                  #   float32(2.5)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: 2.5 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDoubleZero"
        documentation: "Deserializes a double whose value is zero"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 00000000                  #   float32(0.0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { doubleMember: 0 }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBigInteger"
        documentation: "Deserializes a bigInteger from CBOR tag 2 or 3"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                      # map(1)
               70 626967496e74656765724d656d626572  #   text(16) "bigIntegerMember"
               c2                                   #   positive bignum, tag(2)
                  42 3039                           #     bytes(2) h'3039'
            """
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
        body: #hex """
            a1                                      # map(1)
               70 626967446563696d616c4d656d626572  #   text(16) "bigDecimalMember"
               c4                                   #   decimal fraction, tag(4)
                  82                                #     array(2)
                     22                             #       negative(-3)
                     1a 0001e240                    #       unsigned(123456)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               65 68656c6c6f                #   text(5) "hello"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "hello" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeStringZero"
        documentation: "Deserializes a string whose value is an empty string"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                              # map(1)
               6c 737472696e674d656d626572  #   text(12) "stringMember"
               60                           #   text(0) ""
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBlob"
        documentation: "Deserializes a blob from a CBOR byte string"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               43 666f6f                #   bytes(3) h'666f6f'
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "foo" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeBlobZero"
        documentation: "Deserializes a blob whose value is an empty blob"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 626c6f624d656d626572  #   text(10) "blobMember"
               40                       #   bytes(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { blobMember: "" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeDateTime"
        documentation: "Deserializes a timestamp with a date-time format from epoch seconds"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                  # map(1)
               6e 6461746554696d654d656d626572  #   text(14) "dateTimeMember"
               c1                               #   epoch datetime, tag(1)
                  1a 5fef16f0                   #     unsigned(1609504496)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeEpochSeconds"
        documentation: "Deserializes a timestamp with an epoch-seconds format from epoch seconds"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                          # map(1)
               72 65706f63685365636f6e64734d656d626572  #   text(18) "epochSecondsMember"
               c1                                       #   epoch datetime, tag(1)
                  1a 601a20f2                           #     unsigned(1612325106)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { epochSecondsMember: #timestamp "2021-02-03T04:05:06Z" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeHttpDate"
        documentation: "Deserializes a timestamp with an http-date format from epoch seconds"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                  # map(1)
               6e 68747470446174654d656d626572  #   text(14) "httpDateMember"
               c1                               #   epoch datetime, tag(1)
                  1a 60406abf                   #     unsigned(1614834367)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { httpDateMember: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeStringEnum"
        documentation: "Deserializes a string enum"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                          # map(1)
               6a 737472696e67456e756d  #   text(10) "stringEnum"
               63 466f6f                #   text(3) "Foo"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringEnum: "Foo" }
    }
    {
        id: "RpcV2CborScalarMembersDeserializeIntEnum"
        documentation: "Deserializes a intEnum"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                    # map(1)
               67 696e74456e756d  #   text(7) "intEnum"
               01                 #   unsigned(1)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 7fc00000                #   float32(NaN)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa 7f800000                #   float32(Infinity)
            """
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
        body: #hex """
            a1                            # map(1)
               6b 666c6f61744d656d626572  #   text(11) "floatMember"
               fa ff800000                #   float32(-Infinity)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 7fc00000                  #   float32(NaN)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa 7f800000                  #   float32(Infinity)
            """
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
        body: #hex """
            a1                              # map(1)
               6c 646f75626c654d656d626572  #   text(12) "doubleMember"
               fa ff800000                  #   float32(-Infinity)
            """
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               82                       #   array(2)
                  f5                    #     true
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               82                       #   array(2)
                  05                    #     unsigned(5)
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               82                       #   array(2)
                  19 0100               #     unsigned(256)
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
                  03                    #     unsigned(3)
               65 6c6f6e6773            #   text(5) "longs"
               82                       #   array(2)
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               82                       #   array(2)
                  fa 3fc00000           #     float32(1.5)
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               82                       #   array(2)
                  fa 40600000           #     float32(3.5)
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  63 666f6f             #     text(3) "foo"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               82                       #   array(2)
                  43 666f6f             #     bytes(3) h'666f6f'
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               82                       #   array(2)
                  63 466f6f             #     text(3) "Foo"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               82                       #   array(2)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
            """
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
            timestamps: [#timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z"]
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               80                       #   array(0)
               65 6279746573            #   text(5) "bytes"
               80                       #   array(0)
               66 73686f727473          #   text(6) "shorts"
               80                       #   array(0)
               68 696e746567657273      #   text(8) "integers"
               80                       #   array(0)
               65 6c6f6e6773            #   text(5) "longs"
               80                       #   array(0)
               66 666c6f617473          #   text(6) "floats"
               80                       #   array(0)
               67 646f75626c6573        #   text(7) "doubles"
               80                       #   array(0)
               67 737472696e6773        #   text(7) "strings"
               80                       #   array(0)
               65 626c6f6273            #   text(5) "blobs"
               80                       #   array(0)
               6a 74696d657374616d7073  #   text(10) "timestamps"
               80                       #   array(0)
               65 656e756d73            #   text(5) "enums"
               80                       #   array(0)
               68 696e74456e756d73      #   text(8) "intEnums"
               80                       #   array(0)
            """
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               82                       #   array(2)
                  f5                    #     true
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               82                       #   array(2)
                  05                    #     unsigned(5)
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               82                       #   array(2)
                  19 0100               #     unsigned(256)
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
                  03                    #     unsigned(3)
               65 6c6f6e6773            #   text(5) "longs"
               82                       #   array(2)
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               82                       #   array(2)
                  fa 3fc00000           #     float32(1.5)
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               82                       #   array(2)
                  fa 40600000           #     float32(3.5)
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  63 666f6f             #     text(3) "foo"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               82                       #   array(2)
                  43 666f6f             #     bytes(3) h'666f6f'
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               82                       #   array(2)
                  63 466f6f             #     text(3) "Foo"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               82                       #   array(2)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
            """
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
            timestamps: [#timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z"]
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               80                       #   array(0)
               65 6279746573            #   text(5) "bytes"
               80                       #   array(0)
               66 73686f727473          #   text(6) "shorts"
               80                       #   array(0)
               68 696e746567657273      #   text(8) "integers"
               80                       #   array(0)
               65 6c6f6e6773            #   text(5) "longs"
               80                       #   array(0)
               66 666c6f617473          #   text(6) "floats"
               80                       #   array(0)
               67 646f75626c6573        #   text(7) "doubles"
               80                       #   array(0)
               67 737472696e6773        #   text(7) "strings"
               80                       #   array(0)
               65 626c6f6273            #   text(5) "blobs"
               80                       #   array(0)
               6a 74696d657374616d7073  #   text(10) "timestamps"
               80                       #   array(0)
               65 656e756d73            #   text(5) "enums"
               80                       #   array(0)
               68 696e74456e756d73      #   text(8) "intEnums"
               80                       #   array(0)
            """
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               83                       #   array(3)
                  f6                    #     null
                  f5                    #     true
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               83                       #   array(3)
                  f6                    #     null
                  05                    #     unsigned(5)
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               83                       #   array(3)
                  f6                    #     null
                  19 0100               #     unsigned(256)
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  f6                    #     null
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               83                       #   array(3)
                  f6                    #     null
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               83                       #   array(3)
                  f6                    #     null
                  fa 3fc00000           #     float32(1.5)
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               83                       #   array(3)
                  f6                    #     null
                  fa 40600000           #     float32(3.5)
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               83                       #   array(3)
                  f6                    #     null
                  63 666f6f             #     text(3) "foo"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               83                       #   array(3)
                  f6                    #     null
                  43 666f6f             #     bytes(3) h'666f6f'
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               83                       #   array(3)
                  f6                    #     null
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               83                       #   array(3)
                  f6                    #     null
                  63 466f6f             #     text(3) "Foo"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               83                       #   array(3)
                  f6                    #     null
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
            """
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
            timestamps: [null, #timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z"]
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               83                       #   array(3)
                  f5                    #     true
                  f6                    #     null
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               83                       #   array(3)
                  05                    #     unsigned(5)
                  f6                    #     null
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               83                       #   array(3)
                  19 0100               #     unsigned(256)
                  f6                    #     null
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  f6                    #     null
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               83                       #   array(3)
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  f6                    #     null
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               83                       #   array(3)
                  fa 3fc00000           #     float32(1.5)
                  f6                    #     null
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               83                       #   array(3)
                  fa 40600000           #     float32(3.5)
                  f6                    #     null
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               83                       #   array(3)
                  63 666f6f             #     text(3) "foo"
                  f6                    #     null
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               83                       #   array(3)
                  43 666f6f             #     bytes(3) h'666f6f'
                  f6                    #     null
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               83                       #   array(3)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  f6                    #     null
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               83                       #   array(3)
                  63 466f6f             #     text(3) "Foo"
                  f6                    #     null
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  f6                    #     null
                  02                    #     unsigned(2)
            """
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
            timestamps: [#timestamp "2021-01-01T00:00:00Z", null, #timestamp "2021-01-02T00:00:00Z"]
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               83                       #   array(3)
                  f5                    #     true
                  f4                    #     false
                  f6                    #     null
               65 6279746573            #   text(5) "bytes"
               83                       #   array(3)
                  05                    #     unsigned(5)
                  06                    #     unsigned(6)
                  f6                    #     null
               66 73686f727473          #   text(6) "shorts"
               83                       #   array(3)
                  19 0100               #     unsigned(256)
                  19 0101               #     unsigned(257)
                  f6                    #     null
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
                  f6                    #     null
               65 6c6f6e6773            #   text(5) "longs"
               83                       #   array(3)
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
                  f6                    #     null
               66 666c6f617473          #   text(6) "floats"
               83                       #   array(3)
                  fa 3fc00000           #     float32(1.5)
                  fa 40200000           #     float32(2.5)
                  f6                    #     null
               67 646f75626c6573        #   text(7) "doubles"
               83                       #   array(3)
                  fa 40600000           #     float32(3.5)
                  fa 40900000           #     float32(4.5)
                  f6                    #     null
               67 737472696e6773        #   text(7) "strings"
               83                       #   array(3)
                  63 666f6f             #     text(3) "foo"
                  63 626172             #     text(3) "bar"
                  f6                    #     null
               65 626c6f6273            #   text(5) "blobs"
               83                       #   array(3)
                  43 666f6f             #     bytes(3) h'666f6f'
                  43 626172             #     bytes(3) h'626172'
                  f6                    #     null
               6a 74696d657374616d7073  #   text(10) "timestamps"
               83                       #   array(3)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
                  f6                    #     null
               65 656e756d73            #   text(5) "enums"
               83                       #   array(3)
                  63 466f6f             #     text(3) "Foo"
                  63 426172             #     text(3) "Bar"
                  f6                    #     null
               68 696e74456e756d73      #   text(8) "intEnums"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
                  f6                    #     null
            """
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
            timestamps: [#timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z", null]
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               83                       #   array(3)
                  f6                    #     null
                  f5                    #     true
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               83                       #   array(3)
                  f6                    #     null
                  05                    #     unsigned(5)
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               83                       #   array(3)
                  f6                    #     null
                  19 0100               #     unsigned(256)
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  f6                    #     null
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               83                       #   array(3)
                  f6                    #     null
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               83                       #   array(3)
                  f6                    #     null
                  fa 3fc00000           #     float32(1.5)
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               83                       #   array(3)
                  f6                    #     null
                  fa 40600000           #     float32(3.5)
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               83                       #   array(3)
                  f6                    #     null
                  63 666f6f             #     text(3) "foo"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               83                       #   array(3)
                  f6                    #     null
                  43 666f6f             #     bytes(3) h'666f6f'
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               83                       #   array(3)
                  f6                    #     null
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               83                       #   array(3)
                  f6                    #     null
                  63 466f6f             #     text(3) "Foo"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               83                       #   array(3)
                  f6                    #     null
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
            """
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
            timestamps: [null, #timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z"]
            enums: [null, "Foo", "Bar"]
            intEnums: [null, 1, 2]
        }
    }
    {
        id: "RpcV2CborSparseListOfScalarsNullInMiddleResponse"
        documentation: "Deserializes sparse lists with a null as the middle element"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               83                       #   array(3)
                  f5                    #     true
                  f6                    #     null
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               83                       #   array(3)
                  05                    #     unsigned(5)
                  f6                    #     null
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               83                       #   array(3)
                  19 0100               #     unsigned(256)
                  f6                    #     null
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  f6                    #     null
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               83                       #   array(3)
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  f6                    #     null
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               83                       #   array(3)
                  fa 3fc00000           #     float32(1.5)
                  f6                    #     null
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               83                       #   array(3)
                  fa 40600000           #     float32(3.5)
                  f6                    #     null
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               83                       #   array(3)
                  63 666f6f             #     text(3) "foo"
                  f6                    #     null
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               83                       #   array(3)
                  43 666f6f             #     bytes(3) h'666f6f'
                  f6                    #     null
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               83                       #   array(3)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  f6                    #     null
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               83                       #   array(3)
                  63 466f6f             #     text(3) "Foo"
                  f6                    #     null
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  f6                    #     null
                  02                    #     unsigned(2)
            """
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
            timestamps: [#timestamp "2021-01-01T00:00:00Z", null, #timestamp "2021-01-02T00:00:00Z"]
            enums: ["Foo", null, "Bar"]
            intEnums: [1, null, 2]
        }
    }
    {
        id: "RpcV2CborSparseListOfScalarsNullAtEndResponse"
        documentation: "Deserializes sparse lists with a null as the last element"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               83                       #   array(3)
                  f5                    #     true
                  f4                    #     false
                  f6                    #     null
               65 6279746573            #   text(5) "bytes"
               83                       #   array(3)
                  05                    #     unsigned(5)
                  06                    #     unsigned(6)
                  f6                    #     null
               66 73686f727473          #   text(6) "shorts"
               83                       #   array(3)
                  19 0100               #     unsigned(256)
                  19 0101               #     unsigned(257)
                  f6                    #     null
               68 696e746567657273      #   text(8) "integers"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
                  f6                    #     null
               65 6c6f6e6773            #   text(5) "longs"
               83                       #   array(3)
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
                  f6                    #     null
               66 666c6f617473          #   text(6) "floats"
               83                       #   array(3)
                  fa 3fc00000           #     float32(1.5)
                  fa 40200000           #     float32(2.5)
                  f6                    #     null
               67 646f75626c6573        #   text(7) "doubles"
               83                       #   array(3)
                  fa 40600000           #     float32(3.5)
                  fa 40900000           #     float32(4.5)
                  f6                    #     null
               67 737472696e6773        #   text(7) "strings"
               83                       #   array(3)
                  63 666f6f             #     text(3) "foo"
                  63 626172             #     text(3) "bar"
                  f6                    #     null
               65 626c6f6273            #   text(5) "blobs"
               83                       #   array(3)
                  43 666f6f             #     bytes(3) h'666f6f'
                  43 626172             #     bytes(3) h'626172'
                  f6                    #     null
               6a 74696d657374616d7073  #   text(10) "timestamps"
               83                       #   array(3)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
                  f6                    #     null
               65 656e756d73            #   text(5) "enums"
               83                       #   array(3)
                  63 466f6f             #     text(3) "Foo"
                  63 426172             #     text(3) "Bar"
                  f6                    #     null
               68 696e74456e756d73      #   text(8) "intEnums"
               83                       #   array(3)
                  01                    #     unsigned(1)
                  02                    #     unsigned(2)
                  f6                    #     null
            """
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
            timestamps: [#timestamp "2021-01-01T00:00:00Z", #timestamp "2021-01-02T00:00:00Z", null]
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  f5                    #     true
                  61 62                 #     text(1) "b"
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  05                    #     unsigned(5)
                  61 62                 #     text(1) "b"
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  19 0100               #     unsigned(256)
                  61 62                 #     text(1) "b"
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 62                 #     text(1) "b"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  fa 3fc00000           #     float32(1.5)
                  61 62                 #     text(1) "b"
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  fa 40600000           #     float32(3.5)
                  61 62                 #     text(1) "b"
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  63 666f6f             #     text(3) "foo"
                  61 62                 #     text(1) "b"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 62                 #     text(1) "b"
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 62                 #     text(1) "b"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  63 466f6f             #     text(3) "Foo"
                  61 62                 #     text(1) "b"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
            """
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
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: #timestamp "2021-01-02T00:00:00Z" }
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a0                       #   map(0)
               65 6279746573            #   text(5) "bytes"
               a0                       #   map(0)
               66 73686f727473          #   text(6) "shorts"
               a0                       #   map(0)
               68 696e746567657273      #   text(8) "integers"
               a0                       #   map(0)
               65 6c6f6e6773            #   text(5) "longs"
               a0                       #   map(0)
               66 666c6f617473          #   text(6) "floats"
               a0                       #   map(0)
               67 646f75626c6573        #   text(7) "doubles"
               a0                       #   map(0)
               67 737472696e6773        #   text(7) "strings"
               a0                       #   map(0)
               65 626c6f6273            #   text(5) "blobs"
               a0                       #   map(0)
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a0                       #   map(0)
               65 656e756d73            #   text(5) "enums"
               a0                       #   map(0)
               68 696e74456e756d73      #   text(8) "intEnums"
               a0                       #   map(0)
            """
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  f5                    #     true
                  61 62                 #     text(1) "b"
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  05                    #     unsigned(5)
                  61 62                 #     text(1) "b"
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  19 0100               #     unsigned(256)
                  61 62                 #     text(1) "b"
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 62                 #     text(1) "b"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  fa 3fc00000           #     float32(1.5)
                  61 62                 #     text(1) "b"
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  fa 40600000           #     float32(3.5)
                  61 62                 #     text(1) "b"
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  63 666f6f             #     text(3) "foo"
                  61 62                 #     text(1) "b"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 62                 #     text(1) "b"
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 62                 #     text(1) "b"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  63 466f6f             #     text(3) "Foo"
                  61 62                 #     text(1) "b"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a2                       #   map(2)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
            """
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
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: #timestamp "2021-01-02T00:00:00Z" }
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a0                       #   map(0)
               65 6279746573            #   text(5) "bytes"
               a0                       #   map(0)
               66 73686f727473          #   text(6) "shorts"
               a0                       #   map(0)
               68 696e746567657273      #   text(8) "integers"
               a0                       #   map(0)
               65 6c6f6e6773            #   text(5) "longs"
               a0                       #   map(0)
               66 666c6f617473          #   text(6) "floats"
               a0                       #   map(0)
               67 646f75626c6573        #   text(7) "doubles"
               a0                       #   map(0)
               67 737472696e6773        #   text(7) "strings"
               a0                       #   map(0)
               65 626c6f6273            #   text(5) "blobs"
               a0                       #   map(0)
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a0                       #   map(0)
               65 656e756d73            #   text(5) "enums"
               a0                       #   map(0)
               68 696e74456e756d73      #   text(8) "intEnums"
               a0                       #   map(0)
            """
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  f5                    #     true
                  61 63                 #     text(1) "c"
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  05                    #     unsigned(5)
                  61 63                 #     text(1) "c"
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  19 0100               #     unsigned(256)
                  61 63                 #     text(1) "c"
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  01                    #     unsigned(1)
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 63                 #     text(1) "c"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  fa 3fc00000           #     float32(1.5)
                  61 63                 #     text(1) "c"
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  fa 40600000           #     float32(3.5)
                  61 63                 #     text(1) "c"
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  63 666f6f             #     text(3) "foo"
                  61 63                 #     text(1) "c"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 63                 #     text(1) "c"
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 63                 #     text(1) "c"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  63 466f6f             #     text(3) "Foo"
                  61 63                 #     text(1) "c"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  01                    #     unsigned(1)
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
            """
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
            timestamps: { a: null, b: #timestamp "2021-01-01T00:00:00Z", c: #timestamp "2021-01-02T00:00:00Z" }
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f5                    #     true
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  05                    #     unsigned(5)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  19 0100               #     unsigned(256)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 3fc00000           #     float32(1.5)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 40600000           #     float32(3.5)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 666f6f             #     text(3) "foo"
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 466f6f             #     text(3) "Foo"
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
            """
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
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: null, c: #timestamp "2021-01-02T00:00:00Z" }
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f5                    #     true
                  61 62                 #     text(1) "b"
                  f4                    #     false
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 6279746573            #   text(5) "bytes"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  05                    #     unsigned(5)
                  61 62                 #     text(1) "b"
                  06                    #     unsigned(6)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               66 73686f727473          #   text(6) "shorts"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  19 0100               #     unsigned(256)
                  61 62                 #     text(1) "b"
                  19 0101               #     unsigned(257)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               68 696e746567657273      #   text(8) "integers"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 6c6f6e6773            #   text(5) "longs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 62                 #     text(1) "b"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               66 666c6f617473          #   text(6) "floats"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 3fc00000           #     float32(1.5)
                  61 62                 #     text(1) "b"
                  fa 40200000           #     float32(2.5)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               67 646f75626c6573        #   text(7) "doubles"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 40600000           #     float32(3.5)
                  61 62                 #     text(1) "b"
                  fa 40900000           #     float32(4.5)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               67 737472696e6773        #   text(7) "strings"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 666f6f             #     text(3) "foo"
                  61 62                 #     text(1) "b"
                  63 626172             #     text(3) "bar"
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 626c6f6273            #   text(5) "blobs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 62                 #     text(1) "b"
                  43 626172             #     bytes(3) h'626172'
                  61 63                 #     text(1) "c"
                  f6                    #     null
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 62                 #     text(1) "b"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 656e756d73            #   text(5) "enums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 466f6f             #     text(3) "Foo"
                  61 62                 #     text(1) "b"
                  63 426172             #     text(3) "Bar"
                  61 63                 #     text(1) "c"
                  f6                    #     null
               68 696e74456e756d73      #   text(8) "intEnums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
                  61 63                 #     text(1) "c"
                  f6                    #     null
            """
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
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: #timestamp "2021-01-02T00:00:00Z", c: null }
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
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  f5                    #     true
                  61 63                 #     text(1) "c"
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  05                    #     unsigned(5)
                  61 63                 #     text(1) "c"
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  19 0100               #     unsigned(256)
                  61 63                 #     text(1) "c"
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  01                    #     unsigned(1)
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 63                 #     text(1) "c"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  fa 3fc00000           #     float32(1.5)
                  61 63                 #     text(1) "c"
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  fa 40600000           #     float32(3.5)
                  61 63                 #     text(1) "c"
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  63 666f6f             #     text(3) "foo"
                  61 63                 #     text(1) "c"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 63                 #     text(1) "c"
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 63                 #     text(1) "c"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  63 466f6f             #     text(3) "Foo"
                  61 63                 #     text(1) "c"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f6                    #     null
                  61 62                 #     text(1) "b"
                  01                    #     unsigned(1)
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
            """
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
            timestamps: { a: null, b: #timestamp "2021-01-01T00:00:00Z", c: #timestamp "2021-01-02T00:00:00Z" }
            enums: { a: null, b: "Foo", c: "Bar" }
            intEnums: { a: null, b: 1, c: 2 }
        }
    }
    {
        id: "RpcV2CborSparseMapOfScalarsNullInMiddleResponse"
        documentation: "Deserializes sparse maps with a null as the middle entry"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f5                    #     true
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  f4                    #     false
               65 6279746573            #   text(5) "bytes"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  05                    #     unsigned(5)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  06                    #     unsigned(6)
               66 73686f727473          #   text(6) "shorts"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  19 0100               #     unsigned(256)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  19 0101               #     unsigned(257)
               68 696e746567657273      #   text(8) "integers"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
               65 6c6f6e6773            #   text(5) "longs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
               66 666c6f617473          #   text(6) "floats"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 3fc00000           #     float32(1.5)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  fa 40200000           #     float32(2.5)
               67 646f75626c6573        #   text(7) "doubles"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 40600000           #     float32(3.5)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  fa 40900000           #     float32(4.5)
               67 737472696e6773        #   text(7) "strings"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 666f6f             #     text(3) "foo"
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  63 626172             #     text(3) "bar"
               65 626c6f6273            #   text(5) "blobs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  43 626172             #     bytes(3) h'626172'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
               65 656e756d73            #   text(5) "enums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 466f6f             #     text(3) "Foo"
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  63 426172             #     text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  f6                    #     null
                  61 63                 #     text(1) "c"
                  02                    #     unsigned(2)
            """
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
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: null, c: #timestamp "2021-01-02T00:00:00Z" }
            enums: { a: "Foo", b: null, c: "Bar" }
            intEnums: { a: 1, b: null, c: 2 }
        }
    }
    {
        id: "RpcV2CborSparseMapOfScalarsNullAtEndResponse"
        documentation: "Deserializes sparse maps with a null as the last entry"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            ac                          # map(12)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  f5                    #     true
                  61 62                 #     text(1) "b"
                  f4                    #     false
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 6279746573            #   text(5) "bytes"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  05                    #     unsigned(5)
                  61 62                 #     text(1) "b"
                  06                    #     unsigned(6)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               66 73686f727473          #   text(6) "shorts"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  19 0100               #     unsigned(256)
                  61 62                 #     text(1) "b"
                  19 0101               #     unsigned(257)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               68 696e746567657273      #   text(8) "integers"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 6c6f6e6773            #   text(5) "longs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  1b 000000e8d4a50fff   #     unsigned(999999999999)
                  61 62                 #     text(1) "b"
                  1b 000000e8d4a50ffe   #     unsigned(999999999998)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               66 666c6f617473          #   text(6) "floats"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 3fc00000           #     float32(1.5)
                  61 62                 #     text(1) "b"
                  fa 40200000           #     float32(2.5)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               67 646f75626c6573        #   text(7) "doubles"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  fa 40600000           #     float32(3.5)
                  61 62                 #     text(1) "b"
                  fa 40900000           #     float32(4.5)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               67 737472696e6773        #   text(7) "strings"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 666f6f             #     text(3) "foo"
                  61 62                 #     text(1) "b"
                  63 626172             #     text(3) "bar"
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 626c6f6273            #   text(5) "blobs"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  43 666f6f             #     bytes(3) h'666f6f'
                  61 62                 #     text(1) "b"
                  43 626172             #     bytes(3) h'626172'
                  61 63                 #     text(1) "c"
                  f6                    #     null
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fee6600        #       unsigned(1609459200)
                  61 62                 #     text(1) "b"
                  c1                    #     epoch datetime, tag(1)
                     1a 5fefb780        #       unsigned(1609545600)
                  61 63                 #     text(1) "c"
                  f6                    #     null
               65 656e756d73            #   text(5) "enums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  63 466f6f             #     text(3) "Foo"
                  61 62                 #     text(1) "b"
                  63 426172             #     text(3) "Bar"
                  61 63                 #     text(1) "c"
                  f6                    #     null
               68 696e74456e756d73      #   text(8) "intEnums"
               a3                       #   map(3)
                  61 61                 #     text(1) "a"
                  01                    #     unsigned(1)
                  61 62                 #     text(1) "b"
                  02                    #     unsigned(2)
                  61 63                 #     text(1) "c"
                  f6                    #     null
            """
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
            timestamps: { a: #timestamp "2021-01-01T00:00:00Z", b: #timestamp "2021-01-02T00:00:00Z", c: null }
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
        body: #hex """
            a1                                             # map(1)
               65 76616c7565                               #   text(5) "value"
               ae                                          #   map(14)
                  6d 626f6f6c65616e4d656d626572            #     text(13) "booleanMember"
                  f5                                       #     true
                  6a 627974654d656d626572                  #     text(10) "byteMember"
                  05                                       #     unsigned(5)
                  6b 73686f72744d656d626572                #     text(11) "shortMember"
                  19 0100                                  #     unsigned(256)
                  6d 696e74656765724d656d626572            #     text(13) "integerMember"
                  19 04d2                                  #     unsigned(1234)
                  6a 6c6f6e674d656d626572                  #     text(10) "longMember"
                  1b 000000e8d4a50fff                      #     unsigned(999999999999)
                  6b 666c6f61744d656d626572                #     text(11) "floatMember"
                  fa 3fc00000                              #     float32(1.5)
                  6c 646f75626c654d656d626572              #     text(12) "doubleMember"
                  fa 40200000                              #     float32(2.5)
                  6c 737472696e674d656d626572              #     text(12) "stringMember"
                  65 68656c6c6f                            #     text(5) "hello"
                  6a 626c6f624d656d626572                  #     text(10) "blobMember"
                  43 666f6f                                #     bytes(3) h'666f6f'
                  6e 6461746554696d654d656d626572          #     text(14) "dateTimeMember"
                  c1                                       #     epoch datetime, tag(1)
                     1a 5fef16f0                           #       unsigned(1609504496)
                  72 65706f63685365636f6e64734d656d626572  #     text(18) "epochSecondsMember"
                  c1                                       #     epoch datetime, tag(1)
                     1a 601a20f2                           #       unsigned(1612325106)
                  6e 68747470446174654d656d626572          #     text(14) "httpDateMember"
                  c1                                       #     epoch datetime, tag(1)
                     1a 60406abf                           #       unsigned(1614834367)
                  6a 737472696e67456e756d                  #     text(10) "stringEnum"
                  63 466f6f                                #     text(3) "Foo"
                  67 696e74456e756d                        #     text(7) "intEnum"
                  01                                       #     unsigned(1)
            """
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
                dateTimeMember: #timestamp "2021-01-01T12:34:56Z"
                epochSecondsMember: #timestamp "2021-02-03T04:05:06Z"
                httpDateMember: #timestamp "2021-03-04T05:06:07Z"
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
        body: #hex """
            a1                # map(1)
               65 76616c7565  #   text(5) "value"
               a0             #   map(0)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 656d70747956616c7565  #   text(10) "emptyValue"
               a0                       #   map(0)
            """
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
        body: #hex """
            a1                                             # map(1)
               65 76616c7565                               #   text(5) "value"
               ae                                          #   map(14)
                  6d 626f6f6c65616e4d656d626572            #     text(13) "booleanMember"
                  f5                                       #     true
                  6a 627974654d656d626572                  #     text(10) "byteMember"
                  05                                       #     unsigned(5)
                  6b 73686f72744d656d626572                #     text(11) "shortMember"
                  19 0100                                  #     unsigned(256)
                  6d 696e74656765724d656d626572            #     text(13) "integerMember"
                  19 04d2                                  #     unsigned(1234)
                  6a 6c6f6e674d656d626572                  #     text(10) "longMember"
                  1b 000000e8d4a50fff                      #     unsigned(999999999999)
                  6b 666c6f61744d656d626572                #     text(11) "floatMember"
                  fa 3fc00000                              #     float32(1.5)
                  6c 646f75626c654d656d626572              #     text(12) "doubleMember"
                  fa 40200000                              #     float32(2.5)
                  6c 737472696e674d656d626572              #     text(12) "stringMember"
                  65 68656c6c6f                            #     text(5) "hello"
                  6a 626c6f624d656d626572                  #     text(10) "blobMember"
                  43 666f6f                                #     bytes(3) h'666f6f'
                  6e 6461746554696d654d656d626572          #     text(14) "dateTimeMember"
                  c1                                       #     epoch datetime, tag(1)
                     1a 5fef16f0                           #       unsigned(1609504496)
                  72 65706f63685365636f6e64734d656d626572  #     text(18) "epochSecondsMember"
                  c1                                       #     epoch datetime, tag(1)
                     1a 601a20f2                           #       unsigned(1612325106)
                  6e 68747470446174654d656d626572          #     text(14) "httpDateMember"
                  c1                                       #     epoch datetime, tag(1)
                     1a 60406abf                           #       unsigned(1614834367)
                  6a 737472696e67456e756d                  #     text(10) "stringEnum"
                  63 466f6f                                #     text(3) "Foo"
                  67 696e74456e756d                        #     text(7) "intEnum"
                  01                                       #     unsigned(1)
            """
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
                dateTimeMember: #timestamp "2021-01-01T12:34:56Z"
                epochSecondsMember: #timestamp "2021-02-03T04:05:06Z"
                httpDateMember: #timestamp "2021-03-04T05:06:07Z"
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
        body: #hex """
            a1                # map(1)
               65 76616c7565  #   text(5) "value"
               a0             #   map(0)
            """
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
        body: #hex """
            a1                          # map(1)
               6a 656d70747956616c7565  #   text(10) "emptyValue"
               a0                       #   map(0)
            """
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
        body: #hex """
            a1                               # map(1)
               65 76616c7565                 #   text(5) "value"
               a1                            #   map(1)
                  6b 737472696e6756616c7565  #     text(11) "stringValue"
                  65 68656c6c6f              #     text(5) "hello"
            """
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
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 626f6f6c65616e56616c7565  #     text(12) "booleanValue"
                  f5                           #     true
            """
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
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 6279746556616c7565  #     text(9) "byteValue"
                  09                     #     unsigned(9)
            """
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
        body: #hex """
            a1                             # map(1)
               65 76616c7565               #   text(5) "value"
               a1                          #   map(1)
                  6a 73686f727456616c7565  #     text(10) "shortValue"
                  19 0200                  #     unsigned(512)
            """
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
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 696e746567657256616c7565  #     text(12) "integerValue"
                  18 2a                        #     unsigned(42)
            """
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
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 6c6f6e6756616c7565  #     text(9) "longValue"
                  1b 000000e8d4a50fff    #     unsigned(999999999999)
            """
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
        body: #hex """
            a1                             # map(1)
               65 76616c7565               #   text(5) "value"
               a1                          #   map(1)
                  6a 666c6f617456616c7565  #     text(10) "floatValue"
                  fa 3fc00000              #     float32(1.5)
            """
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
        body: #hex """
            a1                               # map(1)
               65 76616c7565                 #   text(5) "value"
               a1                            #   map(1)
                  6b 646f75626c6556616c7565  #     text(11) "doubleValue"
                  fa 40200000                #     float32(2.5)
            """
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
        documentation: "Serializes union blob variant (a CBOR byte string on the wire)"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 626c6f6256616c7565  #     text(9) "blobValue"
                  43 666f6f              #     bytes(3) h'666f6f'
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               a1                                  #   map(1)
                  6e 74696d657374616d7056616c7565  #     text(14) "timestampValue"
                  c1                               #     epoch datetime, tag(1)
                     1a 5fee6600                   #       unsigned(1609459200)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { timestampValue: #timestamp "2021-01-01T00:00:00Z" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsEnumSerialize"
        documentation: "Serializes union enum variant"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/UnionOfScalars"
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 656e756d56616c7565  #     text(9) "enumValue"
                  63 466f6f              #     text(3) "Foo"
            """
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
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 696e74456e756d56616c7565  #     text(12) "intEnumValue"
                  01                           #     unsigned(1)
            """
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
        body: #hex """
            a1                               # map(1)
               65 76616c7565                 #   text(5) "value"
               a1                            #   map(1)
                  6b 737472696e6756616c7565  #     text(11) "stringValue"
                  65 68656c6c6f              #     text(5) "hello"
            """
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
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 626f6f6c65616e56616c7565  #     text(12) "booleanValue"
                  f5                           #     true
            """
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
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 6279746556616c7565  #     text(9) "byteValue"
                  09                     #     unsigned(9)
            """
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
        body: #hex """
            a1                             # map(1)
               65 76616c7565               #   text(5) "value"
               a1                          #   map(1)
                  6a 73686f727456616c7565  #     text(10) "shortValue"
                  19 0200                  #     unsigned(512)
            """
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
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 696e746567657256616c7565  #     text(12) "integerValue"
                  18 2a                        #     unsigned(42)
            """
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
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 6c6f6e6756616c7565  #     text(9) "longValue"
                  1b 000000e8d4a50fff    #     unsigned(999999999999)
            """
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
        body: #hex """
            a1                             # map(1)
               65 76616c7565               #   text(5) "value"
               a1                          #   map(1)
                  6a 666c6f617456616c7565  #     text(10) "floatValue"
                  fa 3fc00000              #     float32(1.5)
            """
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
        body: #hex """
            a1                               # map(1)
               65 76616c7565                 #   text(5) "value"
               a1                            #   map(1)
                  6b 646f75626c6556616c7565  #     text(11) "doubleValue"
                  fa 40200000                #     float32(2.5)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { doubleValue: 2.5 }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsBlobDeserialize"
        documentation: "Deserializes union blob variant (a CBOR byte string on the wire)"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 626c6f6256616c7565  #     text(9) "blobValue"
                  43 666f6f              #     bytes(3) h'666f6f'
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               a1                                  #   map(1)
                  6e 74696d657374616d7056616c7565  #     text(14) "timestampValue"
                  c1                               #     epoch datetime, tag(1)
                     1a 5fee6600                   #       unsigned(1609459200)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { timestampValue: #timestamp "2021-01-01T00:00:00Z" }
        }
    }
    {
        id: "RpcV2CborUnionOfScalarsEnumDeserialize"
        documentation: "Deserializes union enum variant"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 656e756d56616c7565  #     text(9) "enumValue"
                  63 466f6f              #     text(3) "Foo"
            """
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
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 696e74456e756d56616c7565  #     text(12) "intEnumValue"
                  01                           #     unsigned(1)
            """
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
        body: #hex """
            a1                                      # map(1)
               65 76616c7565                        #   text(5) "value"
               a1                                   #   map(1)
                  6b 73747275637456616c7565         #     text(11) "structValue"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     65 68656c6c6f                  #       text(5) "hello"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     18 2a                          #       unsigned(42)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
            """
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
        body: #hex """
            a1                                      # map(1)
               65 76616c7565                        #   text(5) "value"
               a1                                   #   map(1)
                  6b 73747275637456616c7565         #     text(11) "structValue"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     65 68656c6c6f                  #       text(5) "hello"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     18 2a                          #       unsigned(42)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
            """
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
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 6c69737456616c7565  #     text(9) "listValue"
                  83                     #     array(3)
                     61 61               #       text(1) "a"
                     61 62               #       text(1) "b"
                     61 63               #       text(1) "c"
            """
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
        body: #hex """
            a1                           # map(1)
               65 76616c7565             #   text(5) "value"
               a1                        #   map(1)
                  69 6c69737456616c7565  #     text(9) "listValue"
                  83                     #     array(3)
                     61 61               #       text(1) "a"
                     61 62               #       text(1) "b"
                     61 63               #       text(1) "c"
            """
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
        body: #hex """
            a1                         # map(1)
               65 76616c7565           #   text(5) "value"
               a1                      #   map(1)
                  68 6d617056616c7565  #     text(8) "mapValue"
                  a2                   #     map(2)
                     62 6b31           #       text(2) "k1"
                     62 7631           #       text(2) "v1"
                     62 6b32           #       text(2) "k2"
                     62 7632           #       text(2) "v2"
            """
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
        body: #hex """
            a1                         # map(1)
               65 76616c7565           #   text(5) "value"
               a1                      #   map(1)
                  68 6d617056616c7565  #     text(8) "mapValue"
                  a2                   #     map(2)
                     62 6b31           #       text(2) "k1"
                     62 7631           #       text(2) "v1"
                     62 6b32           #       text(2) "k2"
                     62 7632           #       text(2) "v2"
            """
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
        body: #hex """
            a1                                  # map(1)
               65 76616c7565                    #   text(5) "value"
               a1                               #   map(1)
                  6a 756e696f6e56616c7565       #     text(10) "unionValue"
                  a1                            #     map(1)
                     6b 737472696e6756616c7565  #       text(11) "stringValue"
                     66 6e6573746564            #       text(6) "nested"
            """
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
        body: #hex """
            a1                                  # map(1)
               65 76616c7565                    #   text(5) "value"
               a1                               #   map(1)
                  6a 756e696f6e56616c7565       #     text(10) "unionValue"
                  a1                            #     map(1)
                     6b 737472696e6756616c7565  #       text(11) "stringValue"
                     66 6e6573746564            #       text(6) "nested"
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               82                                   #   array(2)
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
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               82                                   #   array(2)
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
    }
])

apply ListOfMaps @httpRequestTests([
    {
        id: "RpcV2CborListOfMapsSerialize"
        documentation: "Serializes lists of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfMaps"
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     f5                 #       true
                     62 6b32            #       text(2) "k2"
                     f4                 #       false
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     f4                 #       false
                     62 6b34            #       text(2) "k4"
                     f5                 #       true
                     62 6b35            #       text(2) "k5"
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     04                 #       unsigned(4)
                     62 6b35            #       text(2) "k5"
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     61 61              #       text(1) "a"
                     62 6b32            #       text(2) "k2"
                     61 62              #       text(1) "b"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     61 63              #       text(1) "c"
                     62 6b34            #       text(2) "k4"
                     61 64              #       text(1) "d"
                     62 6b35            #       text(2) "k5"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     43 666f6f          #       bytes(3) h'666f6f'
                     62 6b32            #       text(2) "k2"
                     43 626172          #       bytes(3) h'626172'
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     43 62617a          #       bytes(3) h'62617a'
                     62 6b34            #       text(2) "k4"
                     43 717578          #       bytes(3) h'717578'
                     62 6b35            #       text(2) "k5"
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     62 6b32            #       text(2) "k2"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     62 6b34            #       text(2) "k4"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     62 6b35            #       text(2) "k5"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     63 466f6f          #       text(3) "Foo"
                     62 6b32            #       text(2) "k2"
                     63 426172          #       text(3) "Bar"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     63 42617a          #       text(3) "Baz"
                     62 6b34            #       text(2) "k4"
                     63 466f6f          #       text(3) "Foo"
                     62 6b35            #       text(2) "k5"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     01                 #       unsigned(1)
                     62 6b35            #       text(2) "k5"
                     02                 #       unsigned(2)
            """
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

apply ListOfMaps @httpResponseTests([
    {
        id: "RpcV2CborListOfMapsDeserialize"
        documentation: "Deserializes lists of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     f5                 #       true
                     62 6b32            #       text(2) "k2"
                     f4                 #       false
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     f4                 #       false
                     62 6b34            #       text(2) "k4"
                     f5                 #       true
                     62 6b35            #       text(2) "k5"
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     04                 #       unsigned(4)
                     62 6b35            #       text(2) "k5"
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     61 61              #       text(1) "a"
                     62 6b32            #       text(2) "k2"
                     61 62              #       text(1) "b"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     61 63              #       text(1) "c"
                     62 6b34            #       text(2) "k4"
                     61 64              #       text(1) "d"
                     62 6b35            #       text(2) "k5"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     43 666f6f          #       bytes(3) h'666f6f'
                     62 6b32            #       text(2) "k2"
                     43 626172          #       bytes(3) h'626172'
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     43 62617a          #       bytes(3) h'62617a'
                     62 6b34            #       text(2) "k4"
                     43 717578          #       bytes(3) h'717578'
                     62 6b35            #       text(2) "k5"
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     62 6b32            #       text(2) "k2"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     62 6b34            #       text(2) "k4"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     62 6b35            #       text(2) "k5"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     63 466f6f          #       text(3) "Foo"
                     62 6b32            #       text(2) "k2"
                     63 426172          #       text(3) "Bar"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     63 42617a          #       text(3) "Baz"
                     62 6b34            #       text(2) "k4"
                     63 466f6f          #       text(3) "Foo"
                     62 6b35            #       text(2) "k5"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               82                       #   array(2)
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     01                 #       unsigned(1)
                     62 6b35            #       text(2) "k5"
                     02                 #       unsigned(2)
            """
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

apply ListOfLists @httpRequestTests([
    {
        id: "RpcV2CborListOfListsSerialize"
        documentation: "Serializes lists of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfLists"
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               82                       #   array(2)
                  82                    #     array(2)
                     f5                 #       true
                     f4                 #       false
                  83                    #     array(3)
                     f4                 #       false
                     f5                 #       true
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               82                       #   array(2)
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     04                 #       unsigned(4)
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  82                    #     array(2)
                     61 61              #       text(1) "a"
                     61 62              #       text(1) "b"
                  83                    #     array(3)
                     61 63              #       text(1) "c"
                     61 64              #       text(1) "d"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               82                       #   array(2)
                  82                    #     array(2)
                     43 666f6f          #       bytes(3) h'666f6f'
                     43 626172          #       bytes(3) h'626172'
                  83                    #     array(3)
                     43 62617a          #       bytes(3) h'62617a'
                     43 717578          #       bytes(3) h'717578'
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  82                    #     array(2)
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  83                    #     array(3)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               82                       #   array(2)
                  82                    #     array(2)
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
                  83                    #     array(3)
                     63 42617a          #       text(3) "Baz"
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               82                       #   array(2)
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
            """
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

apply ListOfLists @httpResponseTests([
    {
        id: "RpcV2CborListOfListsDeserialize"
        documentation: "Deserializes lists of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               82                       #   array(2)
                  82                    #     array(2)
                     f5                 #       true
                     f4                 #       false
                  83                    #     array(3)
                     f4                 #       false
                     f5                 #       true
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               82                       #   array(2)
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     04                 #       unsigned(4)
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  82                    #     array(2)
                     61 61              #       text(1) "a"
                     61 62              #       text(1) "b"
                  83                    #     array(3)
                     61 63              #       text(1) "c"
                     61 64              #       text(1) "d"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               82                       #   array(2)
                  82                    #     array(2)
                     43 666f6f          #       bytes(3) h'666f6f'
                     43 626172          #       bytes(3) h'626172'
                  83                    #     array(3)
                     43 62617a          #       bytes(3) h'62617a'
                     43 717578          #       bytes(3) h'717578'
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  82                    #     array(2)
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  83                    #     array(3)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               82                       #   array(2)
                  82                    #     array(2)
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
                  83                    #     array(3)
                     63 42617a          #       text(3) "Baz"
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               82                       #   array(2)
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
            """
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

apply ListOfUnions @httpRequestTests([
    {
        id: "RpcV2CborListOfUnionsSerialize"
        documentation: "Serializes a list of unions with different variants"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ListOfUnions"
        body: #hex """
            a1                                    # map(1)
               66 76616c756573                    #   text(6) "values"
               82                                 #   array(2)
                  a1                              #     map(1)
                     6b 737472696e6756616c7565    #       text(11) "stringValue"
                     65 68656c6c6f                #       text(5) "hello"
                  a1                              #     map(1)
                     6c 696e746567657256616c7565  #       text(12) "integerValue"
                     18 2a                        #       unsigned(42)
            """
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
        body: #hex """
            a1                                    # map(1)
               66 76616c756573                    #   text(6) "values"
               82                                 #   array(2)
                  a1                              #     map(1)
                     6b 737472696e6756616c7565    #       text(11) "stringValue"
                     65 68656c6c6f                #       text(5) "hello"
                  a1                              #     map(1)
                     6c 696e746567657256616c7565  #       text(12) "integerValue"
                     18 2a                        #       unsigned(42)
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a2                                   #   map(2)
                  65 6669727374                     #     text(5) "first"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  66 7365636f6e64                   #     text(6) "second"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a2                                   #   map(2)
                  65 6669727374                     #     text(5) "first"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  66 7365636f6e64                   #     text(6) "second"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     f5                 #       true
                     62 6b32            #       text(2) "k2"
                     f4                 #       false
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     f4                 #       false
                     62 6b34            #       text(2) "k4"
                     f5                 #       true
                     62 6b35            #       text(2) "k5"
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     04                 #       unsigned(4)
                     62 6b35            #       text(2) "k5"
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     61 61              #       text(1) "a"
                     62 6b32            #       text(2) "k2"
                     61 62              #       text(1) "b"
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     61 63              #       text(1) "c"
                     62 6b34            #       text(2) "k4"
                     61 64              #       text(1) "d"
                     62 6b35            #       text(2) "k5"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     43 666f6f          #       bytes(3) h'666f6f'
                     62 6b32            #       text(2) "k2"
                     43 626172          #       bytes(3) h'626172'
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     43 62617a          #       bytes(3) h'62617a'
                     62 6b34            #       text(2) "k4"
                     43 717578          #       bytes(3) h'717578'
                     62 6b35            #       text(2) "k5"
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     62 6b32            #       text(2) "k2"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     62 6b34            #       text(2) "k4"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     62 6b35            #       text(2) "k5"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     63 466f6f          #       text(3) "Foo"
                     62 6b32            #       text(2) "k2"
                     63 426172          #       text(3) "Bar"
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     63 42617a          #       text(3) "Baz"
                     62 6b34            #       text(2) "k4"
                     63 466f6f          #       text(3) "Foo"
                     62 6b35            #       text(2) "k5"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     01                 #       unsigned(1)
                     62 6b35            #       text(2) "k5"
                     02                 #       unsigned(2)
            """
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

apply MapOfMaps @httpResponseTests([
    {
        id: "RpcV2CborMapOfMapsDeserialize"
        documentation: "Deserializes maps of maps for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     f5                 #       true
                     62 6b32            #       text(2) "k2"
                     f4                 #       false
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     f4                 #       false
                     62 6b34            #       text(2) "k4"
                     f5                 #       true
                     62 6b35            #       text(2) "k5"
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     04                 #       unsigned(4)
                     62 6b35            #       text(2) "k5"
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     61 61              #       text(1) "a"
                     62 6b32            #       text(2) "k2"
                     61 62              #       text(1) "b"
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     61 63              #       text(1) "c"
                     62 6b34            #       text(2) "k4"
                     61 64              #       text(1) "d"
                     62 6b35            #       text(2) "k5"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     43 666f6f          #       bytes(3) h'666f6f'
                     62 6b32            #       text(2) "k2"
                     43 626172          #       bytes(3) h'626172'
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     43 62617a          #       bytes(3) h'62617a'
                     62 6b34            #       text(2) "k4"
                     43 717578          #       bytes(3) h'717578'
                     62 6b35            #       text(2) "k5"
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     62 6b32            #       text(2) "k2"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     62 6b34            #       text(2) "k4"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     62 6b35            #       text(2) "k5"
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     63 466f6f          #       text(3) "Foo"
                     62 6b32            #       text(2) "k2"
                     63 426172          #       text(3) "Bar"
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     63 42617a          #       text(3) "Baz"
                     62 6b34            #       text(2) "k4"
                     63 466f6f          #       text(3) "Foo"
                     62 6b35            #       text(2) "k5"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  a2                    #     map(2)
                     62 6b31            #       text(2) "k1"
                     01                 #       unsigned(1)
                     62 6b32            #       text(2) "k2"
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  a3                    #     map(3)
                     62 6b33            #       text(2) "k3"
                     03                 #       unsigned(3)
                     62 6b34            #       text(2) "k4"
                     01                 #       unsigned(1)
                     62 6b35            #       text(2) "k5"
                     02                 #       unsigned(2)
            """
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

apply MapOfLists @httpRequestTests([
    {
        id: "RpcV2CborMapOfListsSerialize"
        documentation: "Serializes maps of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfLists"
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     f5                 #       true
                     f4                 #       false
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     f4                 #       false
                     f5                 #       true
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     04                 #       unsigned(4)
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     61 61              #       text(1) "a"
                     61 62              #       text(1) "b"
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     61 63              #       text(1) "c"
                     61 64              #       text(1) "d"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     43 666f6f          #       bytes(3) h'666f6f'
                     43 626172          #       bytes(3) h'626172'
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     43 62617a          #       bytes(3) h'62617a'
                     43 717578          #       bytes(3) h'717578'
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     63 42617a          #       text(3) "Baz"
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
            """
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

apply MapOfLists @httpResponseTests([
    {
        id: "RpcV2CborMapOfListsDeserialize"
        documentation: "Deserializes maps of lists for all scalar leaf types"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a7                          # map(7)
               68 626f6f6c65616e73      #   text(8) "booleans"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     f5                 #       true
                     f4                 #       false
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     f4                 #       false
                     f5                 #       true
                     f5                 #       true
               68 696e746567657273      #   text(8) "integers"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     04                 #       unsigned(4)
                     05                 #       unsigned(5)
               67 737472696e6773        #   text(7) "strings"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     61 61              #       text(1) "a"
                     61 62              #       text(1) "b"
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     61 63              #       text(1) "c"
                     61 64              #       text(1) "d"
                     61 65              #       text(1) "e"
               65 626c6f6273            #   text(5) "blobs"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     43 666f6f          #       bytes(3) h'666f6f'
                     43 626172          #       bytes(3) h'626172'
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     43 62617a          #       bytes(3) h'62617a'
                     43 717578          #       bytes(3) h'717578'
                     44 71757578        #       bytes(4) h'71757578'
               6a 74696d657374616d7073  #   text(10) "timestamps"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     c1                 #       epoch datetime, tag(1)
                        1a 5fef0d90     #         unsigned(1609502096)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff05f10     #         unsigned(1609588496)
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff1b090     #         unsigned(1609674896)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff30210     #         unsigned(1609761296)
                     c1                 #       epoch datetime, tag(1)
                        1a 5ff45390     #         unsigned(1609847696)
               65 656e756d73            #   text(5) "enums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     63 42617a          #       text(3) "Baz"
                     63 466f6f          #       text(3) "Foo"
                     63 426172          #       text(3) "Bar"
               68 696e74456e756d73      #   text(8) "intEnums"
               a2                       #   map(2)
                  65 6669727374         #     text(5) "first"
                  82                    #     array(2)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
                  66 7365636f6e64       #     text(6) "second"
                  83                    #     array(3)
                     03                 #       unsigned(3)
                     01                 #       unsigned(1)
                     02                 #       unsigned(2)
            """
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

apply MapOfUnions @httpRequestTests([
    {
        id: "RpcV2CborMapOfUnionsSerialize"
        documentation: "Serializes a map of unions with different variants"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/MapOfUnions"
        body: #hex """
            a1                                    # map(1)
               66 76616c756573                    #   text(6) "values"
               a2                                 #   map(2)
                  65 6669727374                   #     text(5) "first"
                  a1                              #     map(1)
                     6b 737472696e6756616c7565    #       text(11) "stringValue"
                     65 68656c6c6f                #       text(5) "hello"
                  66 7365636f6e64                 #     text(6) "second"
                  a1                              #     map(1)
                     6c 696e746567657256616c7565  #       text(12) "integerValue"
                     18 2a                        #       unsigned(42)
            """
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
        body: #hex """
            a1                                    # map(1)
               66 76616c756573                    #   text(6) "values"
               a2                                 #   map(2)
                  65 6669727374                   #     text(5) "first"
                  a1                              #     map(1)
                     6b 737472696e6756616c7565    #       text(11) "stringValue"
                     65 68656c6c6f                #       text(5) "hello"
                  66 7365636f6e64                 #     text(6) "second"
                  a1                              #     map(1)
                     6c 696e746567657256616c7565  #       text(12) "integerValue"
                     18 2a                        #       unsigned(42)
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               83                                   #   array(3)
                  f6                                #     null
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
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               83                                   #   array(3)
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  f6                                #     null
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               83                                   #   array(3)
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
                  f6                                #     null
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               83                                   #   array(3)
                  f6                                #     null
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
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               83                                   #   array(3)
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  f6                                #     null
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               83                                   #   array(3)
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
                  f6                                #     null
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a3                                   #   map(3)
                  61 61                             #     text(1) "a"
                  f6                                #     null
                  61 62                             #     text(1) "b"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  61 63                             #     text(1) "c"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a3                                   #   map(3)
                  61 61                             #     text(1) "a"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  61 62                             #     text(1) "b"
                  f6                                #     null
                  61 63                             #     text(1) "c"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a3                                   #   map(3)
                  61 61                             #     text(1) "a"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  61 62                             #     text(1) "b"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
                  61 63                             #     text(1) "c"
                  f6                                #     null
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a3                                   #   map(3)
                  61 61                             #     text(1) "a"
                  f6                                #     null
                  61 62                             #     text(1) "b"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  61 63                             #     text(1) "c"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a3                                   #   map(3)
                  61 61                             #     text(1) "a"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  61 62                             #     text(1) "b"
                  f6                                #     null
                  61 63                             #     text(1) "c"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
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
        body: #hex """
            a1                                      # map(1)
               66 76616c756573                      #   text(6) "values"
               a3                                   #   map(3)
                  61 61                             #     text(1) "a"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 666f6f                      #       text(3) "foo"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  61 62                             #     text(1) "b"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     63 626172                      #       text(3) "bar"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
                  61 63                             #     text(1) "c"
                  f6                                #     null
            """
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
        body: #hex """
            a1                                       # map(1)
               65 76616c7565                         #   text(5) "value"
               a2                                    #   map(2)
                  6c 737472696e674d656d626572        #     text(12) "stringMember"
                  66 6c6576656c31                    #     text(6) "level1"
                  6f 7265637572736976654d656d626572  #     text(15) "recursiveMember"
                  a1                                 #     map(1)
                     6c 737472696e674d656d626572     #       text(12) "stringMember"
                     66 6c6576656c32                 #       text(6) "level2"
            """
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
        body: #hex """
            a1                                       # map(1)
               65 76616c7565                         #   text(5) "value"
               a1                                    #   map(1)
                  6d 7265637572736976654c697374      #     text(13) "recursiveList"
                  82                                 #     array(2)
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        67 696e4c69737431            #         text(7) "inList1"
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        67 696e4c69737432            #         text(7) "inList2"
            """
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
        body: #hex """
            a1                                       # map(1)
               65 76616c7565                         #   text(5) "value"
               a1                                    #   map(1)
                  6c 7265637572736976654d6170        #     text(12) "recursiveMap"
                  a2                                 #     map(2)
                     64 6b657931                     #       text(4) "key1"
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        66 696e4d617031              #         text(6) "inMap1"
                     64 6b657932                     #       text(4) "key2"
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        66 696e4d617032              #         text(6) "inMap2"
            """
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
        body: #hex """
            a1                                       # map(1)
               65 76616c7565                         #   text(5) "value"
               a2                                    #   map(2)
                  6c 737472696e674d656d626572        #     text(12) "stringMember"
                  66 6c6576656c31                    #     text(6) "level1"
                  6f 7265637572736976654d656d626572  #     text(15) "recursiveMember"
                  a1                                 #     map(1)
                     6c 737472696e674d656d626572     #       text(12) "stringMember"
                     66 6c6576656c32                 #       text(6) "level2"
            """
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
        body: #hex """
            a1                                       # map(1)
               65 76616c7565                         #   text(5) "value"
               a1                                    #   map(1)
                  6d 7265637572736976654c697374      #     text(13) "recursiveList"
                  82                                 #     array(2)
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        67 696e4c69737431            #         text(7) "inList1"
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        67 696e4c69737432            #         text(7) "inList2"
            """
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
        body: #hex """
            a1                                       # map(1)
               65 76616c7565                         #   text(5) "value"
               a1                                    #   map(1)
                  6c 7265637572736976654d6170        #     text(12) "recursiveMap"
                  a2                                 #     map(2)
                     64 6b657931                     #       text(4) "key1"
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        66 696e4d617031              #         text(6) "inMap1"
                     64 6b657932                     #       text(4) "key2"
                     a1                              #       map(1)
                        6c 737472696e674d656d626572  #         text(12) "stringMember"
                        66 696e4d617032              #         text(6) "inMap2"
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               a1                                  #   map(1)
                  6e 72656375727369766556616c7565  #     text(14) "recursiveValue"
                  a1                               #     map(1)
                     6b 737472696e6756616c7565     #       text(11) "stringValue"
                     66 6e6573746564               #       text(6) "nested"
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               a1                                  #   map(1)
                  6b 73747275637456616c7565        #     text(11) "structValue"
                  a1                               #     map(1)
                     65 76616c7565                 #       text(5) "value"
                     a1                            #       map(1)
                        6b 737472696e6756616c7565  #         text(11) "stringValue"
                        64 64656570                #         text(4) "deep"
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               a1                                  #   map(1)
                  6e 72656375727369766556616c7565  #     text(14) "recursiveValue"
                  a1                               #     map(1)
                     6b 737472696e6756616c7565     #       text(11) "stringValue"
                     66 6e6573746564               #       text(6) "nested"
            """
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
        body: #hex """
            a1                                     # map(1)
               65 76616c7565                       #   text(5) "value"
               a1                                  #   map(1)
                  6b 73747275637456616c7565        #     text(11) "structValue"
                  a1                               #     map(1)
                     65 76616c7565                 #       text(5) "value"
                     a1                            #       map(1)
                        6b 737472696e6756616c7565  #         text(11) "stringValue"
                        64 64656570                #         text(4) "deep"
            """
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
        body: #hex """
            a0  # map(0)
            """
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
        body: #hex """
            a0  # map(0)
            """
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
        body: #hex """
            a0  # map(0)
            """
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
        body: #hex """
            a2                                                                      # map(2)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 27                                                                #   text(39) "smithy.protocoltests.corpus#SimpleError"
                  736d697468792e70726f746f636f6c74657374732e636f727075732353696d70
                  6c654572726f72
               67 6d657373616765                                                    #   text(7) "message"
               64 6f6f7073                                                          #   text(4) "oops"
            """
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
        body: #hex """
            a4                                                                      # map(4)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 28                                                                #   text(40) "smithy.protocoltests.corpus#ComplexError"
                  736d697468792e70726f746f636f6c74657374732e636f7270757323436f6d70
                  6c65784572726f72
               67 6d657373616765                                                    #   text(7) "message"
               74 736f6d657468696e672077656e742077726f6e67                          #   text(20) "something went wrong"
               64 636f6465                                                          #   text(4) "code"
               18 2a                                                                #   unsigned(42)
               66 6e6573746564                                                      #   text(6) "nested"
               a2                                                                   #   map(2)
                  6c 737472696e674d656d626572                                       #     text(12) "stringMember"
                  6b 6e657374656456616c7565                                         #     text(11) "nestedValue"
                  6d 696e74656765724d656d626572                                     #     text(13) "integerMember"
                  18 63                                                             #     unsigned(99)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            message: "something went wrong"
            code: 42
            nested: { stringMember: "nestedValue", integerMember: 99 }
        }
    }
])
