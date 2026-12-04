// This file defines test cases that serialize lists in JSON documents.
$version: "2"

namespace smithy.protocoltests.rpcv2Cbor

use smithy.framework#ValidationException
use smithy.protocols#rpcv2Cbor
use smithy.protocoltests.shared#BlobList
use smithy.protocoltests.shared#BooleanList
use smithy.protocoltests.shared#FooEnumList
use smithy.protocoltests.shared#IntegerEnumList
use smithy.protocoltests.shared#IntegerList
use smithy.protocoltests.shared#NestedStringList
use smithy.protocoltests.shared#SparseStringList
use smithy.protocoltests.shared#SparseStringMap
use smithy.protocoltests.shared#StringList
use smithy.protocoltests.shared#StringSet
use smithy.protocoltests.shared#TimestampList
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

/// This test case serializes JSON lists for the following cases for both
/// input and output:
///
/// 1. Normal lists.
/// 2. Normal sets.
/// 3. Lists of lists.
/// 4. Lists of structures.
@idempotent
operation RpcV2CborLists {
    input: RpcV2CborListInputOutput
    output: RpcV2CborListInputOutput
    errors: [
        ValidationException
    ]
}

apply RpcV2CborLists @httpRequestTests([
    {
        id: "RpcV2CborLists"
        documentation: "Serializes RpcV2 Cbor lists"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborLists"
        body: #hex """
            bf                                      # map(*)
               6a 737472696e674c697374              #   text(10) "stringList"
               82                                   #   array(2)
                  63 666f6f                         #     text(3) "foo"
                  63 626172                         #     text(3) "bar"
               69 737472696e67536574                #   text(9) "stringSet"
               82                                   #   array(2)
                  63 666f6f                         #     text(3) "foo"
                  63 626172                         #     text(3) "bar"
               6b 696e74656765724c697374            #   text(11) "integerList"
               82                                   #   array(2)
                  01                                #     unsigned(1)
                  02                                #     unsigned(2)
               6b 626f6f6c65616e4c697374            #   text(11) "booleanList"
               82                                   #   array(2)
                  f5                                #     true
                  f4                                #     false
               6d 74696d657374616d704c697374        #   text(13) "timestampList"
               82                                   #   array(2)
                  c1                                #     epoch datetime, tag(1)
                     fb 41d4d7fbf3800000            #       float64(1398796238.0)
                  c1                                #     epoch datetime, tag(1)
                     fb 41d4d7fbf3800000            #       float64(1398796238.0)
               68 656e756d4c697374                  #   text(8) "enumList"
               82                                   #   array(2)
                  63 466f6f                         #     text(3) "Foo"
                  61 30                             #     text(1) "0"
               6b 696e74456e756d4c697374            #   text(11) "intEnumList"
               82                                   #   array(2)
                  01                                #     unsigned(1)
                  02                                #     unsigned(2)
               70 6e6573746564537472696e674c697374  #   text(16) "nestedStringList"
               82                                   #   array(2)
                  82                                #     array(2)
                     63 666f6f                      #       text(3) "foo"
                     63 626172                      #       text(3) "bar"
                  82                                #     array(2)
                     63 62617a                      #       text(3) "baz"
                     63 717578                      #       text(3) "qux"
               6d 7374727563747572654c697374        #   text(13) "structureList"
               82                                   #   array(2)
                  a2                                #     map(2)
                     61 61                          #       text(1) "a"
                     61 31                          #       text(1) "1"
                     61 62                          #       text(1) "b"
                     61 32                          #       text(1) "2"
                  a2                                #     map(2)
                     61 61                          #       text(1) "a"
                     61 33                          #       text(1) "3"
                     61 62                          #       text(1) "b"
                     61 34                          #       text(1) "4"
               68 626c6f624c697374                  #   text(8) "blobList"
               82                                   #   array(2)
                  43 666f6f                         #     bytes(3) "foo"
                  43 626172                         #     bytes(3) "bar"
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            stringList: ["foo", "bar"]
            stringSet: ["foo", "bar"]
            integerList: [1, 2]
            booleanList: [true, false]
            timestampList: [#timestamp "2014-04-29T18:30:38Z", #timestamp "2014-04-29T18:30:38Z"]
            enumList: ["Foo", "0"]
            intEnumList: [1, 2]
            nestedStringList: [
                ["foo", "bar"]
                ["baz", "qux"]
            ]
            structureList: [
                {
                    a: "1"
                    b: "2"
                }
                {
                    a: "3"
                    b: "4"
                }
            ]
            blobList: ["foo", "bar"]
        }
    }
    {
        id: "RpcV2CborListsEmpty"
        documentation: "Serializes empty JSON lists"
        tags: ["client-indefinite"]
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborLists"
        body: #hex """
            bf                          # map(*)
               6a 737472696e674c697374  #   text(10) "stringList"
               9f                       #   array(*)
               ff                       #   break
            ff                          # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            stringList: []
        }
    }
    {
        id: "RpcV2CborListsEmptyUsingDefiniteLength"
        documentation: "Serializes empty JSON definite length lists"
        tags: ["client-definite"]
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborLists"
        body: #hex """
            a1                          # map(1)
               6a 737472696e674c697374  #   text(10) "stringList"
               80                       #   array(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            stringList: []
        }
    }
    {
        id: "RpcV2CborIndefiniteStringInsideIndefiniteList"
        documentation: "Can deserialize indefinite length text strings inside an indefinite length list"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborLists"
        body: #hex """
            bf                                                     # map(*)
               6a 737472696e674c697374                             #   text(10) "stringList"
               9f                                                  #   array(*)
                  7f                                               #     text(*)
                     78 1d                                         #       text(29) "An example indefinite string,"
                        416e206578616d706c6520696e646566696e69746520737472696e672c
                     77                                            #       text(23) " which will be chunked,"
                        2077686963682077696c6c206265206368756e6b65642c
                     6e 206f6e206561636820636f6d6d61               #       text(14) " on each comma"
                  ff                                               #     break
                  7f                                               #     text(*)
                     78 35                                         #       text(53) "Another example indefinite string with only one chunk"
                        416e6f74686572206578616d706c6520696e646566696e69746520737472696e
                        672077697468206f6e6c79206f6e65206368756e6b
                  ff                                               #     break
                  76 54686973206973206120706c61696e20737472696e67  #     text(22) "This is a plain string"
               ff                                                  #   break
            ff                                                     # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            stringList: [
                "An example indefinite string, which will be chunked, on each comma"
                "Another example indefinite string with only one chunk"
                "This is a plain string"
            ]
        }
        appliesTo: "server"
    }
    {
        id: "RpcV2CborIndefiniteStringInsideDefiniteList"
        documentation: "Can deserialize indefinite length text strings inside a definite length list"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/RpcV2CborLists"
        body: #hex """
            a1                                                     # map(1)
               6a 737472696e674c697374                             #   text(10) "stringList"
               83                                                  #   array(3)
                  7f                                               #     text(*)
                     78 1d                                         #       text(29) "An example indefinite string,"
                        416e206578616d706c6520696e646566696e69746520737472696e672c
                     77                                            #       text(23) " which will be chunked,"
                        2077686963682077696c6c206265206368756e6b65642c
                     6e 206f6e206561636820636f6d6d61               #       text(14) " on each comma"
                  ff                                               #     break
                  7f                                               #     text(*)
                     78 35                                         #       text(53) "Another example indefinite string with only one chunk"
                        416e6f74686572206578616d706c6520696e646566696e69746520737472696e
                        672077697468206f6e6c79206f6e65206368756e6b
                  ff                                               #     break
                  76 54686973206973206120706c61696e20737472696e67  #     text(22) "This is a plain string"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        params: {
            stringList: [
                "An example indefinite string, which will be chunked, on each comma"
                "Another example indefinite string with only one chunk"
                "This is a plain string"
            ]
        }
        appliesTo: "server"
    }
])

