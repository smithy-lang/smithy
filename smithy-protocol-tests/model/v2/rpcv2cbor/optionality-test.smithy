$version: "2"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply DefaultScalars @httpRequestTests([
    {
        id: "RpcV2CborDefaultScalarsOmitsDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize top-level input defaults. The members are
            absent from params, so nothing is serialized: an explicitly provided
            value is always sent, even when it equals the default, so this case
            asserts the client does not fill them in on the caller's behalf."""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultScalars"
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "client"
        params: {}
    }
    {
        id: "RpcV2CborDefaultScalarsSerializeNonDefaults"
        tags: ["explicit-over-default"]
        documentation: "Serializes members when explicitly set to non-default values"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultScalars"
        body: #hex """
            b4                                  # map(20)
               6e 64656661756c74426f6f6c65616e  #   text(14) "defaultBoolean"
               f4                               #   false
               6b 64656661756c7442797465        #   text(11) "defaultByte"
               05                               #   unsigned(5)
               6c 64656661756c7453686f7274      #   text(12) "defaultShort"
               0a                               #   unsigned(10)
               6e 64656661756c74496e7465676572  #   text(14) "defaultInteger"
               18 2a                            #   unsigned(42)
               6b 64656661756c744c6f6e67        #   text(11) "defaultLong"
               18 64                            #   unsigned(100)
               6c 64656661756c74466c6f6174      #   text(12) "defaultFloat"
               fa 3fc00000                      #   float32(1.5)
               6d 64656661756c74446f75626c65    #   text(13) "defaultDouble"
               fa 40200000                      #   float32(2.5)
               6d 64656661756c74537472696e67    #   text(13) "defaultString"
               66 637573746f6d                  #   text(6) "custom"
               6b 64656661756c74426c6f62        #   text(11) "defaultBlob"
               45 68656c6c6f                    #   bytes(5) h'68656c6c6f'
               6b 64656661756c74456e756d        #   text(11) "defaultEnum"
               63 426172                        #   text(3) "Bar"
               6e 64656661756c74496e74456e756d  #   text(14) "defaultIntEnum"
               02                               #   unsigned(2)
               6b 7a65726f426f6f6c65616e        #   text(11) "zeroBoolean"
               f5                               #   true
               68 7a65726f42797465              #   text(8) "zeroByte"
               01                               #   unsigned(1)
               69 7a65726f53686f7274            #   text(9) "zeroShort"
               01                               #   unsigned(1)
               6b 7a65726f496e7465676572        #   text(11) "zeroInteger"
               01                               #   unsigned(1)
               68 7a65726f4c6f6e67              #   text(8) "zeroLong"
               01                               #   unsigned(1)
               69 7a65726f466c6f6174            #   text(9) "zeroFloat"
               fa 40500000                      #   float32(3.25)
               6a 7a65726f446f75626c65          #   text(10) "zeroDouble"
               fa 40980000                      #   float32(4.75)
               6b 656d707479537472696e67        #   text(11) "emptyString"
               69 6e6f7420656d707479            #   text(9) "not empty"
               69 656d707479426c6f62            #   text(9) "emptyBlob"
               43 616263                        #   bytes(3) h'616263'
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            defaultBoolean: false
            defaultByte: 5
            defaultShort: 10
            defaultInteger: 42
            defaultLong: 100
            defaultFloat: 1.5
            defaultDouble: 2.5
            defaultString: "custom"
            defaultBlob: "hello"
            defaultEnum: "Bar"
            defaultIntEnum: 2
            zeroBoolean: true
            zeroByte: 1
            zeroShort: 1
            zeroInteger: 1
            zeroLong: 1
            zeroFloat: 3.25
            zeroDouble: 4.75
            emptyString: "not empty"
            emptyBlob: "abc"
        }
    }
    {
        id: "RpcV2CborDefaultScalarsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes members that are explicitly set to their default value.
            An explicitly provided value is always sent, even when it equals the
            default, including the zero values"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultScalars"
        body: #hex """
            b4                                  # map(20)
               6e 64656661756c74426f6f6c65616e  #   text(14) "defaultBoolean"
               f5                               #   true
               6b 64656661756c7442797465        #   text(11) "defaultByte"
               07                               #   unsigned(7)
               6c 64656661756c7453686f7274      #   text(12) "defaultShort"
               08                               #   unsigned(8)
               6e 64656661756c74496e7465676572  #   text(14) "defaultInteger"
               09                               #   unsigned(9)
               6b 64656661756c744c6f6e67        #   text(11) "defaultLong"
               0a                               #   unsigned(10)
               6c 64656661756c74466c6f6174      #   text(12) "defaultFloat"
               fa 3fa00000                      #   float32(1.25)
               6d 64656661756c74446f75626c65    #   text(13) "defaultDouble"
               fa 40100000                      #   float32(2.25)
               6d 64656661756c74537472696e67    #   text(13) "defaultString"
               67 64656661756c74                #   text(7) "default"
               6b 64656661756c74426c6f62        #   text(11) "defaultBlob"
               47 64656661756c74                #   bytes(7) h'64656661756c74'
               6b 64656661756c74456e756d        #   text(11) "defaultEnum"
               63 466f6f                        #   text(3) "Foo"
               6e 64656661756c74496e74456e756d  #   text(14) "defaultIntEnum"
               01                               #   unsigned(1)
               6b 7a65726f426f6f6c65616e        #   text(11) "zeroBoolean"
               f4                               #   false
               68 7a65726f42797465              #   text(8) "zeroByte"
               00                               #   unsigned(0)
               69 7a65726f53686f7274            #   text(9) "zeroShort"
               00                               #   unsigned(0)
               6b 7a65726f496e7465676572        #   text(11) "zeroInteger"
               00                               #   unsigned(0)
               68 7a65726f4c6f6e67              #   text(8) "zeroLong"
               00                               #   unsigned(0)
               69 7a65726f466c6f6174            #   text(9) "zeroFloat"
               fa 00000000                      #   float32(0.0)
               6a 7a65726f446f75626c65          #   text(10) "zeroDouble"
               fa 00000000                      #   float32(0.0)
               6b 656d707479537472696e67        #   text(11) "emptyString"
               60                               #   text(0) ""
               69 656d707479426c6f62            #   text(9) "emptyBlob"
               40                               #   bytes(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            defaultBoolean: true
            defaultByte: 7
            defaultShort: 8
            defaultInteger: 9
            defaultLong: 10
            defaultFloat: 1.25
            defaultDouble: 2.25
            defaultString: "default"
            defaultBlob: "default"
            defaultEnum: "Foo"
            defaultIntEnum: 1
            zeroBoolean: false
            zeroByte: 0
            zeroShort: 0
            zeroInteger: 0
            zeroLong: 0
            zeroFloat: 0
            zeroDouble: 0
            emptyString: ""
            emptyBlob: ""
        }
    }
])

