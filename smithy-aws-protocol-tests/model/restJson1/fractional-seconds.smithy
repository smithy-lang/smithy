$version: "2"

namespace aws.protocoltests.restjson

use aws.protocols#restJson1
use aws.protocoltests.shared#DateTime
use smithy.test#httpResponseTests

// These tests verify that clients can parse `DateTime` timestamps with fractional seconds.
@tags(["client-only"])
@http(uri: "/FractionalSeconds", method: "POST")
operation FractionalSeconds {
    output: FractionalSecondsOutput
}

apply FractionalSeconds @httpResponseTests([
    {
        id: "RestJsonDateTimeWithFractionalSeconds"
        documentation: """
            Ensures that clients can correctly parse datetime timestamps with fractional seconds"""
        protocol: restJson1
        code: 200
        body: """
                  {
                      "datetime": "2000-01-02T20:34:56.123Z"
                  }
            """
        params: { datetime: #timestamp "2000-01-02T20:34:56.123Z" }
        bodyMediaType: "application/json"
        appliesTo: "client"
    }
])

structure FractionalSecondsOutput {
    datetime: DateTime
}
