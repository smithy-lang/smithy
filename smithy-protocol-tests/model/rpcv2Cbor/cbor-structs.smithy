$version: "2"

namespace smithy.protocoltests.rpcv2Cbor

use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

@httpRequestTests([
    {
        id: "RpcV2CborSimpleScalarProperties"
        protocol: rpcv2Cbor
        documentation: "Serializes simple scalar properties"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                                        # map(*)
               69 6279746556616c7565                  #   text(9) "byteValue"
               05                                     #   unsigned(5)
               6b 646f75626c6556616c7565              #   text(11) "doubleValue"
               fb 3ffe395810624dd3                    #   float64(1.889)
               71 66616c7365426f6f6c65616e56616c7565  #   text(17) "falseBooleanValue"
               f4                                     #   false
               6a 666c6f617456616c7565                #   text(10) "floatValue"
               fa 40f40000                            #   float32(7.625)
               6c 696e746567657256616c7565            #   text(12) "integerValue"
               19 0100                                #   unsigned(256)
               69 6c6f6e6756616c7565                  #   text(9) "longValue"
               19 2691                                #   unsigned(9873)
               6a 73686f727456616c7565                #   text(10) "shortValue"
               19 26aa                                #   unsigned(9898)
               6b 737472696e6756616c7565              #   text(11) "stringValue"
               66 73696d706c65                        #   text(6) "simple"
               70 74727565426f6f6c65616e56616c7565    #   text(16) "trueBooleanValue"
               f5                                     #   true
               69 626c6f6256616c7565                  #   text(9) "blobValue"
               43 666f6f                              #   bytes(3) "foo"
            ff                                        # break
            """
        params: {
            byteValue: 5
            doubleValue: 1.889
            falseBooleanValue: false
            floatValue: 7.625
            integerValue: 256
            longValue: 9873
            shortValue: 9898
            stringValue: "simple"
            trueBooleanValue: true
            blobValue: "foo"
        }
    }
    {
        id: "RpcV2CborSimpleScalarPropertiesUsingIndefiniteLength"
        protocol: rpcv2Cbor
        documentation: """
            The server should be capable of deserializing simple scalar properties
            encoded using a map with a definite length. The server should also be able to parse
            a key encoded using an indefinite length string."""
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            aa                                      # map(10)
               69 6279746556616c7565                #   text(9) "byteValue"
               05                                   #   unsigned(5)
               7f                                   #   text(*)
                  66 646f75626c65                   #     text(6) "double"
                  65 56616c7565                     #     text(5) "Value"
               ff                                   #   break
               fb 3ffe395810624dd3                  #   float64(1.889)
               7f                                   #   text(*)
                  65 66616c7365                     #     text(5) "false"
                  67 426f6f6c65616e                 #     text(7) "Boolean"
                  65 56616c7565                     #     text(5) "Value"
               ff                                   #   break
               f4                                   #   false
               6a 666c6f617456616c7565              #   text(10) "floatValue"
               fa 40f40000                          #   float32(7.625)
               6c 696e746567657256616c7565          #   text(12) "integerValue"
               19 0100                              #   unsigned(256)
               69 6c6f6e6756616c7565                #   text(9) "longValue"
               19 2691                              #   unsigned(9873)
               6a 73686f727456616c7565              #   text(10) "shortValue"
               19 26aa                              #   unsigned(9898)
               7f                                   #   text(*)
                  66 737472696e67                   #     text(6) "string"
                  65 56616c7565                     #     text(5) "Value"
               ff                                   #   break
               66 73696d706c65                      #   text(6) "simple"
               70 74727565426f6f6c65616e56616c7565  #   text(16) "trueBooleanValue"
               f5                                   #   true
               69 626c6f6256616c7565                #   text(9) "blobValue"
               43 666f6f                            #   bytes(3) "foo"
            """
        params: {
            byteValue: 5
            doubleValue: 1.889
            falseBooleanValue: false
            floatValue: 7.625
            integerValue: 256
            longValue: 9873
            shortValue: 9898
            stringValue: "simple"
            trueBooleanValue: true
            blobValue: "foo"
        }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborClientDoesntSerializeNullStructureValues"
        documentation: "RpcV2 Cbor should not serialize null structure values"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex "bf ff"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: { stringValue: null }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborServerDoesntDeSerializeNullStructureValues"
        documentation: "RpcV2 Cbor should not deserialize null structure values"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                            # map(*)
               6b 737472696e6756616c7565  #   text(11) "stringValue"
               f6                         #   null
            ff                            # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {}
        appliesTo: "server"
    }
    {
        id: "RpcV2CborSupportsNaNFloatInputs"
        protocol: rpcv2Cbor
        documentation: "Supports handling NaN float values."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                            # map(*)
               6b 646f75626c6556616c7565  #   text(11) "doubleValue"
               fb 7ff8000000000000        #   float64(NaN)
               6a 666c6f617456616c7565    #   text(10) "floatValue"
               fa 7fc00000                #   float32(NaN)
            ff                            # break
            """
        params: { doubleValue: "NaN", floatValue: "NaN" }
    }
    {
        id: "RpcV2CborSupportsInfinityFloatInputs"
        protocol: rpcv2Cbor
        documentation: "Supports handling Infinity float values."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                            # map(*)
               6b 646f75626c6556616c7565  #   text(11) "doubleValue"
               fb 7ff0000000000000        #   float64(Infinity)
               6a 666c6f617456616c7565    #   text(10) "floatValue"
               fa 7f800000                #   float32(Infinity)
            ff                            # break
            """
        params: { doubleValue: "Infinity", floatValue: "Infinity" }
    }
    {
        id: "RpcV2CborSupportsNegativeInfinityFloatInputs"
        protocol: rpcv2Cbor
        documentation: "Supports handling Infinity float values."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                            # map(*)
               6b 646f75626c6556616c7565  #   text(11) "doubleValue"
               fb fff0000000000000        #   float64(-Infinity)
               6a 666c6f617456616c7565    #   text(10) "floatValue"
               fa ff800000                #   float32(-Infinity)
            ff                            # break
            """
        params: { doubleValue: "-Infinity", floatValue: "-Infinity" }
    }
    {
        id: "RpcV2CborIndefiniteLengthStringsCanBeDeserialized"
        protocol: rpcv2Cbor
        documentation: "The server should be capable of deserializing indefinite length text strings."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            a1                                           # map(1)
               6b 737472696e6756616c7565                 #   text(11) "stringValue"
               7f                                        #   text(*)
                  78 1d                                  #     text(29) "An example indefinite string,"
                     416e206578616d706c6520696e646566696e69746520737472696e672c
                  71 206368756e6b6564206f6e20636f6d6d61  #     text(17) " chunked on comma"
               ff                                        #   break
            """
        params: { stringValue: "An example indefinite string, chunked on comma" }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborIndefiniteLengthByteStringsCanBeDeserialized"
        protocol: rpcv2Cbor
        documentation: "The server should be capable of deserializing indefinite length byte strings."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            a1                                           # map(1)
               69 626c6f6256616c7565                     #   text(9) "blobValue"
               5f                                        #   bytes(*)
                  58 22                                  #     bytes(34) "An example indefinite-byte string,"
                     416e206578616d706c6520696e646566696e6974652d6279746520737472696e
                     672c
                  51 206368756e6b6564206f6e20636f6d6d61  #     bytes(17) " chunked on comma"
               ff                                        #   break
            """
        params: { blobValue: "An example indefinite-byte string, chunked on comma" }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborSupportsUpcastingData"
        protocol: rpcv2Cbor
        documentation: "Supports upcasting from a smaller byte representation of the same data type."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                              # map(*)
               6b 646f75626c6556616c7565    #   text(11) "doubleValue"
               f9 3e00                      #   float16(1.5)
               6a 666c6f617456616c7565      #   text(10) "floatValue"
               f9 47a0                      #   float16(7.625)
               6c 696e746567657256616c7565  #   text(12) "integerValue"
               18 38                        #   unsigned(56)
               69 6c6f6e6756616c7565        #   text(9) "longValue"
               19 0100                      #   unsigned(256)
               6a 73686f727456616c7565      #   text(10) "shortValue"
               0a                           #   unsigned(10)
            ff                              # break
            """
        params: { doubleValue: 1.5, floatValue: 7.625, integerValue: 56, longValue: 256, shortValue: 10 }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborExtraFieldsInTheBodyShouldBeSkippedByServers"
        protocol: rpcv2Cbor
        documentation: """
            The server should skip over additional fields that are not part of the structure. This allows a
            client generated against a newer Smithy model to be able to communicate with a server that is
            generated against an older Smithy model."""
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                                                     # map(*)
               69 6279746556616c7565                               #   text(9) "byteValue"
               05                                                  #   unsigned(5)
               6b 646f75626c6556616c7565                           #   text(11) "doubleValue"
               fb 3ffe395810624dd3                                 #   float64(1.889)
               71 66616c7365426f6f6c65616e56616c7565               #   text(17) "falseBooleanValue"
               f4                                                  #   false
               6a 666c6f617456616c7565                             #   text(10) "floatValue"
               fa 40f40000                                         #   float32(7.625)
               6b 65787472614f626a656374                           #   text(11) "extraObject"
               bf                                                  #   map(*)
                  73 696e646566696e6974654c656e6774684d6170        #     text(19) "indefiniteLengthMap"
                  bf                                               #     map(*)
                     6b 77697468416e4172726179                     #       text(11) "withAnArray"
                     9f                                            #       array(*)
                        01                                         #         unsigned(1)
                        02                                         #         unsigned(2)
                        03                                         #         unsigned(3)
                     ff                                            #       break
                  ff                                               #     break
                  71 646566696e6974654c656e6774684d6170            #     text(17) "definiteLengthMap"
                  a3                                               #     map(3)
                     72 7769746841446566696e6974654172726179       #       text(18) "withADefiniteArray"
                     83                                            #       array(3)
                        01                                         #         unsigned(1)
                        02                                         #         unsigned(2)
                        03                                         #         unsigned(3)
                     78 1d                                         #       text(29) "andSomeIndefiniteLengthString"
                        616e64536f6d65496e646566696e6974654c656e677468537472696e67
                     78 1f                                         #       text(31) "that has, been chunked on comma"
                        74686174206861732c206265656e206368756e6b6564206f6e20636f6d6d61
                     6c 6e6f726d616c537472696e67                   #       text(12) "normalString"
                     63 666f6f                                     #       text(3) "foo"
                  6a 73686f727456616c7565                          #     text(10) "shortValue"
                  19 270f                                          #     unsigned(9999)
                  6e 736f6d654f746865724669656c64                  #     text(14) "someOtherField"
                  76 746869732073686f756c6420626520736b6970706564  #     text(22) "this should be skipped"
               ff                                                  #   break
               6c 696e746567657256616c7565                         #   text(12) "integerValue"
               19 0100                                             #   unsigned(256)
               69 6c6f6e6756616c7565                               #   text(9) "longValue"
               19 2691                                             #   unsigned(9873)
               6a 73686f727456616c7565                             #   text(10) "shortValue"
               19 26aa                                             #   unsigned(9898)
               6b 737472696e6756616c7565                           #   text(11) "stringValue"
               66 73696d706c65                                     #   text(6) "simple"
               70 74727565426f6f6c65616e56616c7565                 #   text(16) "trueBooleanValue"
               f5                                                  #   true
               69 626c6f6256616c7565                               #   text(9) "blobValue"
               43 666f6f                                           #   bytes(3) "foo"
            ff                                                     # break
            """
        params: {
            byteValue: 5
            doubleValue: 1.889
            falseBooleanValue: false
            floatValue: 7.625
            integerValue: 256
            longValue: 9873
            shortValue: 9898
            stringValue: "simple"
            trueBooleanValue: true
            blobValue: "foo"
        }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborServersShouldHandleNoAcceptHeader"
        protocol: rpcv2Cbor
        documentation: "Servers should tolerate requests without an Accept header set."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        requireHeaders: ["Content-Length"]
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/SimpleScalarProperties"
        body: #hex """
            bf                                        # map(*)
               69 6279746556616c7565                  #   text(9) "byteValue"
               05                                     #   unsigned(5)
               6b 646f75626c6556616c7565              #   text(11) "doubleValue"
               fb 3ffe395810624dd3                    #   float64(1.889)
               71 66616c7365426f6f6c65616e56616c7565  #   text(17) "falseBooleanValue"
               f4                                     #   false
               6a 666c6f617456616c7565                #   text(10) "floatValue"
               fa 40f40000                            #   float32(7.625)
               6c 696e746567657256616c7565            #   text(12) "integerValue"
               19 0100                                #   unsigned(256)
               69 6c6f6e6756616c7565                  #   text(9) "longValue"
               19 2691                                #   unsigned(9873)
               6a 73686f727456616c7565                #   text(10) "shortValue"
               19 26aa                                #   unsigned(9898)
               6b 737472696e6756616c7565              #   text(11) "stringValue"
               66 73696d706c65                        #   text(6) "simple"
               70 74727565426f6f6c65616e56616c7565    #   text(16) "trueBooleanValue"
               f5                                     #   true
               69 626c6f6256616c7565                  #   text(9) "blobValue"
               43 666f6f                              #   bytes(3) "foo"
            ff                                        # break
            """
        params: {
            byteValue: 5
            doubleValue: 1.889
            falseBooleanValue: false
            floatValue: 7.625
            integerValue: 256
            longValue: 9873
            shortValue: 9898
            stringValue: "simple"
            trueBooleanValue: true
            blobValue: "foo"
        }
        appliesTo: "server"
    }
])
@httpResponseTests([
    {
        id: "RpcV2CborSimpleScalarProperties"
        protocol: rpcv2Cbor
        documentation: "Serializes simple scalar properties"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                                        # map(*)
               70 74727565426f6f6c65616e56616c7565    #   text(16) "trueBooleanValue"
               f5                                     #   true
               71 66616c7365426f6f6c65616e56616c7565  #   text(17) "falseBooleanValue"
               f4                                     #   false
               69 6279746556616c7565                  #   text(9) "byteValue"
               05                                     #   unsigned(5)
               6b 646f75626c6556616c7565              #   text(11) "doubleValue"
               fb 3ffe395810624dd3                    #   float64(1.889)
               6a 666c6f617456616c7565                #   text(10) "floatValue"
               fa 40f40000                            #   float32(7.625)
               6c 696e746567657256616c7565            #   text(12) "integerValue"
               19 0100                                #   unsigned(256)
               6a 73686f727456616c7565                #   text(10) "shortValue"
               19 26aa                                #   unsigned(9898)
               6b 737472696e6756616c7565              #   text(11) "stringValue"
               66 73696d706c65                        #   text(6) "simple"
               69 626c6f6256616c7565                  #   text(9) "blobValue"
               43 666f6f                              #   bytes(3) "foo"
            ff                                        # break
            """
        code: 200
        params: {
            trueBooleanValue: true
            falseBooleanValue: false
            byteValue: 5
            doubleValue: 1.889
            floatValue: 7.625
            integerValue: 256
            shortValue: 9898
            stringValue: "simple"
            blobValue: "foo"
        }
    }
    {
        id: "RpcV2CborSimpleScalarPropertiesUsingDefiniteLength"
        protocol: rpcv2Cbor
        documentation: "Deserializes simple scalar properties encoded using a map with definite length"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        bodyMediaType: "application/cbor"
        body: #hex """
            a9                                        # map(9)
               70 74727565426f6f6c65616e56616c7565    #   text(16) "trueBooleanValue"
               f5                                     #   true
               71 66616c7365426f6f6c65616e56616c7565  #   text(17) "falseBooleanValue"
               f4                                     #   false
               69 6279746556616c7565                  #   text(9) "byteValue"
               05                                     #   unsigned(5)
               6b 646f75626c6556616c7565              #   text(11) "doubleValue"
               fb 3ffe395810624dd3                    #   float64(1.889)
               6a 666c6f617456616c7565                #   text(10) "floatValue"
               fa 40f40000                            #   float32(7.625)
               6c 696e746567657256616c7565            #   text(12) "integerValue"
               19 0100                                #   unsigned(256)
               6a 73686f727456616c7565                #   text(10) "shortValue"
               19 26aa                                #   unsigned(9898)
               6b 737472696e6756616c7565              #   text(11) "stringValue"
               66 73696d706c65                        #   text(6) "simple"
               69 626c6f6256616c7565                  #   text(9) "blobValue"
               43 666f6f                              #   bytes(3) "foo"
            """
        code: 200
        params: {
            trueBooleanValue: true
            falseBooleanValue: false
            byteValue: 5
            doubleValue: 1.889
            floatValue: 7.625
            integerValue: 256
            shortValue: 9898
            stringValue: "simple"
            blobValue: "foo"
        }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborClientDoesntDeserializeNullStructureValues"
        documentation: "RpcV2 Cbor should not deserialize null structure values"
        protocol: rpcv2Cbor
        body: #hex """
            bf                            # map(*)
               6b 737472696e6756616c7565  #   text(11) "stringValue"
               f6                         #   null
            ff                            # break
            """
        code: 200
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {}
        appliesTo: "client"
    }
    {
        id: "RpcV2CborServerDoesntSerializeNullStructureValues"
        documentation: "RpcV2 Cbor should not serialize null structure values"
        protocol: rpcv2Cbor
        body: #hex "bf ff"
        code: 200
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { stringValue: null }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborSupportsNaNFloatOutputs"
        protocol: rpcv2Cbor
        documentation: "Supports handling NaN float values."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        code: 200
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                            # map(*)
               6b 646f75626c6556616c7565  #   text(11) "doubleValue"
               fb 7ff8000000000000        #   float64(NaN)
               6a 666c6f617456616c7565    #   text(10) "floatValue"
               fa 7fc00000                #   float32(NaN)
            ff                            # break
            """
        params: { doubleValue: "NaN", floatValue: "NaN" }
    }
    {
        id: "RpcV2CborSupportsInfinityFloatOutputs"
        protocol: rpcv2Cbor
        documentation: "Supports handling Infinity float values."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        code: 200
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                            # map(*)
               6b 646f75626c6556616c7565  #   text(11) "doubleValue"
               fb 7ff0000000000000        #   float64(Infinity)
               6a 666c6f617456616c7565    #   text(10) "floatValue"
               fa 7f800000                #   float32(Infinity)
            ff                            # break
            """
        params: { doubleValue: "Infinity", floatValue: "Infinity" }
    }
    {
        id: "RpcV2CborSupportsNegativeInfinityFloatOutputs"
        protocol: rpcv2Cbor
        documentation: "Supports handling Negative Infinity float values."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        code: 200
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                            # map(*)
               6b 646f75626c6556616c7565  #   text(11) "doubleValue"
               fb fff0000000000000        #   float64(-Infinity)
               6a 666c6f617456616c7565    #   text(10) "floatValue"
               fa ff800000                #   float32(-Infinity)
            ff                            # break
            """
        params: { doubleValue: "-Infinity", floatValue: "-Infinity" }
    }
    {
        id: "RpcV2CborSupportsUpcastingDataOnDeserialize"
        protocol: rpcv2Cbor
        documentation: "Supports upcasting from a smaller byte representation of the same data type."
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        code: 200
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                              # map(*)
               6b 646f75626c6556616c7565    #   text(11) "doubleValue"
               f9 3e00                      #   float16(1.5)
               6a 666c6f617456616c7565      #   text(10) "floatValue"
               f9 47a0                      #   float16(7.625)
               6c 696e746567657256616c7565  #   text(12) "integerValue"
               18 38                        #   unsigned(56)
               69 6c6f6e6756616c7565        #   text(9) "longValue"
               19 0100                      #   unsigned(256)
               6a 73686f727456616c7565      #   text(10) "shortValue"
               0a                           #   unsigned(10)
            ff                              # break
            """
        params: { doubleValue: 1.5, floatValue: 7.625, integerValue: 56, longValue: 256, shortValue: 10 }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborExtraFieldsInTheBodyShouldBeSkippedByClients"
        protocol: rpcv2Cbor
        documentation: """
            The client should skip over additional fields that are not part of the structure. This allows a
            client generated against an older Smithy model to be able to communicate with a server that is
            generated against a newer Smithy model."""
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        code: 200
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                                                     # map(*)
               69 6279746556616c7565                               #   text(9) "byteValue"
               05                                                  #   unsigned(5)
               6b 646f75626c6556616c7565                           #   text(11) "doubleValue"
               fb 3ffe395810624dd3                                 #   float64(1.889)
               71 66616c7365426f6f6c65616e56616c7565               #   text(17) "falseBooleanValue"
               f4                                                  #   false
               6a 666c6f617456616c7565                             #   text(10) "floatValue"
               fa 40f40000                                         #   float32(7.625)
               6b 65787472614f626a656374                           #   text(11) "extraObject"
               bf                                                  #   map(*)
                  73 696e646566696e6974654c656e6774684d6170        #     text(19) "indefiniteLengthMap"
                  bf                                               #     map(*)
                     6b 77697468416e4172726179                     #       text(11) "withAnArray"
                     9f                                            #       array(*)
                        01                                         #         unsigned(1)
                        02                                         #         unsigned(2)
                        03                                         #         unsigned(3)
                     ff                                            #       break
                  ff                                               #     break
                  71 646566696e6974654c656e6774684d6170            #     text(17) "definiteLengthMap"
                  a3                                               #     map(3)
                     72 7769746841446566696e6974654172726179       #       text(18) "withADefiniteArray"
                     83                                            #       array(3)
                        01                                         #         unsigned(1)
                        02                                         #         unsigned(2)
                        03                                         #         unsigned(3)
                     78 1d                                         #       text(29) "andSomeIndefiniteLengthString"
                        616e64536f6d65496e646566696e6974654c656e677468537472696e67
                     78 1f                                         #       text(31) "that has, been chunked on comma"
                        74686174206861732c206265656e206368756e6b6564206f6e20636f6d6d61
                     6c 6e6f726d616c537472696e67                   #       text(12) "normalString"
                     63 666f6f                                     #       text(3) "foo"
                  6a 73686f727456616c7565                          #     text(10) "shortValue"
                  19 270f                                          #     unsigned(9999)
                  6e 736f6d654f746865724669656c64                  #     text(14) "someOtherField"
                  76 746869732073686f756c6420626520736b6970706564  #     text(22) "this should be skipped"
               ff                                                  #   break
               6c 696e746567657256616c7565                         #   text(12) "integerValue"
               19 0100                                             #   unsigned(256)
               69 6c6f6e6756616c7565                               #   text(9) "longValue"
               19 2691                                             #   unsigned(9873)
               6a 73686f727456616c7565                             #   text(10) "shortValue"
               19 26aa                                             #   unsigned(9898)
               6b 737472696e6756616c7565                           #   text(11) "stringValue"
               66 73696d706c65                                     #   text(6) "simple"
               70 74727565426f6f6c65616e56616c7565                 #   text(16) "trueBooleanValue"
               f5                                                  #   true
               69 626c6f6256616c7565                               #   text(9) "blobValue"
               43 666f6f                                           #   bytes(3) "foo"
            ff                                                     # break
            """
        params: {
            byteValue: 5
            doubleValue: 1.889
            falseBooleanValue: false
            floatValue: 7.625
            integerValue: 256
            longValue: 9873
            shortValue: 9898
            stringValue: "simple"
            trueBooleanValue: true
            blobValue: "foo"
        }
        appliesTo: "client"
    }
])
operation SimpleScalarProperties {
    input: SimpleScalarStructure
    output: SimpleScalarStructure
}