apply DefaultScalars @httpResponseTests([
    {
        id: "RpcV2CborDefaultScalarsPopulatesDefaultsOnDeserialize"
        documentation: "Client fills default values when members are absent in response"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {
            defaultBoolean: true
            defaultByte: 7
            defaultShort: 8
            defaultInteger: 9
            defaultLong: 10
            defaultFloat: 1.25
            defaultDouble: 2.25
            defaultString: "default"
            defaultBlob: "default"
            defaultEnum: "Foo"
            defaultIntEnum: 1
            zeroBoolean: false
            zeroByte: 0
            zeroShort: 0
            zeroInteger: 0
            zeroLong: 0
            zeroFloat: 0
            zeroDouble: 0
            emptyString: ""
            emptyBlob: ""
        }
    }
])

apply DefaultCollections @httpRequestTests([
    {
        id: "RpcV2CborDefaultCollectionsOmitsEmptyDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize the top-level empty list/map defaults. The
            members are absent from params rather than explicitly set to [] and
            {}, which would have to be serialized."""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultCollections"
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "client"
        params: {}
    }
    {
        id: "RpcV2CborDefaultCollectionsSerializeNonEmpty"
        tags: ["explicit-over-default"]
        documentation: "Serializes non-empty list and map"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultCollections"
        body: #hex """
            a2                            # map(2)
               6b 64656661756c744c697374  #   text(11) "defaultList"
               82                         #   array(2)
                  61 61                   #     text(1) "a"
                  61 62                   #     text(1) "b"
               6a 64656661756c744d6170    #   text(10) "defaultMap"
               a2                         #   map(2)
                  64 6b657931             #     text(4) "key1"
                  66 76616c756531         #     text(6) "value1"
                  64 6b657932             #     text(4) "key2"
                  66 76616c756532         #     text(6) "value2"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            defaultList: ["a", "b"]
            defaultMap: { key1: "value1", key2: "value2" }
        }
    }
    {
        id: "RpcV2CborDefaultCollectionsSerializeExplicitEmpty"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes an explicitly provided empty list and map. An explicitly
            provided value is always sent, even when it equals the default"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultCollections"
        body: #hex """
            a2                            # map(2)
               6b 64656661756c744c697374  #   text(11) "defaultList"
               80                         #   array(0)
               6a 64656661756c744d6170    #   text(10) "defaultMap"
               a0                         #   map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
])

