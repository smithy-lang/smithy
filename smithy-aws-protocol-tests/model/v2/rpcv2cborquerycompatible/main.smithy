$version: "2.0"

namespace aws.protocoltests.corpus

use aws.protocols#awsQueryCompatible
use smithy.protocols#rpcv2Cbor

@rpcv2Cbor
@awsQueryCompatible
@aws.api#service(sdkId: "RpcV2CborQueryCompatCorpus", arnNamespace: "rpcv2cborquerycompatcorpus")
@aws.auth#sigv4(name: "rpcv2cborquerycompatcorpus")
service RpcV2CborQueryCompatCorpusTests {
    operations: [
        QueryCompatErrorOp
    ]
}
