$version: "2.1"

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
        body: #hex """
            a0  # map(0)
            """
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
        body: #hex """
            a2                                                                      # map(2)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 29                                                                #   text(41) "aws.protocoltests.corpus#QueryCompatError"
                  6177732e70726f746f636f6c74657374732e636f72707573235175657279436f
                  6d7061744572726f72
               67 6d657373616765                                                    #   text(7) "message"
               78 18                                                                #   text(24) "query compatible failure"
                  717565727920636f6d70617469626c65206661696c757265
            """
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
        body: #hex """
            a2                                                                      # map(2)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 33                                                                #   text(51) "aws.protocoltests.corpus#QueryCompatCustomCodeError"
                  6177732e70726f746f636f6c74657374732e636f72707573235175657279436f
                  6d706174437573746f6d436f64654572726f72
               67 6d657373616765                                                    #   text(7) "message"
               78 1b                                                                #   text(27) "customized query error code"
                  637573746f6d697a6564207175657279206572726f7220636f6465
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", "x-amzn-query-error": "CustomCode;Sender" }
        params: { message: "customized query error code" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "CustomCode", type: "Sender" }
    }
])