apply NestedDefaults @httpRequestTests([
    {
        id: "RpcV2CborNestedDefaultsSerialize"
        documentation: "Serializes nested structs with defaults populated"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NestedDefaults"
        body: #hex """
            a1                                  # map(1)
               68 746f704c6576656c              #   text(8) "topLevel"
               a3                               #   map(3)
                  66 6e6573746564               #     text(6) "nested"
                  a3                            #     map(3)
                     68 6772656574696e67        #       text(8) "greeting"
                     65 68656c6c6f              #       text(5) "hello"
                     65 636f756e74              #       text(5) "count"
                     00                         #       unsigned(0)
                     65 696e6e6572              #       text(5) "inner"
                     a1                         #       map(1)
                        68 6661726577656c6c     #         text(8) "farewell"
                        67 676f6f64627965       #         text(7) "goodbye"
                  6a 6e65737465644c697374       #     text(10) "nestedList"
                  82                            #     array(2)
                     a3                         #       map(3)
                        68 6772656574696e67     #         text(8) "greeting"
                        62 6869                 #         text(2) "hi"
                        65 636f756e74           #         text(5) "count"
                        05                      #         unsigned(5)
                        65 696e6e6572           #         text(5) "inner"
                        a1                      #         map(1)
                           68 6661726577656c6c  #           text(8) "farewell"
                           63 627965            #           text(3) "bye"
                     a3                         #       map(3)
                        68 6772656574696e67     #         text(8) "greeting"
                        62 796f                 #         text(2) "yo"
                        65 636f756e74           #         text(5) "count"
                        06                      #         unsigned(6)
                        65 696e6e6572           #         text(5) "inner"
                        a1                      #         map(1)
                           68 6661726577656c6c  #           text(8) "farewell"
                           65 6c61746572        #           text(5) "later"
                  69 6e65737465644d6170         #     text(9) "nestedMap"
                  a2                            #     map(2)
                     66 656e74727931            #       text(6) "entry1"
                     a3                         #       map(3)
                        68 6772656574696e67     #         text(8) "greeting"
                        63 686579               #         text(3) "hey"
                        65 636f756e74           #         text(5) "count"
                        0a                      #         unsigned(10)
                        65 696e6e6572           #         text(5) "inner"
                        a1                      #         map(1)
                           68 6661726577656c6c  #           text(8) "farewell"
                           64 6369616f          #           text(4) "ciao"
                     66 656e74727932            #       text(6) "entry2"
                     a3                         #       map(3)
                        68 6772656574696e67     #         text(8) "greeting"
                        63 737570               #         text(3) "sup"
                        65 636f756e74           #         text(5) "count"
                        0b                      #         unsigned(11)
                        65 696e6e6572           #         text(5) "inner"
                        a1                      #         map(1)
                           68 6661726577656c6c  #           text(8) "farewell"
                           65 6164696f73        #           text(5) "adios"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            topLevel: {
                nested: {
                    greeting: "hello"
                    count: 0
                    inner: { farewell: "goodbye" }
                }
                nestedList: [
                    {
                        greeting: "hi"
                        count: 5
                        inner: { farewell: "bye" }
                    }
                    {
                        greeting: "yo"
                        count: 6
                        inner: { farewell: "later" }
                    }
                ]
                nestedMap: {
                    entry1: {
                        greeting: "hey"
                        count: 10
                        inner: { farewell: "ciao" }
                    }
                    entry2: {
                        greeting: "sup"
                        count: 11
                        inner: { farewell: "adios" }
                    }
                }
            }
        }
    }
])