apply RecursiveShapes @httpRequestTests([
    {
        id: "RpcV2CborRecursiveShapes"
        documentation: "Serializes recursive structures"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RecursiveShapes"
        body: #hex """
            bf                                          # map(*)
               66 6e6573746564                          #   text(6) "nested"
               bf                                       #   map(*)
                  63 666f6f                             #     text(3) "foo"
                  64 466f6f31                           #     text(4) "Foo1"
                  66 6e6573746564                       #     text(6) "nested"
                  bf                                    #     map(*)
                     63 626172                          #       text(3) "bar"
                     64 42617231                        #       text(4) "Bar1"
                     6f 7265637572736976654d656d626572  #       text(15) "recursiveMember"
                     bf                                 #       map(*)
                        63 666f6f                       #         text(3) "foo"
                        64 466f6f32                     #         text(4) "Foo2"
                        66 6e6573746564                 #         text(6) "nested"
                        bf                              #         map(*)
                           63 626172                    #           text(3) "bar"
                           64 42617232                  #           text(4) "Bar2"
                        ff                              #         break
                     ff                                 #       break
                  ff                                    #     break
               ff                                       #   break
            ff                                          # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: {
                foo: "Foo1"
                nested: {
                    bar: "Bar1"
                    recursiveMember: {
                        foo: "Foo2"
                        nested: { bar: "Bar2" }
                    }
                }
            }
        }
    }
])

