$version: "2"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply NamedScalarMembers @httpRequestTests([
    {
        id: "RpcV2CborNamedScalarMembersSerialize"
        documentation: """
            rpcv2Cbor ignores @jsonName and @xmlName, so every member
            serializes under its own name even though both traits are present
            on all of them"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedScalarMembers"
        body: #hex """
            ac                                    # map(12)
               6d 626f6f6c65616e4d656d626572      #   text(13) "booleanMember"
               f5                                 #   true
               6a 627974654d656d626572            #   text(10) "byteMember"
               07                                 #   unsigned(7)
               6b 73686f72744d656d626572          #   text(11) "shortMember"
               19 012c                            #   unsigned(300)
               6d 696e74656765724d656d626572      #   text(13) "integerMember"
               1a 00011170                        #   unsigned(70000)
               6a 6c6f6e674d656d626572            #   text(10) "longMember"
               1b 0000000218711a00                #   unsigned(9000000000)
               6b 666c6f61744d656d626572          #   text(11) "floatMember"
               fa 40500000                        #   float32(3.25)
               6c 646f75626c654d656d626572        #   text(12) "doubleMember"
               fa 40c40000                        #   float32(6.125)
               6c 737472696e674d656d626572        #   text(12) "stringMember"
               65 6e616d6564                      #   text(5) "named"
               6a 626c6f624d656d626572            #   text(10) "blobMember"
               43 626172                          #   bytes(3) h'626172'
               6f 74696d657374616d704d656d626572  #   text(15) "timestampMember"
               c1                                 #   epoch datetime, tag(1)
                  1a 5fef0d90                     #     unsigned(1609502096)
               6a 656e756d4d656d626572            #   text(10) "enumMember"
               63 426172                          #   text(3) "Bar"
               6d 696e74456e756d4d656d626572      #   text(13) "intEnumMember"
               02                                 #   unsigned(2)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            booleanMember: true
            byteMember: 7
            shortMember: 300
            integerMember: 70000
            longMember: 9000000000
            floatMember: 3.25
            doubleMember: 6.125
            stringMember: "named"
            blobMember: "bar"
            timestampMember: #timestamp "2021-01-01T11:54:56Z"
            enumMember: "Bar"
            intEnumMember: 2
        }
    }
])

apply NamedScalarMembers @httpResponseTests([
    {
        id: "RpcV2CborNamedScalarMembersDeserialize"
        documentation: """
            rpcv2Cbor ignores @jsonName and @xmlName, so every member
            deserializes from its own name even though both traits are present
            on all of them"""
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            ac                                    # map(12)
               6d 626f6f6c65616e4d656d626572      #   text(13) "booleanMember"
               f5                                 #   true
               6a 627974654d656d626572            #   text(10) "byteMember"
               07                                 #   unsigned(7)
               6b 73686f72744d656d626572          #   text(11) "shortMember"
               19 012c                            #   unsigned(300)
               6d 696e74656765724d656d626572      #   text(13) "integerMember"
               1a 00011170                        #   unsigned(70000)
               6a 6c6f6e674d656d626572            #   text(10) "longMember"
               1b 0000000218711a00                #   unsigned(9000000000)
               6b 666c6f61744d656d626572          #   text(11) "floatMember"
               fa 40500000                        #   float32(3.25)
               6c 646f75626c654d656d626572        #   text(12) "doubleMember"
               fa 40c40000                        #   float32(6.125)
               6c 737472696e674d656d626572        #   text(12) "stringMember"
               65 6e616d6564                      #   text(5) "named"
               6a 626c6f624d656d626572            #   text(10) "blobMember"
               43 626172                          #   bytes(3) h'626172'
               6f 74696d657374616d704d656d626572  #   text(15) "timestampMember"
               c1                                 #   epoch datetime, tag(1)
                  1a 5fef0d90                     #     unsigned(1609502096)
               6a 656e756d4d656d626572            #   text(10) "enumMember"
               63 426172                          #   text(3) "Bar"
               6d 696e74456e756d4d656d626572      #   text(13) "intEnumMember"
               02                                 #   unsigned(2)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            booleanMember: true
            byteMember: 7
            shortMember: 300
            integerMember: 70000
            longMember: 9000000000
            floatMember: 3.25
            doubleMember: 6.125
            stringMember: "named"
            blobMember: "bar"
            timestampMember: #timestamp "2021-01-01T11:54:56Z"
            enumMember: "Bar"
            intEnumMember: 2
        }
    }
])

