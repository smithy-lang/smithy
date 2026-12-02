$version: "2.0"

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
        body: "rG1ib29sZWFuTWVtYmVy9WpieXRlTWVtYmVyB2tzaG9ydE1lbWJlchkBLG1pbnRlZ2VyTWVtYmVyGgABEXBqbG9uZ01lbWJlchsAAAACGHEaAGtmbG9hdE1lbWJlcvpAUAAAbGRvdWJsZU1lbWJlcvpAxAAAbHN0cmluZ01lbWJlcmVuYW1lZGpibG9iTWVtYmVyQ2Jhcm90aW1lc3RhbXBNZW1iZXLBGl/vDZBqZW51bU1lbWJlcmNCYXJtaW50RW51bU1lbWJlcgI="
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
            timestampMember: 1609502096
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
        body: "rG1ib29sZWFuTWVtYmVy9WpieXRlTWVtYmVyB2tzaG9ydE1lbWJlchkBLG1pbnRlZ2VyTWVtYmVyGgABEXBqbG9uZ01lbWJlchsAAAACGHEaAGtmbG9hdE1lbWJlcvpAUAAAbGRvdWJsZU1lbWJlcvpAxAAAbHN0cmluZ01lbWJlcmVuYW1lZGpibG9iTWVtYmVyQ2Jhcm90aW1lc3RhbXBNZW1iZXLBGl/vDZBqZW51bU1lbWJlcmNCYXJtaW50RW51bU1lbWJlcgI="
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
            timestampMember: 1609502096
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
        body: "oWZuZXN0ZWSkbHN0cmluZ01lbWJlcmtuZXN0ZWROYW1lZG1pbnRlZ2VyTWVtYmVyGFttYm9vbGVhbk1lbWJlcvVvdGltZXN0YW1wTWVtYmVywRpf8F8Q"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            nested: { stringMember: "nestedNamed", integerMember: 91, booleanMember: true, timestampMember: 1609588496 }
        }
    }
])

apply NamedStructOfScalars @httpResponseTests([
    {
        id: "RpcV2CborNamedStructOfScalarsDeserialize"
        documentation: "Deserializes a nested structure whose members carry naming traits, which rpcv2Cbor ignores"
        protocol: rpcv2Cbor
        code: 200
        body: "oWZuZXN0ZWSkbHN0cmluZ01lbWJlcmtuZXN0ZWROYW1lZG1pbnRlZ2VyTWVtYmVyGFttYm9vbGVhbk1lbWJlcvVvdGltZXN0YW1wTWVtYmVywRpf8F8Q"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            nested: { stringMember: "nestedNamed", integerMember: 91, booleanMember: true, timestampMember: 1609588496 }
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
        body: "o2dzdHJpbmdzgmVhbHBoYWRiZXRhaGludGVnZXJzggsWanRpbWVzdGFtcHOCwRpf7w2QwRpf8F8Q"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            strings: ["alpha", "beta"]
            integers: [11, 22]
            timestamps: [1609502096, 1609588496]
        }
    }
])

apply NamedListOfScalars @httpResponseTests([
    {
        id: "RpcV2CborNamedListOfScalarsDeserialize"
        documentation: "Deserializes lists under their member names, ignoring @jsonName and @xmlName"
        protocol: rpcv2Cbor
        code: 200
        body: "o2dzdHJpbmdzgmVhbHBoYWRiZXRhaGludGVnZXJzggsWanRpbWVzdGFtcHOCwRpf7w2QwRpf8F8Q"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: ["alpha", "beta"]
            integers: [11, 22]
            timestamps: [1609502096, 1609588496]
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
        body: "o2dzdHJpbmdzomxzdHJpbmdLZXlPbmVlZ2FtbWFsc3RyaW5nS2V5VHdvZWRlbHRhaGludGVnZXJzom1pbnRlZ2VyS2V5T25lGCFtaW50ZWdlcktleVR3bxgsanRpbWVzdGFtcHOib3RpbWVzdGFtcEtleU9uZcEaX/GwkG90aW1lc3RhbXBLZXlUd2/BGl/zAhA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            strings: { stringKeyOne: "gamma", stringKeyTwo: "delta" }
            integers: { integerKeyOne: 33, integerKeyTwo: 44 }
            timestamps: { timestampKeyOne: 1609674896, timestampKeyTwo: 1609761296 }
        }
    }
])

apply NamedMapOfScalars @httpResponseTests([
    {
        id: "RpcV2CborNamedMapOfScalarsDeserialize"
        documentation: "Deserializes maps under their member names, ignoring @jsonName and @xmlName"
        protocol: rpcv2Cbor
        code: 200
        body: "o2dzdHJpbmdzomxzdHJpbmdLZXlPbmVlZ2FtbWFsc3RyaW5nS2V5VHdvZWRlbHRhaGludGVnZXJzom1pbnRlZ2VyS2V5T25lGCFtaW50ZWdlcktleVR3bxgsanRpbWVzdGFtcHOib3RpbWVzdGFtcEtleU9uZcEaX/GwkG90aW1lc3RhbXBLZXlUd2/BGl/zAhA="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            strings: { stringKeyOne: "gamma", stringKeyTwo: "delta" }
            integers: { integerKeyOne: 33, integerKeyTwo: 44 }
            timestamps: { timestampKeyOne: 1609674896, timestampKeyTwo: 1609761296 }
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
        body: "oWV2YWx1ZaFsc3RyaW5nTWVtYmVya3VuaW9uU3RyaW5n"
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
        body: "oWV2YWx1ZaFtaW50ZWdlck1lbWJlchg3"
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
        body: "oWV2YWx1ZaFtYm9vbGVhbk1lbWJlcvU="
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
        body: "oWV2YWx1ZaFqbGlzdE1lbWJlcoJnZXBzaWxvbmR6ZXRh"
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
        body: "oWV2YWx1ZaFpbWFwTWVtYmVyomltYXBLZXlPbmVjZXRhaW1hcEtleVR3b2V0aGV0YQ=="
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
        body: "oWV2YWx1ZaFsc3RydWN0TWVtYmVypGxzdHJpbmdNZW1iZXJrdW5pb25OZXN0ZWRtaW50ZWdlck1lbWJlchg/bWJvb2xlYW5NZW1iZXL1b3RpbWVzdGFtcE1lbWJlcsEaX/GwkA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {
            value: {
                structMember: { stringMember: "unionNested", integerMember: 63, booleanMember: true, timestampMember: 1609674896 }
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
        body: "oWV2YWx1ZaFsc3RyaW5nTWVtYmVya3VuaW9uU3RyaW5n"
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
        body: "oWV2YWx1ZaFtaW50ZWdlck1lbWJlchg3"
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
        body: "oWV2YWx1ZaFtYm9vbGVhbk1lbWJlcvU="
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
        body: "oWV2YWx1ZaFqbGlzdE1lbWJlcoJnZXBzaWxvbmR6ZXRh"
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
        body: "oWV2YWx1ZaFpbWFwTWVtYmVyomltYXBLZXlPbmVjZXRhaW1hcEtleVR3b2V0aGV0YQ=="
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
        body: "oWV2YWx1ZaFsc3RydWN0TWVtYmVypGxzdHJpbmdNZW1iZXJrdW5pb25OZXN0ZWRtaW50ZWdlck1lbWJlchg/bWJvb2xlYW5NZW1iZXL1b3RpbWVzdGFtcE1lbWJlcsEaX/GwkA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: {
            value: {
                structMember: { stringMember: "unionNested", integerMember: 63, booleanMember: true, timestampMember: 1609674896 }
            }
        }
    }
])
