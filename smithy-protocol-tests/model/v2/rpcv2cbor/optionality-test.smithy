$version: "2.0"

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
        body: "oA=="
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
        body: "tG5kZWZhdWx0Qm9vbGVhbvRrZGVmYXVsdEJ5dGUFbGRlZmF1bHRTaG9ydApuZGVmYXVsdEludGVnZXIYKmtkZWZhdWx0TG9uZxhkbGRlZmF1bHRGbG9hdPo/wAAAbWRlZmF1bHREb3VibGX6QCAAAG1kZWZhdWx0U3RyaW5nZmN1c3RvbWtkZWZhdWx0QmxvYkVoZWxsb2tkZWZhdWx0RW51bWNCYXJuZGVmYXVsdEludEVudW0Ca3plcm9Cb29sZWFu9Wh6ZXJvQnl0ZQFpemVyb1Nob3J0AWt6ZXJvSW50ZWdlcgFoemVyb0xvbmcBaXplcm9GbG9hdPpAUAAAanplcm9Eb3VibGX6QJgAAGtlbXB0eVN0cmluZ2lub3QgZW1wdHlpZW1wdHlCbG9iQ2FiYw=="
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
        body: "tG5kZWZhdWx0Qm9vbGVhbvVrZGVmYXVsdEJ5dGUHbGRlZmF1bHRTaG9ydAhuZGVmYXVsdEludGVnZXIJa2RlZmF1bHRMb25nCmxkZWZhdWx0RmxvYXT6P6AAAG1kZWZhdWx0RG91Ymxl+kAQAABtZGVmYXVsdFN0cmluZ2dkZWZhdWx0a2RlZmF1bHRCbG9iR2RlZmF1bHRrZGVmYXVsdEVudW1jRm9vbmRlZmF1bHRJbnRFbnVtAWt6ZXJvQm9vbGVhbvRoemVyb0J5dGUAaXplcm9TaG9ydABremVyb0ludGVnZXIAaHplcm9Mb25nAGl6ZXJvRmxvYXT6AAAAAGp6ZXJvRG91Ymxl+gAAAABrZW1wdHlTdHJpbmdgaWVtcHR5QmxvYkA="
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
        body: "oA=="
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
        body: "oA=="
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
        body: "omtkZWZhdWx0TGlzdIJhYWFiamRlZmF1bHRNYXCiZGtleTFmdmFsdWUxZGtleTJmdmFsdWUy"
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
        body: "omtkZWZhdWx0TGlzdIBqZGVmYXVsdE1hcKA="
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
        body: "oWh0b3BMZXZlbKNmbmVzdGVko2hncmVldGluZ2VoZWxsb2Vjb3VudABlaW5uZXKhaGZhcmV3ZWxsZ2dvb2RieWVqbmVzdGVkTGlzdIKjaGdyZWV0aW5nYmhpZWNvdW50BWVpbm5lcqFoZmFyZXdlbGxjYnllo2hncmVldGluZ2J5b2Vjb3VudAZlaW5uZXKhaGZhcmV3ZWxsZWxhdGVyaW5lc3RlZE1hcKJmZW50cnkxo2hncmVldGluZ2NoZXllY291bnQKZWlubmVyoWhmYXJld2VsbGRjaWFvZmVudHJ5MqNoZ3JlZXRpbmdjc3VwZWNvdW50C2Vpbm5lcqFoZmFyZXdlbGxlYWRpb3M="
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
        body: "oWh0b3BMZXZlbKNmbmVzdGVkoGpuZXN0ZWRMaXN0gqCgaW5lc3RlZE1hcKJmZW50cnkxoGZlbnRyeTKg"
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
        body: "qm5yZXF1aXJlZFN0cmluZ2VoZWxsb29yZXF1aXJlZEludGVnZXIYKm9yZXF1aXJlZEJvb2xlYW71bHJlcXVpcmVkTGlzdIJhYWFia3JlcXVpcmVkTWFwomRrZXkxZnZhbHVlMWRrZXkyZnZhbHVlMngZcmVxdWlyZWRTdHJpbmdXaXRoRGVmYXVsdGZjdXN0b214GnJlcXVpcmVkSW50ZWdlcldpdGhEZWZhdWx0BXgacmVxdWlyZWRCb29sZWFuV2l0aERlZmF1bHT1d3JlcXVpcmVkTGlzdFdpdGhEZWZhdWx0gmFjYWR2cmVxdWlyZWRNYXBXaXRoRGVmYXVsdKJiazFidjFiazJidjI="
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
        body: "oA=="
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
        body: "pW5yZXF1aXJlZFN0cmluZ2hwcm92aWRlZG9yZXF1aXJlZEludGVnZXIBb3JlcXVpcmVkQm9vbGVhbvVscmVxdWlyZWRMaXN0gmF4YXlrcmVxdWlyZWRNYXCiYWFhYmFjYWQ="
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
        body: "pHBzcGFyc2VTdHJpbmdMaXN0hfZlaGVsbG/2ZXdvcmxk9m9zcGFyc2VTdHJpbmdNYXCjZGtleTH2ZGtleTJldmFsdWVka2V5M2Z2YWx1ZTJwc3BhcnNlU3RydWN0TGlzdIT2o2xzdHJpbmdNZW1iZXJhYW1pbnRlZ2VyTWVtYmVyAW1ib29sZWFuTWVtYmVy9fajbHN0cmluZ01lbWJlcmFibWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL0b3NwYXJzZVN0cnVjdE1hcKNka2V5MfZka2V5MqNsc3RyaW5nTWVtYmVyYWFtaW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVka2V5M6Nsc3RyaW5nTWVtYmVyYWJtaW50ZWdlck1lbWJlcgJtYm9vbGVhbk1lbWJlcvQ="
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
        body: "pHBzcGFyc2VTdHJpbmdMaXN0hfZlaGVsbG/2ZXdvcmxk9m9zcGFyc2VTdHJpbmdNYXCjZGtleTH2ZGtleTJldmFsdWVka2V5M2Z2YWx1ZTJwc3BhcnNlU3RydWN0TGlzdIT2o2xzdHJpbmdNZW1iZXJhYW1pbnRlZ2VyTWVtYmVyAW1ib29sZWFuTWVtYmVy9fajbHN0cmluZ01lbWJlcmFibWludGVnZXJNZW1iZXICbWJvb2xlYW5NZW1iZXL0b3NwYXJzZVN0cnVjdE1hcKNka2V5MfZka2V5MqNsc3RyaW5nTWVtYmVyYWFtaW50ZWdlck1lbWJlcgFtYm9vbGVhbk1lbWJlcvVka2V5M6Nsc3RyaW5nTWVtYmVyYWJtaW50ZWdlck1lbWJlcgJtYm9vbGVhbk1lbWJlcvQ="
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
        body: "oA=="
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
        body: "oA=="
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
        body: "onBkZWZhdWx0VGltZXN0YW1wwRpf7xbwbXplcm9UaW1lc3RhbXDBGmBAar8="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { defaultTimestamp: 1609504496, zeroTimestamp: 1614834367 }
    }
    {
        id: "RpcV2CborDefaultTimestampsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes timestamp members explicitly set to their default values, including the zero timestamp"""
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborCorpusTests/operation/DefaultTimestamps"
        body: "onBkZWZhdWx0VGltZXN0YW1wwRpf7w2QbXplcm9UaW1lc3RhbXDBAA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        requireHeaders: ["Content-Length"]
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: { defaultTimestamp: 1609502096, zeroTimestamp: 0 }
    }
])

apply DefaultTimestamps @httpResponseTests([
    {
        id: "RpcV2CborDefaultTimestampsPopulatesDefaultsOnDeserialize"
        documentation: """
            Client fills default timestamp values when members are absent in response"""
        protocol: rpcv2Cbor
        code: 200
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: { defaultTimestamp: 1609502096, zeroTimestamp: 0 }
    }
])

apply DefaultCollections @httpResponseTests([
    {
        id: "RpcV2CborDefaultCollectionsPopulatesEmptyDefaultsOnDeserialize"
        documentation: """
            Client fills the empty list and map defaults when the members are absent in response"""
        protocol: rpcv2Cbor
        code: 200
        body: "oA=="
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
        body: "omtkZWZhdWx0TGlzdIJhYWFiamRlZmF1bHRNYXCiZGtleTFmdmFsdWUxZGtleTJmdmFsdWUy"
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
        body: "omtkZWZhdWx0TGlzdIBqZGVmYXVsdE1hcKA="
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
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        appliesTo: "client"
        params: {}
    }
])
