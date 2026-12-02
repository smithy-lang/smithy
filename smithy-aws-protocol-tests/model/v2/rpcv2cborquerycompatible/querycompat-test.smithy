$version: "2.0"

namespace aws.protocoltests.corpus

use aws.protocoltests.config#ErrorCodeParams
use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply QueryCompatErrorOp @httpRequestTests([
    {
        id: "RpcV2CborQueryCompatSendsQueryModeHeader"
        documentation: "Clients for query-compatible services MUST send the x-amzn-query-mode header"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborQueryCompatCorpusTests/operation/QueryCompatErrorOp"
        body: "oA=="
        bodyMediaType: "application/cbor"
        headers: {
            "smithy-protocol": "rpc-v2-cbor"
            "Content-Type": "application/cbor"
            Accept: "application/cbor"
            "x-amzn-query-mode": "true"
        }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target"]
        params: {}
    }
])

apply QueryCompatError @httpResponseTests([
    {
        id: "RpcV2CborQueryCompatNoCustomCodeError"
        documentation: """
            Parses an error that declares no @awsQueryError, so no
            x-amzn-query-error header is sent and the code exposed to the caller
            is the error shape's own name"""
        protocol: rpcv2Cbor
        code: 400
        body: "omZfX3R5cGV4KWF3cy5wcm90b2NvbHRlc3RzLmNvcnB1cyNRdWVyeUNvbXBhdEVycm9yZ21lc3NhZ2V4GHF1ZXJ5IGNvbXBhdGlibGUgZmFpbHVyZQ=="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        forbidHeaders: ["x-amzn-query-error"]
        params: { message: "query compatible failure" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "QueryCompatError" }
    }
])

apply QueryCompatCustomCodeError @httpResponseTests([
    {
        id: "RpcV2CborQueryCompatCustomCodeError"
        documentation: """
            Parses an error whose @awsQueryError code is surfaced through the
            x-amzn-query-error header, and exposes that customized code rather
            than the shape name"""
        protocol: rpcv2Cbor
        code: 400
        body: "omZfX3R5cGV4M2F3cy5wcm90b2NvbHRlc3RzLmNvcnB1cyNRdWVyeUNvbXBhdEN1c3RvbUNvZGVFcnJvcmdtZXNzYWdleBtjdXN0b21pemVkIHF1ZXJ5IGVycm9yIGNvZGU="
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", "x-amzn-query-error": "CustomCode;Sender" }
        params: { message: "customized query error code" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "CustomCode", type: "Sender" }
    }
])