apply NestedDefaults @httpResponseTests([
    {
        id: "RpcV2CborNestedDefaultsDeserializePopulatesDefaults"
        documentation: "Client fills defaults for absent nested fields"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                             # map(1)
               68 746f704c6576656c         #   text(8) "topLevel"
               a3                          #   map(3)
                  66 6e6573746564          #     text(6) "nested"
                  a0                       #     map(0)
                  6a 6e65737465644c697374  #     text(10) "nestedList"
                  82                       #     array(2)
                     a0                    #       map(0)
                     a0                    #       map(0)
                  69 6e65737465644d6170    #     text(9) "nestedMap"
                  a2                       #     map(2)
                     66 656e74727931       #       text(6) "entry1"
                     a0                    #       map(0)
                     66 656e74727932       #       text(6) "entry2"
                     a0                    #       map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {
            topLevel: {
                nested: { greeting: "hello", count: 0 }
                nestedList: [
                    {
                        greeting: "hello"
                        count: 0
                    }
                    {
                        greeting: "hello"
                        count: 0
                    }
                ]
                nestedMap: {
                    entry1: { greeting: "hello", count: 0 }
                    entry2: { greeting: "hello", count: 0 }
                }
            }
        }
    }
])

apply RequiredMembers @httpRequestTests([
    {
        id: "RpcV2CborRequiredMembersSerialize"
        documentation: "Serializes explicitly provided values for all required members"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/RequiredMembers"
        body: #hex """
            aa                                                          # map(10)
               6e 7265717569726564537472696e67                          #   text(14) "requiredString"
               65 68656c6c6f                                            #   text(5) "hello"
               6f 7265717569726564496e7465676572                        #   text(15) "requiredInteger"
               18 2a                                                    #   unsigned(42)
               6f 7265717569726564426f6f6c65616e                        #   text(15) "requiredBoolean"
               f5                                                       #   true
               6c 72657175697265644c697374                              #   text(12) "requiredList"
               82                                                       #   array(2)
                  61 61                                                 #     text(1) "a"
                  61 62                                                 #     text(1) "b"
               6b 72657175697265644d6170                                #   text(11) "requiredMap"
               a2                                                       #   map(2)
                  64 6b657931                                           #     text(4) "key1"
                  66 76616c756531                                       #     text(6) "value1"
                  64 6b657932                                           #     text(4) "key2"
                  66 76616c756532                                       #     text(6) "value2"
               78 19                                                    #   text(25) "requiredStringWithDefault"
                  7265717569726564537472696e675769746844656661756c74
               66 637573746f6d                                          #   text(6) "custom"
               78 1a                                                    #   text(26) "requiredIntegerWithDefault"
                  7265717569726564496e74656765725769746844656661756c74
               05                                                       #   unsigned(5)
               78 1a                                                    #   text(26) "requiredBooleanWithDefault"
                  7265717569726564426f6f6c65616e5769746844656661756c74
               f5                                                       #   true
               77 72657175697265644c6973745769746844656661756c74        #   text(23) "requiredListWithDefault"
               82                                                       #   array(2)
                  61 63                                                 #     text(1) "c"
                  61 64                                                 #     text(1) "d"
               76 72657175697265644d61705769746844656661756c74          #   text(22) "requiredMapWithDefault"
               a2                                                       #   map(2)
                  62 6b31                                               #     text(2) "k1"
                  62 7631                                               #     text(2) "v1"
                  62 6b32                                               #     text(2) "k2"
                  62 7632                                               #     text(2) "v2"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            requiredString: "hello"
            requiredInteger: 42
            requiredBoolean: true
            requiredList: ["a", "b"]
            requiredMap: { key1: "value1", key2: "value2" }
            requiredStringWithDefault: "custom"
            requiredIntegerWithDefault: 5
            requiredBooleanWithDefault: true
            requiredListWithDefault: ["c", "d"]
            requiredMapWithDefault: { k1: "v1", k2: "v2" }
        }
    }
])

