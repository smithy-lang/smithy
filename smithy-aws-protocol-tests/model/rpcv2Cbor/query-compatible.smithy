$version: "2"

namespace aws.protocoltests.rpcv2cbor

use aws.api#service
use aws.auth#sigv4
use aws.protocols#awsQueryCompatible
use aws.protocols#awsQueryError
use aws.protocoltests.config#ErrorCodeParams
use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

@service(sdkId: "Query Compatible RpcV2 Protocol")
@sigv4(name: "querycompatiblerpcv2protocol")
@rpcv2Cbor
@title("Query Compatible RpcV2 Protocol Service")
@awsQueryCompatible
service QueryCompatibleRpcV2Protocol {
    version: "2025-06-20"
    operations: [
        QueryCompatibleOperation
    ]
}

@idempotent
operation QueryCompatibleOperation {
    errors: [
        NoCustomCodeError
        CustomCodeError
    ]
}

apply QueryCompatibleOperation @httpRequestTests([
    {
        id: "QueryCompatibleRpcV2CborSendsQueryModeHeader"
        documentation: "Clients for query-compatible services MUST send the x-amzn-query-mode header."
        protocol: rpcv2Cbor
        method: "POST"
        headers: { "smithy-protocol": "rpc-v2-cbor", Accept: "application/cbor", "x-amzn-query-mode": "true" }
        forbidHeaders: ["Content-Type", "X-Amz-Target"]
        uri: "/service/QueryCompatibleRpcV2Protocol/operation/QueryCompatibleOperation"
        body: ""
    }
])

@error("client")
structure NoCustomCodeError {
    message: String
}

apply NoCustomCodeError @httpResponseTests([
    {
        id: "QueryCompatibleRpcV2CborNoCustomCodeError"
        documentation: "Parses simple RpcV2 CBOR errors with no query error code"
        protocol: rpcv2Cbor
        params: { message: "Hi" }
        code: 400
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex """
            b9 0002               # map(2)
               66 5f5f74797065    #   text(6) "__type"
               78 2d              #   text(45) "aws.protocoltests.rpcv2cbor#NoCustomCodeError"
                  6177732e70726f746f636f6c74657374732e727063763263626f72234e6f4375
                  73746f6d436f64654572726f72
               67 6d657373616765  #   text(7) "message"
               62 4869            #   text(2) "Hi"
            """
        bodyMediaType: "application/cbor"
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "NoCustomCodeError" }
    }
])

@awsQueryError(code: "Customized", httpResponseCode: 402)
@error("client")
structure CustomCodeError {
    message: String
}

apply CustomCodeError @httpResponseTests([
    {
        id: "QueryCompatibleRpcV2CborCustomCodeError"
        documentation: "Parses simple RpcV2 CBOR errors with query error code"
        protocol: rpcv2Cbor
        params: { message: "Hi" }
        code: 400
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", "x-amzn-query-error": "Customized;Sender" }
        body: #hex """
            b9 0002               # map(2)
               66 5f5f74797065    #   text(6) "__type"
               78 2b              #   text(43) "aws.protocoltests.rpcv2cbor#CustomCodeError"
                  6177732e70726f746f636f6c74657374732e727063763263626f722343757374
                  6f6d436f64654572726f72
               67 6d657373616765  #   text(7) "message"
               62 4869            #   text(2) "Hi"
            """
        bodyMediaType: "application/cbor"
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "Customized", type: "Sender" }
    }
])