apply NamedStructOfScalars @httpRequestTests([
    {
        id: "RpcV2CborNamedStructOfScalarsSerialize"
        documentation: "Serializes a nested structure whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedStructOfScalars"
        body: #hex """
            a1                                       # map(1)
               66 6e6573746564                       #   text(6) "nested"
               a4                                    #   map(4)
                  6c 737472696e674d656d626572        #     text(12) "stringMember"
                  6b 6e65737465644e616d6564          #     text(11) "nestedNamed"
                  6d 696e74656765724d656d626572      #     text(13) "integerMember"
                  18 5b                              #     unsigned(91)
                  6d 626f6f6c65616e4d656d626572      #     text(13) "booleanMember"
                  f5                                 #     true
                  6f 74696d657374616d704d656d626572  #     text(15) "timestampMember"
                  c1                                 #     epoch datetime, tag(1)
                     1a 5ff05f10                     #       unsigned(1609588496)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            nested: {
                stringMember: "nestedNamed"
                integerMember: 91
                booleanMember: true
                timestampMember: #timestamp "2021-01-02T11:54:56Z"
            }
        }
    }
])

apply NamedStructOfScalars @httpResponseTests([
    {
        id: "RpcV2CborNamedStructOfScalarsDeserialize"
        documentation: "Deserializes a nested structure whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                       # map(1)
               66 6e6573746564                       #   text(6) "nested"
               a4                                    #   map(4)
                  6c 737472696e674d656d626572        #     text(12) "stringMember"
                  6b 6e65737465644e616d6564          #     text(11) "nestedNamed"
                  6d 696e74656765724d656d626572      #     text(13) "integerMember"
                  18 5b                              #     unsigned(91)
                  6d 626f6f6c65616e4d656d626572      #     text(13) "booleanMember"
                  f5                                 #     true
                  6f 74696d657374616d704d656d626572  #     text(15) "timestampMember"
                  c1                                 #     epoch datetime, tag(1)
                     1a 5ff05f10                     #       unsigned(1609588496)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            nested: {
                stringMember: "nestedNamed"
                integerMember: 91
                booleanMember: true
                timestampMember: #timestamp "2021-01-02T11:54:56Z"
            }
        }
    }
])

apply NamedListOfScalars @httpRequestTests([
    {
        id: "RpcV2CborNamedListOfScalarsSerialize"
        documentation: "Serializes lists under their member names, ignoring @jsonName and @xmlName"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedListOfScalars"
        body: #hex """
            a3                          # map(3)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  65 616c706861         #     text(5) "alpha"
                  64 62657461           #     text(4) "beta"
               68 696e746567657273      #   text(8) "integers"
               82                       #   array(2)
                  0b                    #     unsigned(11)
                  16                    #     unsigned(22)
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fef0d90        #       unsigned(1609502096)
                  c1                    #     epoch datetime, tag(1)
                     1a 5ff05f10        #       unsigned(1609588496)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            strings: ["alpha", "beta"]
            integers: [11, 22]
            timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
        }
    }
])

apply NamedListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborNamedListOfScalarsDeserialize"
        documentation: "Deserializes lists under their member names, ignoring @jsonName and @xmlName"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a3                          # map(3)
               67 737472696e6773        #   text(7) "strings"
               82                       #   array(2)
                  65 616c706861         #     text(5) "alpha"
                  64 62657461           #     text(4) "beta"
               68 696e746567657273      #   text(8) "integers"
               82                       #   array(2)
                  0b                    #     unsigned(11)
                  16                    #     unsigned(22)
               6a 74696d657374616d7073  #   text(10) "timestamps"
               82                       #   array(2)
                  c1                    #     epoch datetime, tag(1)
                     1a 5fef0d90        #       unsigned(1609502096)
                  c1                    #     epoch datetime, tag(1)
                     1a 5ff05f10        #       unsigned(1609588496)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: ["alpha", "beta"]
            integers: [11, 22]
            timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
        }
    }
])

apply NamedMapOfScalars @httpRequestTests([
    {
        id: "RpcV2CborNamedMapOfScalarsSerialize"
        documentation: "Serializes maps under their member names, ignoring @jsonName and @xmlName"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedMapOfScalars"
        body: #hex """
            a3                                       # map(3)
               67 737472696e6773                     #   text(7) "strings"
               a2                                    #   map(2)
                  6c 737472696e674b65794f6e65        #     text(12) "stringKeyOne"
                  65 67616d6d61                      #     text(5) "gamma"
                  6c 737472696e674b657954776f        #     text(12) "stringKeyTwo"
                  65 64656c7461                      #     text(5) "delta"
               68 696e746567657273                   #   text(8) "integers"
               a2                                    #   map(2)
                  6d 696e74656765724b65794f6e65      #     text(13) "integerKeyOne"
                  18 21                              #     unsigned(33)
                  6d 696e74656765724b657954776f      #     text(13) "integerKeyTwo"
                  18 2c                              #     unsigned(44)
               6a 74696d657374616d7073               #   text(10) "timestamps"
               a2                                    #   map(2)
                  6f 74696d657374616d704b65794f6e65  #     text(15) "timestampKeyOne"
                  c1                                 #     epoch datetime, tag(1)
                     1a 5ff1b090                     #       unsigned(1609674896)
                  6f 74696d657374616d704b657954776f  #     text(15) "timestampKeyTwo"
                  c1                                 #     epoch datetime, tag(1)
                     1a 5ff30210                     #       unsigned(1609761296)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            strings: { stringKeyOne: "gamma", stringKeyTwo: "delta" }
            integers: { integerKeyOne: 33, integerKeyTwo: 44 }
            timestamps: { timestampKeyOne: #timestamp "2021-01-03T11:54:56Z", timestampKeyTwo: #timestamp "2021-01-04T11:54:56Z" }
        }
    }
])