apply RequiredMembers @httpResponseTests([
    {
        id: "RpcV2CborRequiredMembersDeserializeZeroValues"
        tags: ["error-correction"]
        documentation: "Client fills zero-values for required fields without defaults when server omits them"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {
            requiredString: ""
            requiredInteger: 0
            requiredBoolean: false
            requiredList: []
            requiredMap: {}
            requiredStringWithDefault: "default"
            requiredIntegerWithDefault: 0
            requiredBooleanWithDefault: false
            requiredListWithDefault: []
            requiredMapWithDefault: {}
        }
    }
    {
        id: "RpcV2CborRequiredMembersDeserializeDefaults"
        tags: ["error-correction"]
        documentation: "Client fills defaults for required fields with @default when server omits them"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a5                                    # map(5)
               6e 7265717569726564537472696e67    #   text(14) "requiredString"
               68 70726f7669646564                #   text(8) "provided"
               6f 7265717569726564496e7465676572  #   text(15) "requiredInteger"
               01                                 #   unsigned(1)
               6f 7265717569726564426f6f6c65616e  #   text(15) "requiredBoolean"
               f5                                 #   true
               6c 72657175697265644c697374        #   text(12) "requiredList"
               82                                 #   array(2)
                  61 78                           #     text(1) "x"
                  61 79                           #     text(1) "y"
               6b 72657175697265644d6170          #   text(11) "requiredMap"
               a2                                 #   map(2)
                  61 61                           #     text(1) "a"
                  61 62                           #     text(1) "b"
                  61 63                           #     text(1) "c"
                  61 64                           #     text(1) "d"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {
            requiredString: "provided"
            requiredInteger: 1
            requiredBoolean: true
            requiredList: ["x", "y"]
            requiredMap: { a: "b", c: "d" }
            requiredStringWithDefault: "default"
            requiredIntegerWithDefault: 0
            requiredBooleanWithDefault: false
            requiredListWithDefault: []
            requiredMapWithDefault: {}
        }
    }
])

