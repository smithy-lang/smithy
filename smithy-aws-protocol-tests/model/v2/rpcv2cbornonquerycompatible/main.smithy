$version: "2.1"

namespace aws.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#httpRequestTests

@rpcv2Cbor
@aws.api#service(sdkId: "RpcV2CborNonQueryCompatCorpus", arnNamespace: "rpcv2cbornonquerycompatcorpus")
@aws.auth#sigv4(name: "rpcv2cbornonquerycompatcorpus")
service RpcV2CborNonQueryCompatCorpusTests {
    operations: [
        NonQueryCompatOp
    ]
}

apply NonQueryCompatOp @httpRequestTests([
    {
        id: "RpcV2CborNonQueryCompatForbidsQueryModeHeader"
        documentation: "Clients for services that are not query-compatible MUST NOT send the x-amzn-query-mode header"
        protocol: rpcv2Cbor
        method: "POST"
        uri: "/service/RpcV2CborNonQueryCompatCorpusTests/operation/NonQueryCompatOp"
        body: #hex """
            a0  # map(0)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor", Accept: "application/cbor" }
        forbidHeaders: ["X-Amz-Target", "X-Amzn-Target", "x-amzn-query-mode"]
        params: {}
    }
])
