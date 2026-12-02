$version: "2.0"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor

// The Document layer is not mixed in because rpcv2Cbor does not support
// document types.
@rpcv2Cbor
@title("RpcV2 CBOR Corpus Protocol Tests")
service RpcV2CborCorpusTests with [
    CoreProtocolTestService
    OptionalityProtocolTestService
    EventStreamProtocolTestService
    HttpErrorProtocolTestService
    NamingProtocolTestService
    MiscSerdeTraitProtocolTestService
] {}
