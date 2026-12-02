$version: "2.0"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#httpResponseTests

apply HttpErrorConflict @httpResponseTests([
    {
        id: "RpcV2CborHttpErrorConflictDeserialize"
        documentation: """
            Deserializes a client error whose @httpError(409) overrides the
            default 400 status implied by @error("client")"""
        protocol: rpcv2Cbor
        code: 409
        body: "omZfX3R5cGV4LXNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JDb25mbGljdGdtZXNzYWdld3Jlc291cmNlIGFscmVhZHkgZXhpc3Rz"
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "resource already exists" }
    }
])

apply HttpErrorGone @httpResponseTests([
    {
        id: "RpcV2CborHttpErrorGoneDeserialize"
        documentation: """
            Deserializes a client error whose @httpError(410) overrides the
            default 400 status, with more than one modeled member"""
        protocol: rpcv2Cbor
        code: 410
        body: "o2ZfX3R5cGV4KXNtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JHb25lZ21lc3NhZ2V0cmVzb3VyY2Ugd2FzIGRlbGV0ZWRnZGV0YWlsc3VkZWxldGVkIG9uIDIwMjEtMDEtMDE="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "resource was deleted", details: "deleted on 2021-01-01" }
    }
])

apply HttpErrorServiceUnavailable @httpResponseTests([
    {
        id: "RpcV2CborHttpErrorServiceUnavailableDeserialize"
        documentation: """
            Deserializes a server error whose @httpError(503) overrides the
            default 500 status implied by @error("server")"""
        protocol: rpcv2Cbor
        code: 503
        body: "o2ZfX3R5cGV4N3NtaXRoeS5wcm90b2NvbHRlc3RzLmNvcnB1cyNIdHRwRXJyb3JTZXJ2aWNlVW5hdmFpbGFibGVnbWVzc2FnZW90cnkgYWdhaW4gbGF0ZXJxcmV0cnlBZnRlclNlY29uZHMYKg=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "try again later", retryAfterSeconds: 42 }
    }
])
