$version: "2"

namespace smithy.protocoltests.rpcv2Cbor

use smithy.framework#ValidationException
use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply OperationWithDefaults @httpRequestTests([
    {
        id: "RpcV2CborClientPopulatesDefaultValuesInInput"
        documentation: "Client populates default values in input."
        protocol: rpcv2Cbor
        appliesTo: "client"
        tags: ["defaults"]
        method: "POST"
        uri: "/service/RpcV2Protocol/operation/OperationWithDefaults"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        bodyMediaType: "application/cbor"
        body: #hex """
            bf                                         # map(*)
               68 64656661756c7473                     #   text(8) "defaults"
               bf                                      #   map(*)
                  6d 64656661756c74537472696e67        #     text(13) "defaultString"
                  62 6869                              #     text(2) "hi"
                  6e 64656661756c74426f6f6c65616e      #     text(14) "defaultBoolean"
                  f5                                   #     true
                  6b 64656661756c744c697374            #     text(11) "defaultList"
                  9f                                   #     array(*)
                  ff                                   #     break
                  70 64656661756c7454696d657374616d70  #     text(16) "defaultTimestamp"
                  c1                                   #     epoch datetime, tag(1)
                     00                                #       unsigned(0)
                  6b 64656661756c74426c6f62            #     text(11) "defaultBlob"
                  43 616263                            #     bytes(3) "abc"
                  6b 64656661756c7442797465            #     text(11) "defaultByte"
                  01                                   #     unsigned(1)
                  6c 64656661756c7453686f7274          #     text(12) "defaultShort"
                  01                                   #     unsigned(1)
                  6e 64656661756c74496e7465676572      #     text(14) "defaultInteger"
                  0a                                   #     unsigned(10)
                  6b 64656661756c744c6f6e67            #     text(11) "defaultLong"
                  18 64                                #     unsigned(100)
                  6c 64656661756c74466c6f6174          #     text(12) "defaultFloat"
                  fa 3f800000                          #     float32(1.0)
                  6d 64656661756c74446f75626c65        #     text(13) "defaultDouble"
                  fa 3f800000                          #     float32(1.0)
                  6a 64656661756c744d6170              #     text(10) "defaultMap"
                  bf                                   #     map(*)
                  ff                                   #     break
                  6b 64656661756c74456e756d            #     text(11) "defaultEnum"
                  63 464f4f                            #     text(3) "FOO"
                  6e 64656661756c74496e74456e756d      #     text(14) "defaultIntEnum"
                  01                                   #     unsigned(1)
                  6b 656d707479537472696e67            #     text(11) "emptyString"
                  60                                   #     text(0) ""
                  6c 66616c7365426f6f6c65616e          #     text(12) "falseBoolean"
                  f4                                   #     false
                  69 656d707479426c6f62                #     text(9) "emptyBlob"
                  40                                   #     bytes(0) ""
                  68 7a65726f42797465                  #     text(8) "zeroByte"
                  00                                   #     unsigned(0)
                  69 7a65726f53686f7274                #     text(9) "zeroShort"
                  00                                   #     unsigned(0)
                  6b 7a65726f496e7465676572            #     text(11) "zeroInteger"
                  00                                   #     unsigned(0)
                  68 7a65726f4c6f6e67                  #     text(8) "zeroLong"
                  00                                   #     unsigned(0)
                  69 7a65726f466c6f6174                #     text(9) "zeroFloat"
                  fa 00000000                          #     float32(0.0)
                  6a 7a65726f446f75626c65              #     text(10) "zeroDouble"
                  fa 00000000                          #     float32(0.0)
               ff                                      #   break
            ff                                         # break
            """
        params: {
            defaults: {}
        }
    }
    {
        id: "RpcV2CborClientSkipsTopLevelDefaultValuesInInput"
        documentation: "Client skips top level default values in input."
        appliesTo: "client"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/OperationWithDefaults"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex "bf ff"
        params: {}
    }
    {
        id: "RpcV2CborClientUsesExplicitlyProvidedMemberValuesOverDefaults"
        documentation: "Client uses explicitly provided member values over defaults"
        appliesTo: "client"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/OperationWithDefaults"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex """
            bf                                         # map(*)
               68 64656661756c7473                     #   text(8) "defaults"
               b7                                      #   map(23)
                  6d 64656661756c74537472696e67        #     text(13) "defaultString"
                  63 627965                            #     text(3) "bye"
                  6e 64656661756c74426f6f6c65616e      #     text(14) "defaultBoolean"
                  f5                                   #     true
                  6b 64656661756c744c697374            #     text(11) "defaultList"
                  81                                   #     array(1)
                     61 61                             #       text(1) "a"
                  70 64656661756c7454696d657374616d70  #     text(16) "defaultTimestamp"
                  c1                                   #     epoch datetime, tag(1)
                     fb 3ff0000000000000               #       float64(1.0)
                  6b 64656661756c74426c6f62            #     text(11) "defaultBlob"
                  42 6869                              #     bytes(2) "hi"
                  6b 64656661756c7442797465            #     text(11) "defaultByte"
                  02                                   #     unsigned(2)
                  6c 64656661756c7453686f7274          #     text(12) "defaultShort"
                  02                                   #     unsigned(2)
                  6e 64656661756c74496e7465676572      #     text(14) "defaultInteger"
                  14                                   #     unsigned(20)
                  6b 64656661756c744c6f6e67            #     text(11) "defaultLong"
                  18 c8                                #     unsigned(200)
                  6c 64656661756c74466c6f6174          #     text(12) "defaultFloat"
                  fa 40000000                          #     float32(2.0)
                  6d 64656661756c74446f75626c65        #     text(13) "defaultDouble"
                  fb 4000000000000000                  #     float64(2.0)
                  6a 64656661756c744d6170              #     text(10) "defaultMap"
                  a1                                   #     map(1)
                     64 6e616d65                       #       text(4) "name"
                     64 4a61636b                       #       text(4) "Jack"
                  6b 64656661756c74456e756d            #     text(11) "defaultEnum"
                  63 424152                            #     text(3) "BAR"
                  6e 64656661756c74496e74456e756d      #     text(14) "defaultIntEnum"
                  02                                   #     unsigned(2)
                  6b 656d707479537472696e67            #     text(11) "emptyString"
                  63 666f6f                            #     text(3) "foo"
                  6c 66616c7365426f6f6c65616e          #     text(12) "falseBoolean"
                  f5                                   #     true
                  69 656d707479426c6f62                #     text(9) "emptyBlob"
                  42 6869                              #     bytes(2) "hi"
                  68 7a65726f42797465                  #     text(8) "zeroByte"
                  01                                   #     unsigned(1)
                  69 7a65726f53686f7274                #     text(9) "zeroShort"
                  01                                   #     unsigned(1)
                  6b 7a65726f496e7465676572            #     text(11) "zeroInteger"
                  01                                   #     unsigned(1)
                  68 7a65726f4c6f6e67                  #     text(8) "zeroLong"
                  01                                   #     unsigned(1)
                  69 7a65726f466c6f6174                #     text(9) "zeroFloat"
                  fa 3f800000                          #     float32(1.0)
                  6a 7a65726f446f75626c65              #     text(10) "zeroDouble"
                  fb 3ff0000000000000                  #     float64(1.0)
            ff                                         # break
            """
        params: {
            defaults: {
                defaultString: "bye"
                defaultBoolean: true
                defaultList: ["a"]
                defaultTimestamp: 1
                defaultBlob: "hi"
                defaultByte: 2
                defaultShort: 2
                defaultInteger: 20
                defaultLong: 200
                defaultFloat: 2.0
                defaultDouble: 2.0
                defaultMap: { name: "Jack" }
                defaultEnum: "BAR"
                defaultIntEnum: 2
                emptyString: "foo"
                falseBoolean: true
                emptyBlob: "hi"
                zeroByte: 1
                zeroShort: 1
                zeroInteger: 1
                zeroLong: 1
                zeroFloat: 1.0
                zeroDouble: 1.0
            }
        }
    }
    {
        id: "RpcV2CborServerPopulatesDefaultsWhenMissingInRequestBody"
        documentation: "Server populates default values when missing in request body."
        appliesTo: "server"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/OperationWithDefaults"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex """
            bf                      # map(*)
               68 64656661756c7473  #   text(8) "defaults"
               a0                   #   map(0)
            ff                      # break
            """
        params: {
            defaults: {
                defaultString: "hi"
                defaultBoolean: true
                defaultList: []
                defaultTimestamp: 0
                defaultBlob: "abc"
                defaultByte: 1
                defaultShort: 1
                defaultInteger: 10
                defaultLong: 100
                defaultFloat: 1.0
                defaultDouble: 1.0
                defaultMap: {}
                defaultEnum: "FOO"
                defaultIntEnum: 1
                emptyString: ""
                falseBoolean: false
                emptyBlob: ""
                zeroByte: 0
                zeroShort: 0
                zeroInteger: 0
                zeroLong: 0
                zeroFloat: 0.0
                zeroDouble: 0.0
            }
            topLevelDefault: "hi"
            otherTopLevelDefault: 0
        }
    }
    {
        id: "RpcV2CborClientUsesExplicitlyProvidedValuesInTopLevel"
        documentation: "Any time a value is provided for a member in the top level of input, it is used, regardless of if its the default."
        appliesTo: "client"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/OperationWithDefaults"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex """
            bf                                              # map(*)
               6f 746f704c6576656c44656661756c74            #   text(15) "topLevelDefault"
               62 6869                                      #   text(2) "hi"
               74 6f74686572546f704c6576656c44656661756c74  #   text(20) "otherTopLevelDefault"
               00                                           #   unsigned(0)
            ff                                              # break
            """
        params: { topLevelDefault: "hi", otherTopLevelDefault: 0 }
    }
    {
        id: "RpcV2CborClientIgnoresNonTopLevelDefaultsOnMembersWithClientOptional"
        documentation: "Typically, non top-level members would have defaults filled in, but if they have the clientOptional trait, the defaults should be ignored."
        appliesTo: "client"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        method: "POST"
        bodyMediaType: "application/cbor"
        uri: "/service/RpcV2Protocol/operation/OperationWithDefaults"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        body: #hex """
            bf                                                  # map(*)
               76 636c69656e744f7074696f6e616c44656661756c7473  #   text(22) "clientOptionalDefaults"
               a0                                               #   map(0)
            ff                                                  # break
            """
        params: {
            clientOptionalDefaults: {}
        }
    }
])

apply OperationWithDefaults @httpResponseTests([
    {
        id: "RpcV2CborClientPopulatesDefaultsValuesWhenMissingInResponse"
        documentation: "Client populates default values when missing in response."
        appliesTo: "client"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        code: 200
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex "bf ff"
        params: {
            defaultString: "hi"
            defaultBoolean: true
            defaultList: []
            defaultTimestamp: 0
            defaultBlob: "abc"
            defaultByte: 1
            defaultShort: 1
            defaultInteger: 10
            defaultLong: 100
            defaultFloat: 1.0
            defaultDouble: 1.0
            defaultMap: {}
            defaultEnum: "FOO"
            defaultIntEnum: 1
            emptyString: ""
            falseBoolean: false
            emptyBlob: ""
            zeroByte: 0
            zeroShort: 0
            zeroInteger: 0
            zeroLong: 0
            zeroFloat: 0.0
            zeroDouble: 0.0
        }
    }
    {
        id: "RpcV2CborClientIgnoresDefaultValuesIfMemberValuesArePresentInResponse"
        documentation: "Client ignores default values if member values are present in the response."
        appliesTo: "client"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        code: 200
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex """
            bf                                      # map(*)
               6d 64656661756c74537472696e67        #   text(13) "defaultString"
               63 627965                            #   text(3) "bye"
               6e 64656661756c74426f6f6c65616e      #   text(14) "defaultBoolean"
               f4                                   #   false
               6b 64656661756c744c697374            #   text(11) "defaultList"
               81                                   #   array(1)
                  61 61                             #     text(1) "a"
               70 64656661756c7454696d657374616d70  #   text(16) "defaultTimestamp"
               c1                                   #   epoch datetime, tag(1)
                  fb 4000000000000000               #     float64(2.0)
               6b 64656661756c74426c6f62            #   text(11) "defaultBlob"
               42 6869                              #   bytes(2) "hi"
               6b 64656661756c7442797465            #   text(11) "defaultByte"
               02                                   #   unsigned(2)
               6c 64656661756c7453686f7274          #   text(12) "defaultShort"
               02                                   #   unsigned(2)
               6e 64656661756c74496e7465676572      #   text(14) "defaultInteger"
               14                                   #   unsigned(20)
               6b 64656661756c744c6f6e67            #   text(11) "defaultLong"
               18 c8                                #   unsigned(200)
               6c 64656661756c74466c6f6174          #   text(12) "defaultFloat"
               fa 40000000                          #   float32(2.0)
               6d 64656661756c74446f75626c65        #   text(13) "defaultDouble"
               fb 4000000000000000                  #   float64(2.0)
               6a 64656661756c744d6170              #   text(10) "defaultMap"
               a1                                   #   map(1)
                  64 6e616d65                       #     text(4) "name"
                  64 4a61636b                       #     text(4) "Jack"
               6b 64656661756c74456e756d            #   text(11) "defaultEnum"
               63 424152                            #   text(3) "BAR"
               6e 64656661756c74496e74456e756d      #   text(14) "defaultIntEnum"
               02                                   #   unsigned(2)
               6b 656d707479537472696e67            #   text(11) "emptyString"
               63 666f6f                            #   text(3) "foo"
               6c 66616c7365426f6f6c65616e          #   text(12) "falseBoolean"
               f5                                   #   true
               69 656d707479426c6f62                #   text(9) "emptyBlob"
               42 6869                              #   bytes(2) "hi"
               68 7a65726f42797465                  #   text(8) "zeroByte"
               01                                   #   unsigned(1)
               69 7a65726f53686f7274                #   text(9) "zeroShort"
               01                                   #   unsigned(1)
               6b 7a65726f496e7465676572            #   text(11) "zeroInteger"
               01                                   #   unsigned(1)
               68 7a65726f4c6f6e67                  #   text(8) "zeroLong"
               01                                   #   unsigned(1)
               69 7a65726f466c6f6174                #   text(9) "zeroFloat"
               fa 3f800000                          #   float32(1.0)
               6a 7a65726f446f75626c65              #   text(10) "zeroDouble"
               fb 3ff0000000000000                  #   float64(1.0)
            ff                                      # break
            """
        params: {
            defaultString: "bye"
            defaultBoolean: false
            defaultList: ["a"]
            defaultTimestamp: 2
            defaultBlob: "hi"
            defaultByte: 2
            defaultShort: 2
            defaultInteger: 20
            defaultLong: 200
            defaultFloat: 2.0
            defaultDouble: 2.0
            defaultMap: { name: "Jack" }
            defaultEnum: "BAR"
            defaultIntEnum: 2
            emptyString: "foo"
            falseBoolean: true
            emptyBlob: "hi"
            zeroByte: 1
            zeroShort: 1
            zeroInteger: 1
            zeroLong: 1
            zeroFloat: 1.0
            zeroDouble: 1.0
        }
    }
    {
        id: "RpcV2CborServerPopulatesDefaultsInResponseWhenMissingInParams"
        documentation: "Server populates default values in response when missing in params."
        appliesTo: "server"
        tags: ["defaults"]
        protocol: rpcv2Cbor
        code: 200
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex """
            bf                                      # map(*)
               6d 64656661756c74537472696e67        #   text(13) "defaultString"
               62 6869                              #   text(2) "hi"
               6e 64656661756c74426f6f6c65616e      #   text(14) "defaultBoolean"
               f5                                   #   true
               6b 64656661756c744c697374            #   text(11) "defaultList"
               80                                   #   array(0)
               70 64656661756c7454696d657374616d70  #   text(16) "defaultTimestamp"
               c1                                   #   epoch datetime, tag(1)
                  fb 0000000000000000               #     float64(0.0)
               6b 64656661756c74426c6f62            #   text(11) "defaultBlob"
               43 616263                            #   bytes(3) "abc"
               6b 64656661756c7442797465            #   text(11) "defaultByte"
               01                                   #   unsigned(1)
               6c 64656661756c7453686f7274          #   text(12) "defaultShort"
               01                                   #   unsigned(1)
               6e 64656661756c74496e7465676572      #   text(14) "defaultInteger"
               0a                                   #   unsigned(10)
               6b 64656661756c744c6f6e67            #   text(11) "defaultLong"
               18 64                                #   unsigned(100)
               6c 64656661756c74466c6f6174          #   text(12) "defaultFloat"
               fa 3f800000                          #   float32(1.0)
               6d 64656661756c74446f75626c65        #   text(13) "defaultDouble"
               fb 3ff0000000000000                  #   float64(1.0)
               6a 64656661756c744d6170              #   text(10) "defaultMap"
               a0                                   #   map(0)
               6b 64656661756c74456e756d            #   text(11) "defaultEnum"
               63 464f4f                            #   text(3) "FOO"
               6e 64656661756c74496e74456e756d      #   text(14) "defaultIntEnum"
               01                                   #   unsigned(1)
               6b 656d707479537472696e67            #   text(11) "emptyString"
               60                                   #   text(0) ""
               6c 66616c7365426f6f6c65616e          #   text(12) "falseBoolean"
               f4                                   #   false
               69 656d707479426c6f62                #   text(9) "emptyBlob"
               40                                   #   bytes(0) ""
               68 7a65726f42797465                  #   text(8) "zeroByte"
               00                                   #   unsigned(0)
               69 7a65726f53686f7274                #   text(9) "zeroShort"
               00                                   #   unsigned(0)
               6b 7a65726f496e7465676572            #   text(11) "zeroInteger"
               00                                   #   unsigned(0)
               68 7a65726f4c6f6e67                  #   text(8) "zeroLong"
               00                                   #   unsigned(0)
               69 7a65726f466c6f6174                #   text(9) "zeroFloat"
               fa 00000000                          #   float32(0.0)
               6a 7a65726f446f75626c65              #   text(10) "zeroDouble"
               fb 0000000000000000                  #   float64(0.0)
            ff                                      # break
            """
        params: {}
    }
])

operation OperationWithDefaults {
    input := {
        defaults: Defaults
        clientOptionalDefaults: ClientOptionalDefaults
        topLevelDefault: String = "hi" // Client should ignore default values in input shape
        otherTopLevelDefault: Integer = 0
    }
    output := with [DefaultsMixin] {}
    errors: [
        ValidationException
    ]
}

structure Defaults with [DefaultsMixin] {}

structure ClientOptionalDefaults {
    @clientOptional
    member: Integer = 0
}

@mixin
structure DefaultsMixin {
    defaultString: String = "hi"
    defaultBoolean: Boolean = true
    defaultList: TestStringList = []
    defaultTimestamp: Timestamp = 0
    defaultBlob: Blob = #b "abc"
    defaultByte: Byte = 1
    defaultShort: Short = 1
    defaultInteger: Integer = 10
    defaultLong: Long = 100
    defaultFloat: Float = 1.0
    defaultDouble: Double = 1.0
    defaultMap: TestStringMap = {}
    defaultEnum: TestEnum = "FOO"
    defaultIntEnum: TestIntEnum = 1
    emptyString: String = ""
    falseBoolean: Boolean = false
    emptyBlob: Blob = #b ""
    zeroByte: Byte = 0
    zeroShort: Short = 0
    zeroInteger: Integer = 0
    zeroLong: Long = 0
    zeroFloat: Float = 0.0
    zeroDouble: Double = 0.0
}

list TestStringList {
    member: String
}

map TestStringMap {
    key: String
    value: String
}

enum TestEnum {
    FOO
    BAR
    BAZ
}

intEnum TestIntEnum {
    ONE = 1
    TWO = 2
}
