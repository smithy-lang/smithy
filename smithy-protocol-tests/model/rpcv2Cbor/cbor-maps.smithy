$version: "2"

namespace smithy.protocoltests.rpcv2Cbor

use smithy.framework#ValidationException
use smithy.protocols#rpcv2Cbor
use smithy.protocoltests.shared#GreetingStruct
use smithy.protocoltests.shared#SparseStringMap
use smithy.protocoltests.shared#StringSet
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

/// The example tests basic map serialization.
operation RpcV2CborDenseMaps {
    input: RpcV2CborDenseMapsInputOutput
    output: RpcV2CborDenseMapsInputOutput
    errors: [
        ValidationException
    ]
}

apply RpcV2CborDenseMaps @httpRequestTests([
    {
        id: "RpcV2CborMaps"
        documentation: "Serializes maps"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborDenseMaps"
        body: #hex """
            a1                                  # map(1)
               6e 64656e73655374727563744d6170  #   text(14) "denseStructMap"
               a2                               #   map(2)
                  63 666f6f                     #     text(3) "foo"
                  a1                            #     map(1)
                     62 6869                    #       text(2) "hi"
                     65 7468657265              #       text(5) "there"
                  63 62617a                     #     text(3) "baz"
                  a1                            #     map(1)
                     62 6869                    #       text(2) "hi"
                     63 627965                  #       text(3) "bye"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            denseStructMap: {
                foo: { hi: "there" }
                baz: { hi: "bye" }
            }
        }
    }
    {
        id: "RpcV2CborSerializesZeroValuesInMaps"
        documentation: "Ensure that 0 and false are sent over the wire in all maps and lists"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborDenseMaps"
        body: #hex """
            a2                                    # map(2)
               6e 64656e73654e756d6265724d6170    #   text(14) "denseNumberMap"
               a1                                 #   map(1)
                  61 78                           #     text(1) "x"
                  00                              #     unsigned(0)
               6f 64656e7365426f6f6c65616e4d6170  #   text(15) "denseBooleanMap"
               a1                                 #   map(1)
                  61 78                           #     text(1) "x"
                  f4                              #     false
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            denseNumberMap: { x: 0 }
            denseBooleanMap: { x: false }
        }
    }
    {
        id: "RpcV2CborSerializesDenseSetMap"
        documentation: "A request that contains a dense map of sets."
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborDenseMaps"
        body: #hex """
            a1                            # map(1)
               6b 64656e73655365744d6170  #   text(11) "denseSetMap"
               a2                         #   map(2)
                  61 78                   #     text(1) "x"
                  80                      #     array(0)
                  61 79                   #     text(1) "y"
                  82                      #     array(2)
                     61 61                #       text(1) "a"
                     61 62                #       text(1) "b"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            denseSetMap: {
                x: []
                y: ["a", "b"]
            }
        }
    }
])

apply RpcV2CborDenseMaps @httpResponseTests([
    {
        id: "RpcV2CborMaps"
        documentation: "Deserializes maps"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                  # map(1)
               6e 64656e73655374727563744d6170  #   text(14) "denseStructMap"
               a2                               #   map(2)
                  63 666f6f                     #     text(3) "foo"
                  a1                            #     map(1)
                     62 6869                    #       text(2) "hi"
                     65 7468657265              #       text(5) "there"
                  63 62617a                     #     text(3) "baz"
                  a1                            #     map(1)
                     62 6869                    #       text(2) "hi"
                     63 627965                  #       text(3) "bye"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            denseStructMap: {
                foo: { hi: "there" }
                baz: { hi: "bye" }
            }
        }
    }
    {
        id: "RpcV2CborDeserializesZeroValuesInMaps"
        documentation: "Ensure that 0 and false are sent over the wire in all maps and lists"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a2                                    # map(2)
               6e 64656e73654e756d6265724d6170    #   text(14) "denseNumberMap"
               a1                                 #   map(1)
                  61 78                           #     text(1) "x"
                  00                              #     unsigned(0)
               6f 64656e7365426f6f6c65616e4d6170  #   text(15) "denseBooleanMap"
               a1                                 #   map(1)
                  61 78                           #     text(1) "x"
                  f4                              #     false
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            denseNumberMap: { x: 0 }
            denseBooleanMap: { x: false }
        }
    }
    {
        id: "RpcV2CborDeserializesDenseSetMap"
        documentation: "A response that contains a dense map of sets"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                            # map(1)
               6b 64656e73655365744d6170  #   text(11) "denseSetMap"
               a2                         #   map(2)
                  61 78                   #     text(1) "x"
                  80                      #     array(0)
                  61 79                   #     text(1) "y"
                  82                      #     array(2)
                     61 61                #       text(1) "a"
                     61 62                #       text(1) "b"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            denseSetMap: {
                x: []
                y: ["a", "b"]
            }
        }
    }
])