apply RecursiveShapes @httpResponseTests([
    {
        id: "RpcV2CborRecursiveShapes"
        documentation: "Serializes recursive structures"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                          # map(*)
               66 6e6573746564                          #   text(6) "nested"
               bf                                       #   map(*)
                  63 666f6f                             #     text(3) "foo"
                  64 466f6f31                           #     text(4) "Foo1"
                  66 6e6573746564                       #     text(6) "nested"
                  bf                                    #     map(*)
                     63 626172                          #       text(3) "bar"
                     64 42617231                        #       text(4) "Bar1"
                     6f 7265637572736976654d656d626572  #       text(15) "recursiveMember"
                     bf                                 #       map(*)
                        63 666f6f                       #         text(3) "foo"
                        64 466f6f32                     #         text(4) "Foo2"
                        66 6e6573746564                 #         text(6) "nested"
                        bf                              #         map(*)
                           63 626172                    #           text(3) "bar"
                           64 42617232                  #           text(4) "Bar2"
                        ff                              #         break
                     ff                                 #       break
                  ff                                    #     break
               ff                                       #   break
            ff                                          # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            nested: {
                foo: "Foo1"
                nested: {
                    bar: "Bar1"
                    recursiveMember: {
                        foo: "Foo2"
                        nested: { bar: "Bar2" }
                    }
                }
            }
        }
    }
    {
        id: "RpcV2CborRecursiveShapesUsingDefiniteLength"
        documentation: "Deserializes recursive structures encoded using a map with definite length"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                          # map(1)
               66 6e6573746564                          #   text(6) "nested"
               a2                                       #   map(2)
                  63 666f6f                             #     text(3) "foo"
                  64 466f6f31                           #     text(4) "Foo1"
                  66 6e6573746564                       #     text(6) "nested"
                  a2                                    #     map(2)
                     63 626172                          #       text(3) "bar"
                     64 42617231                        #       text(4) "Bar1"
                     6f 7265637572736976654d656d626572  #       text(15) "recursiveMember"
                     a2                                 #       map(2)
                        63 666f6f                       #         text(3) "foo"
                        64 466f6f32                     #         text(4) "Foo2"
                        66 6e6573746564                 #         text(6) "nested"
                        a1                              #         map(1)
                           63 626172                    #           text(3) "bar"
                           64 42617232                  #           text(4) "Bar2"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            nested: {
                foo: "Foo1"
                nested: {
                    bar: "Bar1"
                    recursiveMember: {
                        foo: "Foo2"
                        nested: { bar: "Bar2" }
                    }
                }
            }
        }
        appliesTo: "client"
    }
])

operation RecursiveShapes {
    input: RecursiveShapesInputOutput
    output: RecursiveShapesInputOutput
}

structure RecursiveShapesInputOutput {
    nested: RecursiveShapesInputOutputNested1
}

structure RecursiveShapesInputOutputNested1 {
    foo: String
    nested: RecursiveShapesInputOutputNested2
}

structure RecursiveShapesInputOutputNested2 {
    bar: String
    recursiveMember: RecursiveShapesInputOutputNested1
}

structure SimpleScalarStructure {
    trueBooleanValue: Boolean
    falseBooleanValue: Boolean
    byteValue: Byte
    doubleValue: Double
    floatValue: Float
    integerValue: Integer
    longValue: Long
    shortValue: Short
    stringValue: String
    blobValue: Blob
}
