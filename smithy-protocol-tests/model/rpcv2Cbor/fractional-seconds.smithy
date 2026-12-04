$version: "2"

namespace smithy.protocoltests.rpcv2Cbor

use smithy.protocols#rpcv2Cbor
use smithy.protocoltests.shared#DateTime
use smithy.test#httpResponseTests

// These tests verify that clients can parse `DateTime` timestamps with fractional seconds.
@tags(["client-only"])
operation FractionalSeconds {
    output: FractionalSecondsOutput
}

apply FractionalSeconds @httpResponseTests([
    {
        id: "RpcV2CborDateTimeWithFractionalSeconds"
        documentation: "Ensures that clients can correctly parse timestamps with fractional seconds"
        protocol: rpcv2Cbor
        code: 200
        body: #hex """
            bf                         # map(*)
               68 6461746574696d65     #   text(8) "datetime"
               c1                      #   epoch datetime, tag(1)
                  fb 41cc37db380fbe77  #     float64(946845296.123)
            ff                         # break
            """
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        params: { datetime: #timestamp "2000-01-02T20:34:56.123Z" }
        bodyMediaType: "application/cbor"
        appliesTo: "client"
    }
])

structure FractionalSecondsOutput {
    datetime: DateTime
}