apply NamedMapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborNamedMapOfScalarsDeserialize"
        documentation: "Deserializes maps under their member names, ignoring @jsonName and @xmlName"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a3                                       # map(3)
               67 737472696e6773                     #   text(7) "strings"
               a2                                    #   map(2)
                  6c 737472696e674b65794f6e65        #     text(12) "stringKeyOne"
                  65 67616d6d61                      #     text(5) "gamma"
                  6c 737472696e674b657954776f        #     text(12) "stringKeyTwo"
                  65 64656c7461                      #     text(5) "delta"
               68 696e746567657273                   #   text(8) "integers"
               a2                                    #   map(2)
                  6d 696e74656765724b65794f6e65      #     text(13) "integerKeyOne"
                  18 21                              #     unsigned(33)
                  6d 696e74656765724b657954776f      #     text(13) "integerKeyTwo"
                  18 2c                              #     unsigned(44)
               6a 74696d657374616d7073               #   text(10) "timestamps"
               a2                                    #   map(2)
                  6f 74696d657374616d704b65794f6e65  #     text(15) "timestampKeyOne"
                  c1                                 #     epoch datetime, tag(1)
                     1a 5ff1b090                     #       unsigned(1609674896)
                  6f 74696d657374616d704b657954776f  #     text(15) "timestampKeyTwo"
                  c1                                 #     epoch datetime, tag(1)
                     1a 5ff30210                     #       unsigned(1609761296)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: { stringKeyOne: "gamma", stringKeyTwo: "delta" }
            integers: { integerKeyOne: 33, integerKeyTwo: 44 }
            timestamps: { timestampKeyOne: #timestamp "2021-01-03T11:54:56Z", timestampKeyTwo: #timestamp "2021-01-04T11:54:56Z" }
        }
    }
])

apply NamedUnionMembers @httpRequestTests([
    {
        id: "RpcV2CborNamedUnionStringSerialize"
        documentation: "Serializes the string variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedUnionMembers"
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 737472696e674d656d626572  #     text(12) "stringMember"
                  6b 756e696f6e537472696e67    #     text(11) "unionString"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { stringMember: "unionString" }
        }
    }
    {
        id: "RpcV2CborNamedUnionIntegerSerialize"
        documentation: "Serializes the integer variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedUnionMembers"
        body: #hex """
            a1                                   # map(1)
               65 76616c7565                     #   text(5) "value"
               a1                                #   map(1)
                  6d 696e74656765724d656d626572  #     text(13) "integerMember"
                  18 37                          #     unsigned(55)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { integerMember: 55 }
        }
    }
    {
        id: "RpcV2CborNamedUnionBooleanSerialize"
        documentation: "Serializes the boolean variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedUnionMembers"
        body: #hex """
            a1                                   # map(1)
               65 76616c7565                     #   text(5) "value"
               a1                                #   map(1)
                  6d 626f6f6c65616e4d656d626572  #     text(13) "booleanMember"
                  f5                             #     true
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: { booleanMember: true }
        }
    }
    {
        id: "RpcV2CborNamedUnionListSerialize"
        documentation: "Serializes the list variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedUnionMembers"
        body: #hex """
            a1                             # map(1)
               65 76616c7565               #   text(5) "value"
               a1                          #   map(1)
                  6a 6c6973744d656d626572  #     text(10) "listMember"
                  82                       #     array(2)
                     67 657073696c6f6e     #       text(7) "epsilon"
                     64 7a657461           #       text(4) "zeta"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                listMember: ["epsilon", "zeta"]
            }
        }
    }
    {
        id: "RpcV2CborNamedUnionMapSerialize"
        documentation: "Serializes the map variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedUnionMembers"
        body: #hex """
            a1                              # map(1)
               65 76616c7565                #   text(5) "value"
               a1                           #   map(1)
                  69 6d61704d656d626572     #     text(9) "mapMember"
                  a2                        #     map(2)
                     69 6d61704b65794f6e65  #       text(9) "mapKeyOne"
                     63 657461              #       text(3) "eta"
                     69 6d61704b657954776f  #       text(9) "mapKeyTwo"
                     65 7468657461          #       text(5) "theta"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                mapMember: { mapKeyOne: "eta", mapKeyTwo: "theta" }
            }
        }
    }
    {
        id: "RpcV2CborNamedUnionStructSerialize"
        documentation: "Serializes the structure variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NamedUnionMembers"
        body: #hex """
            a1                                          # map(1)
               65 76616c7565                            #   text(5) "value"
               a1                                       #   map(1)
                  6c 7374727563744d656d626572           #     text(12) "structMember"
                  a4                                    #     map(4)
                     6c 737472696e674d656d626572        #       text(12) "stringMember"
                     6b 756e696f6e4e6573746564          #       text(11) "unionNested"
                     6d 696e74656765724d656d626572      #       text(13) "integerMember"
                     18 3f                              #       unsigned(63)
                     6d 626f6f6c65616e4d656d626572      #       text(13) "booleanMember"
                     f5                                 #       true
                     6f 74696d657374616d704d656d626572  #       text(15) "timestampMember"
                     c1                                 #       epoch datetime, tag(1)
                        1a 5ff1b090                     #         unsigned(1609674896)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                structMember: {
                    stringMember: "unionNested"
                    integerMember: 63
                    booleanMember: true
                    timestampMember: #timestamp "2021-01-03T11:54:56Z"
                }
            }
        }
    }
])