structure RpcV2CborDenseMapsInputOutput {
    denseStructMap: DenseStructMap
    denseNumberMap: DenseNumberMap
    denseBooleanMap: DenseBooleanMap
    denseStringMap: DenseStringMap
    denseSetMap: DenseSetMap
}

map DenseStructMap {
    key: String
    value: GreetingStruct
}

map DenseBooleanMap {
    key: String
    value: Boolean
}

map DenseNumberMap {
    key: String
    value: Integer
}

map DenseStringMap {
    key: String
    value: String
}

map DenseSetMap {
    key: String
    value: StringSet
}

apply RpcV2CborSparseMaps @httpRequestTests([
    {
        id: "RpcV2CborSparseMaps"
        documentation: "Serializes sparse maps"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborSparseMaps"
        body: #hex """
            bf                                    # map(*)
               6f 7370617273655374727563744d6170  #   text(15) "sparseStructMap"
               bf                                 #   map(*)
                  63 666f6f                       #     text(3) "foo"
                  bf                              #     map(*)
                     62 6869                      #       text(2) "hi"
                     65 7468657265                #       text(5) "there"
                  ff                              #     break
                  63 62617a                       #     text(3) "baz"
                  bf                              #     map(*)
                     62 6869                      #       text(2) "hi"
                     63 627965                    #       text(3) "bye"
                  ff                              #     break
               ff                                 #   break
            ff                                    # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            sparseStructMap: {
                foo: { hi: "there" }
                baz: { hi: "bye" }
            }
        }
    }
    {
        id: "RpcV2CborSerializesNullMapValues"
        documentation: "Serializes null map values in sparse maps"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborSparseMaps"
        body: #hex """
            bf                                      # map(*)
               70 737061727365426f6f6c65616e4d6170  #   text(16) "sparseBooleanMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
               6f 7370617273654e756d6265724d6170    #   text(15) "sparseNumberMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
               6f 737061727365537472696e674d6170    #   text(15) "sparseStringMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
               6f 7370617273655374727563744d6170    #   text(15) "sparseStructMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            sparseBooleanMap: { x: null }
            sparseNumberMap: { x: null }
            sparseStringMap: { x: null }
            sparseStructMap: { x: null }
        }
    }
    {
        id: "RpcV2CborSerializesSparseSetMap"
        documentation: "A request that contains a sparse map of sets"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborSparseMaps"
        body: #hex """
            bf                              # map(*)
               6c 7370617273655365744d6170  #   text(12) "sparseSetMap"
               bf                           #   map(*)
                  61 78                     #     text(1) "x"
                  9f                        #     array(*)
                  ff                        #     break
                  61 79                     #     text(1) "y"
                  9f                        #     array(*)
                     61 61                  #       text(1) "a"
                     61 62                  #       text(1) "b"
                  ff                        #     break
               ff                           #   break
            ff                              # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            sparseSetMap: {
                x: []
                y: ["a", "b"]
            }
        }
    }
    {
        id: "RpcV2CborSerializesSparseSetMapAndRetainsNull"
        documentation: "A request that contains a sparse map of sets."
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborSparseMaps"
        body: #hex """
            bf                              # map(*)
               6c 7370617273655365744d6170  #   text(12) "sparseSetMap"
               bf                           #   map(*)
                  61 78                     #     text(1) "x"
                  9f                        #     array(*)
                  ff                        #     break
                  61 79                     #     text(1) "y"
                  9f                        #     array(*)
                     61 61                  #       text(1) "a"
                     61 62                  #       text(1) "b"
                  ff                        #     break
                  61 7a                     #     text(1) "z"
                  f6                        #     null
               ff                           #   break
            ff                              # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            sparseSetMap: {
                x: []
                y: ["a", "b"]
                z: null
            }
        }
    }
    {
        id: "RpcV2CborSerializesZeroValuesInSparseMaps"
        documentation: "Ensure that 0 and false are sent over the wire in all maps and lists"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborSparseMaps"
        body: #hex """
            bf                                      # map(*)
               6f 7370617273654e756d6265724d6170    #   text(15) "sparseNumberMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  00                                #     unsigned(0)
               ff                                   #   break
               70 737061727365426f6f6c65616e4d6170  #   text(16) "sparseBooleanMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f4                                #     false
               ff                                   #   break
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            sparseNumberMap: { x: 0 }
            sparseBooleanMap: { x: false }
        }
    }
])

