$version: "2.1"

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
        body: #hex """
            a2                                                                      # map(2)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 2d                                                                #   text(45) "smithy.protocoltests.corpus#HttpErrorConflict"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f72436f6e666c696374
               67 6d657373616765                                                    #   text(7) "message"
               77 7265736f7572636520616c726561647920657869737473                    #   text(23) "resource already exists"
            """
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
        body: #hex """
            a3                                                                      # map(3)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 29                                                                #   text(41) "smithy.protocoltests.corpus#HttpErrorGone"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f72476f6e65
               67 6d657373616765                                                    #   text(7) "message"
               74 7265736f75726365207761732064656c65746564                          #   text(20) "resource was deleted"
               67 64657461696c73                                                    #   text(7) "details"
               75 64656c65746564206f6e20323032312d30312d3031                        #   text(21) "deleted on 2021-01-01"
            """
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
        body: #hex """
            a3                                                                      # map(3)
               66 5f5f74797065                                                      #   text(6) "__type"
               78 37                                                                #   text(55) "smithy.protocoltests.corpus#HttpErrorServiceUnavailable"
                  736d697468792e70726f746f636f6c74657374732e636f727075732348747470
                  4572726f7253657276696365556e617661696c61626c65
               67 6d657373616765                                                    #   text(7) "message"
               6f 74727920616761696e206c61746572                                    #   text(15) "try again later"
               71 726574727941667465725365636f6e6473                                #   text(17) "retryAfterSeconds"
               18 2a                                                                #   unsigned(42)
            """
        bodyMediaType: "application/cbor"
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { message: "try again later", retryAfterSeconds: 42 }
    }
])