apply NamedUnionMembers @httpResponseTests([
    {
        id: "RpcV2CborNamedUnionStringDeserialize"
        documentation: "Deserializes the string variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                 # map(1)
               65 76616c7565                   #   text(5) "value"
               a1                              #   map(1)
                  6c 737472696e674d656d626572  #     text(12) "stringMember"
                  6b 756e696f6e537472696e67    #     text(11) "unionString"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { stringMember: "unionString" }
        }
    }
    {
        id: "RpcV2CborNamedUnionIntegerDeserialize"
        documentation: "Deserializes the integer variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                   # map(1)
               65 76616c7565                     #   text(5) "value"
               a1                                #   map(1)
                  6d 696e74656765724d656d626572  #     text(13) "integerMember"
                  18 37                          #     unsigned(55)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { integerMember: 55 }
        }
    }
    {
        id: "RpcV2CborNamedUnionBooleanDeserialize"
        documentation: "Deserializes the boolean variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                   # map(1)
               65 76616c7565                     #   text(5) "value"
               a1                                #   map(1)
                  6d 626f6f6c65616e4d656d626572  #     text(13) "booleanMember"
                  f5                             #     true
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: { booleanMember: true }
        }
    }
    {
        id: "RpcV2CborNamedUnionListDeserialize"
        documentation: "Deserializes the list variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                             # map(1)
               65 76616c7565               #   text(5) "value"
               a1                          #   map(1)
                  6a 6c6973744d656d626572  #     text(10) "listMember"
                  82                       #     array(2)
                     67 657073696c6f6e     #       text(7) "epsilon"
                     64 7a657461           #       text(4) "zeta"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                listMember: ["epsilon", "zeta"]
            }
        }
    }
    {
        id: "RpcV2CborNamedUnionMapDeserialize"
        documentation: "Deserializes the map variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                              # map(1)
               65 76616c7565                #   text(5) "value"
               a1                           #   map(1)
                  69 6d61704d656d626572     #     text(9) "mapMember"
                  a2                        #     map(2)
                     69 6d61704b65794f6e65  #       text(9) "mapKeyOne"
                     63 657461              #       text(3) "eta"
                     69 6d61704b657954776f  #       text(9) "mapKeyTwo"
                     65 7468657461          #       text(5) "theta"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                mapMember: { mapKeyOne: "eta", mapKeyTwo: "theta" }
            }
        }
    }
    {
        id: "RpcV2CborNamedUnionStructDeserialize"
        documentation: "Deserializes the structure variant of a union whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                          # map(1)
               65 76616c7565                            #   text(5) "value"
               a1                                       #   map(1)
                  6c 7374727563744d656d626572           #     text(12) "structMember"
                  a4                                    #     map(4)
                     6c 737472696e674d656d626572        #       text(12) "stringMember"
                     6b 756e696f6e4e6573746564          #       text(11) "unionNested"
                     6d 696e74656765724d656d626572      #       text(13) "integerMember"
                     18 3f                              #       unsigned(63)
                     6d 626f6f6c65616e4d656d626572      #       text(13) "booleanMember"
                     f5                                 #       true
                     6f 74696d657374616d704d656d626572  #       text(15) "timestampMember"
                     c1                                 #       epoch datetime, tag(1)
                        1a 5ff1b090                     #         unsigned(1609674896)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                structMember: {
                    stringMember: "unionNested"
                    integerMember: 63
                    booleanMember: true
                    timestampMember: #timestamp "2021-01-03T11:54:56Z"
                }
            }
        }
    }
])