apply RpcV2CborSparseMaps @httpResponseTests([
    {
        id: "RpcV2CborSparseJsonMaps"
        documentation: "Deserializes sparse maps"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                    # map(*)
               6f 7370617273655374727563744d6170  #   text(15) "sparseStructMap"
               bf                                 #   map(*)
                  63 666f6f                       #     text(3) "foo"
                  bf                              #     map(*)
                     62 6869                      #       text(2) "hi"
                     65 7468657265                #       text(5) "there"
                  ff                              #     break
                  63 62617a                       #     text(3) "baz"
                  bf                              #     map(*)
                     62 6869                      #       text(2) "hi"
                     63 627965                    #       text(3) "bye"
                  ff                              #     break
               ff                                 #   break
            ff                                    # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseStructMap: {
                foo: { hi: "there" }
                baz: { hi: "bye" }
            }
        }
    }
    {
        id: "RpcV2CborDeserializesNullMapValues"
        documentation: "Deserializes null map values"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                      # map(*)
               70 737061727365426f6f6c65616e4d6170  #   text(16) "sparseBooleanMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
               6f 7370617273654e756d6265724d6170    #   text(15) "sparseNumberMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
               6f 737061727365537472696e674d6170    #   text(15) "sparseStringMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
               6f 7370617273655374727563744d6170    #   text(15) "sparseStructMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f6                                #     null
               ff                                   #   break
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseBooleanMap: { x: null }
            sparseNumberMap: { x: null }
            sparseStringMap: { x: null }
            sparseStructMap: { x: null }
        }
    }
    {
        id: "RpcV2CborDeserializesSparseSetMap"
        documentation: "A response that contains a sparse map of sets"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                              # map(*)
               6c 7370617273655365744d6170  #   text(12) "sparseSetMap"
               bf                           #   map(*)
                  61 79                     #     text(1) "y"
                  9f                        #     array(*)
                     61 61                  #       text(1) "a"
                     61 62                  #       text(1) "b"
                  ff                        #     break
                  61 78                     #     text(1) "x"
                  9f                        #     array(*)
                  ff                        #     break
               ff                           #   break
            ff                              # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseSetMap: {
                x: []
                y: ["a", "b"]
            }
        }
    }
    {
        id: "RpcV2CborDeserializesSparseSetMapAndRetainsNull"
        documentation: "A response that contains a sparse map of sets with a null"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                              # map(*)
               6c 7370617273655365744d6170  #   text(12) "sparseSetMap"
               bf                           #   map(*)
                  61 78                     #     text(1) "x"
                  9f                        #     array(*)
                  ff                        #     break
                  61 79                     #     text(1) "y"
                  9f                        #     array(*)
                     61 61                  #       text(1) "a"
                     61 62                  #       text(1) "b"
                  ff                        #     break
                  61 7a                     #     text(1) "z"
                  f6                        #     null
               ff                           #   break
            ff                              # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseSetMap: {
                x: []
                y: ["a", "b"]
                z: null
            }
        }
    }
    {
        id: "RpcV2CborDeserializesZeroValuesInSparseMaps"
        documentation: "Ensure that 0 and false are sent over the wire in all maps and lists"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                      # map(*)
               6f 7370617273654e756d6265724d6170    #   text(15) "sparseNumberMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  00                                #     unsigned(0)
               ff                                   #   break
               70 737061727365426f6f6c65616e4d6170  #   text(16) "sparseBooleanMap"
               bf                                   #   map(*)
                  61 78                             #     text(1) "x"
                  f4                                #     false
               ff                                   #   break
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseNumberMap: { x: 0 }
            sparseBooleanMap: { x: false }
        }
    }
])

operation RpcV2CborSparseMaps {
    input: RpcV2CborSparseMapsInputOutput
    output: RpcV2CborSparseMapsInputOutput
    errors: [
        ValidationException
    ]
}

structure RpcV2CborSparseMapsInputOutput {
    sparseStructMap: SparseStructMap
    sparseNumberMap: SparseNumberMap
    sparseBooleanMap: SparseBooleanMap
    sparseStringMap: SparseStringMap
    sparseSetMap: SparseSetMap
}

@sparse
map SparseStructMap {
    key: String
    value: GreetingStruct
}

@sparse
map SparseBooleanMap {
    key: String
    value: Boolean
}

@sparse
map SparseNumberMap {
    key: String
    value: Integer
}

@sparse
map SparseSetMap {
    key: String
    value: StringSet
}