apply NullSparseMembers @httpRequestTests([
    {
        id: "RpcV2CborNullSparseMembersSerialize"
        documentation: "Null values in sparse collections are serialized as CBOR null"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/NullSparseMembers"
        body: #hex """
            a4                                      # map(4)
               70 737061727365537472696e674c697374  #   text(16) "sparseStringList"
               85                                   #   array(5)
                  f6                                #     null
                  65 68656c6c6f                     #     text(5) "hello"
                  f6                                #     null
                  65 776f726c64                     #     text(5) "world"
                  f6                                #     null
               6f 737061727365537472696e674d6170    #   text(15) "sparseStringMap"
               a3                                   #   map(3)
                  64 6b657931                       #     text(4) "key1"
                  f6                                #     null
                  64 6b657932                       #     text(4) "key2"
                  65 76616c7565                     #     text(5) "value"
                  64 6b657933                       #     text(4) "key3"
                  66 76616c756532                   #     text(6) "value2"
               70 7370617273655374727563744c697374  #   text(16) "sparseStructList"
               84                                   #   array(4)
                  f6                                #     null
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 61                          #       text(1) "a"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  f6                                #     null
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 62                          #       text(1) "b"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
               6f 7370617273655374727563744d6170    #   text(15) "sparseStructMap"
               a3                                   #   map(3)
                  64 6b657931                       #     text(4) "key1"
                  f6                                #     null
                  64 6b657932                       #     text(4) "key2"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 61                          #       text(1) "a"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  64 6b657933                       #     text(4) "key3"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 62                          #       text(1) "b"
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
            sparseStringList: [null, "hello", null, "world", null]
            sparseStringMap: { key1: null, key2: "value", key3: "value2" }
            sparseStructList: [
                null
                {
                    stringMember: "a"
                    integerMember: 1
                    booleanMember: true
                }
                null
                {
                    stringMember: "b"
                    integerMember: 2
                    booleanMember: false
                }
            ]
            sparseStructMap: {
                key1: null
                key2: { stringMember: "a", integerMember: 1, booleanMember: true }
                key3: { stringMember: "b", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply NullSparseMembers @httpResponseTests([
    {
        id: "RpcV2CborNullSparseMembersDeserialize"
        documentation: "Null values in sparse collections are preserved on deserialization"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a4                                      # map(4)
               70 737061727365537472696e674c697374  #   text(16) "sparseStringList"
               85                                   #   array(5)
                  f6                                #     null
                  65 68656c6c6f                     #     text(5) "hello"
                  f6                                #     null
                  65 776f726c64                     #     text(5) "world"
                  f6                                #     null
               6f 737061727365537472696e674d6170    #   text(15) "sparseStringMap"
               a3                                   #   map(3)
                  64 6b657931                       #     text(4) "key1"
                  f6                                #     null
                  64 6b657932                       #     text(4) "key2"
                  65 76616c7565                     #     text(5) "value"
                  64 6b657933                       #     text(4) "key3"
                  66 76616c756532                   #     text(6) "value2"
               70 7370617273655374727563744c697374  #   text(16) "sparseStructList"
               84                                   #   array(4)
                  f6                                #     null
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 61                          #       text(1) "a"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  f6                                #     null
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 62                          #       text(1) "b"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
               6f 7370617273655374727563744d6170    #   text(15) "sparseStructMap"
               a3                                   #   map(3)
                  64 6b657931                       #     text(4) "key1"
                  f6                                #     null
                  64 6b657932                       #     text(4) "key2"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 61                          #       text(1) "a"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     01                             #       unsigned(1)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f5                             #       true
                  64 6b657933                       #     text(4) "key3"
                  a3                                #     map(3)
                     6c 737472696e674d656d626572    #       text(12) "stringMember"
                     61 62                          #       text(1) "b"
                     6d 696e74656765724d656d626572  #       text(13) "integerMember"
                     02                             #       unsigned(2)
                     6d 626f6f6c65616e4d656d626572  #       text(13) "booleanMember"
                     f4                             #       false
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseStringList: [null, "hello", null, "world", null]
            sparseStringMap: { key1: null, key2: "value", key3: "value2" }
            sparseStructList: [
                null
                {
                    stringMember: "a"
                    integerMember: 1
                    booleanMember: true
                }
                null
                {
                    stringMember: "b"
                    integerMember: 2
                    booleanMember: false
                }
            ]
            sparseStructMap: {
                key1: null
                key2: { stringMember: "a", integerMember: 1, booleanMember: true }
                key3: { stringMember: "b", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply ClientOptionalDefaults @httpRequestTests([
    {
        id: "RpcV2CborClientOptionalDefaultsNotPopulated"
        tags: ["client-optional-default"]
        documentation: "Client does not populate defaults for @clientOptional members"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/ClientOptionalDefaults"
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "client"
        params: {}
    }
])

apply DefaultTimestamps @httpRequestTests([
    {
        id: "RpcV2CborDefaultTimestampsOmitsDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize top-level input defaults, so nothing is serialized"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultTimestamps"
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        appliesTo: "client"
        params: {}
    }
    {
        id: "RpcV2CborDefaultTimestampsSerializeNonDefaults"
        tags: ["explicit-over-default"]
        documentation: "Serializes timestamp members when explicitly set to non-default values"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultTimestamps"
        body: #hex """
            a2                                      # map(2)
               70 64656661756c7454696d657374616d70  #   text(16) "defaultTimestamp"
               c1                                   #   epoch datetime, tag(1)
                  1a 5fef16f0                       #     unsigned(1609504496)
               6d 7a65726f54696d657374616d70        #   text(13) "zeroTimestamp"
               c1                                   #   epoch datetime, tag(1)
                  1a 60406abf                       #     unsigned(1614834367)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { defaultTimestamp: #timestamp "2021-01-01T12:34:56Z", zeroTimestamp: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "RpcV2CborDefaultTimestampsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes timestamp members explicitly set to their default values, including the zero timestamp"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultTimestamps"
        body: #hex """
            a2                                      # map(2)
               70 64656661756c7454696d657374616d70  #   text(16) "defaultTimestamp"
               c1                                   #   epoch datetime, tag(1)
                  1a 5fef0d90                       #     unsigned(1609502096)
               6d 7a65726f54696d657374616d70        #   text(13) "zeroTimestamp"
               c1                                   #   epoch datetime, tag(1)
                  00                                #     unsigned(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { defaultTimestamp: #timestamp "2021-01-01T11:54:56Z", zeroTimestamp: 0 }
    }
])

apply DefaultTimestamps @httpResponseTests([
    {
        id: "RpcV2CborDefaultTimestampsPopulatesDefaultsOnDeserialize"
        documentation: """
            Client fills default timestamp values when members are absent in response"""
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: { defaultTimestamp: #timestamp "2021-01-01T11:54:56Z", zeroTimestamp: 0 }
    }
])

apply DefaultCollections @httpResponseTests([
    {
        id: "RpcV2CborDefaultCollectionsPopulatesEmptyDefaultsOnDeserialize"
        documentation: """
            Client fills the empty list and map defaults when the members are absent in response"""
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
    {
        id: "RpcV2CborDefaultCollectionsDeserializeNonEmpty"
        tags: ["explicit-over-default"]
        documentation: "Deserializes non-empty list and map"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a2                            # map(2)
               6b 64656661756c744c697374  #   text(11) "defaultList"
               82                         #   array(2)
                  61 61                   #     text(1) "a"
                  61 62                   #     text(1) "b"
               6a 64656661756c744d6170    #   text(10) "defaultMap"
               a2                         #   map(2)
                  64 6b657931             #     text(4) "key1"
                  66 76616c756531         #     text(6) "value1"
                  64 6b657932             #     text(4) "key2"
                  66 76616c756532         #     text(6) "value2"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            defaultList: ["a", "b"]
            defaultMap: { key1: "value1", key2: "value2" }
        }
    }
    {
        id: "RpcV2CborDefaultCollectionsDeserializeExplicitEmpty"
        tags: ["explicit-over-default"]
        documentation: """
            Deserializes an explicitly empty list and map present in the response, which is not the same as the members being absent"""
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a2                            # map(2)
               6b 64656661756c744c697374  #   text(11) "defaultList"
               80                         #   array(0)
               6a 64656661756c744d6170    #   text(10) "defaultMap"
               a0                         #   map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
])

apply ClientOptionalDefaults @httpResponseTests([
    {
        id: "RpcV2CborClientOptionalDefaultsNotPopulatedOnDeserialize"
        tags: ["client-optional-default"]
        documentation: """
            Client does not populate defaults for @clientOptional members that are absent in response"""
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {}
    }
])