apply RpcV2CborLists @httpResponseTests([
    {
        id: "RpcV2CborLists"
        documentation: "Serializes RpcV2 Cbor lists"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                      # map(*)
               6a 737472696e674c697374              #   text(10) "stringList"
               9f                                   #   array(*)
                  63 666f6f                         #     text(3) "foo"
                  63 626172                         #     text(3) "bar"
               ff                                   #   break
               69 737472696e67536574                #   text(9) "stringSet"
               9f                                   #   array(*)
                  63 666f6f                         #     text(3) "foo"
                  63 626172                         #     text(3) "bar"
               ff                                   #   break
               6b 696e74656765724c697374            #   text(11) "integerList"
               9f                                   #   array(*)
                  01                                #     unsigned(1)
                  02                                #     unsigned(2)
               ff                                   #   break
               6b 626f6f6c65616e4c697374            #   text(11) "booleanList"
               9f                                   #   array(*)
                  f5                                #     true
                  f4                                #     false
               ff                                   #   break
               6d 74696d657374616d704c697374        #   text(13) "timestampList"
               9f                                   #   array(*)
                  c1                                #     epoch datetime, tag(1)
                     fb 41d4d7fbf3800000            #       float64(1398796238.0)
                  c1                                #     epoch datetime, tag(1)
                     fb 41d4d7fbf3800000            #       float64(1398796238.0)
               ff                                   #   break
               68 656e756d4c697374                  #   text(8) "enumList"
               9f                                   #   array(*)
                  63 466f6f                         #     text(3) "Foo"
                  61 30                             #     text(1) "0"
               ff                                   #   break
               6b 696e74456e756d4c697374            #   text(11) "intEnumList"
               9f                                   #   array(*)
                  01                                #     unsigned(1)
                  02                                #     unsigned(2)
               ff                                   #   break
               70 6e6573746564537472696e674c697374  #   text(16) "nestedStringList"
               9f                                   #   array(*)
                  9f                                #     array(*)
                     63 666f6f                      #       text(3) "foo"
                     63 626172                      #       text(3) "bar"
                  ff                                #     break
                  9f                                #     array(*)
                     63 62617a                      #       text(3) "baz"
                     63 717578                      #       text(3) "qux"
                  ff                                #     break
               ff                                   #   break
               6d 7374727563747572654c697374        #   text(13) "structureList"
               9f                                   #   array(*)
                  bf                                #     map(*)
                     61 61                          #       text(1) "a"
                     61 31                          #       text(1) "1"
                     61 62                          #       text(1) "b"
                     61 32                          #       text(1) "2"
                  ff                                #     break
                  bf                                #     map(*)
                     61 61                          #       text(1) "a"
                     61 33                          #       text(1) "3"
                     61 62                          #       text(1) "b"
                     61 34                          #       text(1) "4"
                  ff                                #     break
               ff                                   #   break
               68 626c6f624c697374                  #   text(8) "blobList"
               9f                                   #   array(*)
                  43 666f6f                         #     bytes(3) "foo"
                  43 626172                         #     bytes(3) "bar"
               ff                                   #   break
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            stringList: ["foo", "bar"]
            stringSet: ["foo", "bar"]
            integerList: [1, 2]
            booleanList: [true, false]
            timestampList: [#timestamp "2014-04-29T18:30:38Z", #timestamp "2014-04-29T18:30:38Z"]
            enumList: ["Foo", "0"]
            intEnumList: [1, 2]
            nestedStringList: [
                ["foo", "bar"]
                ["baz", "qux"]
            ]
            structureList: [
                {
                    a: "1"
                    b: "2"
                }
                {
                    a: "3"
                    b: "4"
                }
            ]
            blobList: ["foo", "bar"]
        }
    }
    {
        id: "RpcV2CborListsEmpty"
        documentation: "Serializes empty RpcV2 Cbor lists"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                          # map(*)
               6a 737472696e674c697374  #   text(10) "stringList"
               9f                       #   array(*)
               ff                       #   break
            ff                          # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            stringList: []
        }
    }
    {
        id: "RpcV2CborIndefiniteStringInsideIndefiniteListCanDeserialize"
        documentation: "Can deserialize indefinite length text strings inside an indefinite length list"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                                     # map(*)
               6a 737472696e674c697374                             #   text(10) "stringList"
               9f                                                  #   array(*)
                  7f                                               #     text(*)
                     78 1d                                         #       text(29) "An example indefinite string,"
                        416e206578616d706c6520696e646566696e69746520737472696e672c
                     77                                            #       text(23) " which will be chunked,"
                        2077686963682077696c6c206265206368756e6b65642c
                     6e 206f6e206561636820636f6d6d61               #       text(14) " on each comma"
                  ff                                               #     break
                  7f                                               #     text(*)
                     78 35                                         #       text(53) "Another example indefinite string with only one chunk"
                        416e6f74686572206578616d706c6520696e646566696e69746520737472696e
                        672077697468206f6e6c79206f6e65206368756e6b
                  ff                                               #     break
                  76 54686973206973206120706c61696e20737472696e67  #     text(22) "This is a plain string"
               ff                                                  #   break
            ff                                                     # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            stringList: [
                "An example indefinite string, which will be chunked, on each comma"
                "Another example indefinite string with only one chunk"
                "This is a plain string"
            ]
        }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborIndefiniteStringInsideDefiniteListCanDeserialize"
        documentation: "Can deserialize indefinite length text strings inside a definite length list"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            a1                                                     # map(1)
               6a 737472696e674c697374                             #   text(10) "stringList"
               83                                                  #   array(3)
                  7f                                               #     text(*)
                     78 1d                                         #       text(29) "An example indefinite string,"
                        416e206578616d706c6520696e646566696e69746520737472696e672c
                     77                                            #       text(23) " which will be chunked,"
                        2077686963682077696c6c206265206368756e6b65642c
                     6e 206f6e206561636820636f6d6d61               #       text(14) " on each comma"
                  ff                                               #     break
                  7f                                               #     text(*)
                     78 35                                         #       text(53) "Another example indefinite string with only one chunk"
                        416e6f74686572206578616d706c6520696e646566696e69746520737472696e
                        672077697468206f6e6c79206f6e65206368756e6b
                  ff                                               #     break
                  76 54686973206973206120706c61696e20737472696e67  #     text(22) "This is a plain string"
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            stringList: [
                "An example indefinite string, which will be chunked, on each comma"
                "Another example indefinite string with only one chunk"
                "This is a plain string"
            ]
        }
        appliesTo: "client"
    }
])

structure RpcV2CborListInputOutput {
    stringList: StringList
    stringSet: StringSet
    integerList: IntegerList
    booleanList: BooleanList
    timestampList: TimestampList
    enumList: FooEnumList
    intEnumList: IntegerEnumList
    nestedStringList: NestedStringList
    structureList: StructureList
    blobList: BlobList
}

list StructureList {
    member: StructureListMember
}

structure StructureListMember {
    a: String
    b: String
}

@httpRequestTests([
    {
        id: "RpcV2CborSparseMapsSerializeNullValues"
        documentation: "Serializes null values in maps"
        protocol: rpcv2Cbor
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex """
            bf                                    # map(*)
               6f 737061727365537472696e674d6170  #   text(15) "sparseStringMap"
               bf                                 #   map(*)
                  63 666f6f                       #     text(3) "foo"
                  f6                              #     null
               ff                                 #   break
            ff                                    # break
            """
        params: {
            sparseStringMap: { foo: null }
        }
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/SparseNullsOperation"
    }
    {
        id: "RpcV2CborSparseListsSerializeNull"
        documentation: "Serializes null values in lists"
        protocol: rpcv2Cbor
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex """
            bf                                      # map(*)
               70 737061727365537472696e674c697374  #   text(16) "sparseStringList"
               9f                                   #   array(*)
                  f6                                #     null
               ff                                   #   break
            ff                                      # break
            """
        params: {
            sparseStringList: [null]
        }
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/SparseNullsOperation"
    }
])
@httpResponseTests([
    {
        id: "RpcV2CborSparseMapsDeserializeNullValues"
        documentation: "Deserializes null values in maps"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                    # map(*)
               6f 737061727365537472696e674d6170  #   text(15) "sparseStringMap"
               bf                                 #   map(*)
                  63 666f6f                       #     text(3) "foo"
                  f6                              #     null
               ff                                 #   break
            ff                                    # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseStringMap: { foo: null }
        }
    }
    {
        id: "RpcV2CborSparseListsDeserializeNull"
        documentation: "Deserializes null values in lists"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                                      # map(*)
               70 737061727365537472696e674c697374  #   text(16) "sparseStringList"
               9f                                   #   array(*)
                  f6                                #     null
               ff                                   #   break
            ff                                      # break
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            sparseStringList: [null]
        }
    }
])
operation SparseNullsOperation {
    input: SparseNullsOperationInputOutput
    output: SparseNullsOperationInputOutput
}

structure SparseNullsOperationInputOutput {
    sparseStringList: SparseStringList
    sparseStringMap: SparseStringMap
}
