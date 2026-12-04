// This file defines test cases that test HTTP checksum trait(s).
// See: https://smithy.io/2.0/spec/http-bindings.html#httpchecksumrequired-trait
$version: "2"

namespace aws.protocoltests.restjson

use aws.protocols#restJson1
use smithy.test#httpRequestTests

/// This example tests httpChecksumRequired trait
@suppress(["UnstableTrait"])
@httpChecksumRequired
@http(uri: "/HttpChecksumRequired", method: "POST")
operation HttpChecksumRequired {
    input: HttpChecksumRequiredInputOutput
    output: HttpChecksumRequiredInputOutput
}

structure HttpChecksumRequiredInputOutput {
    foo: String
}

apply HttpChecksumRequired @httpRequestTests([
    {
        id: "RestJsonHttpChecksumRequired"
        documentation: "Adds Content-MD5 header"
        protocol: restJson1
        method: "POST"
        uri: "/HttpChecksumRequired"
        body: """
            {
                "foo":"base64 encoded md5 checksum"
            }
            """
        bodyMediaType: "application/json"
        headers: { "Content-Type": "application/json", "Content-MD5": #hex "88 1d 3f dd 84 a8 ee 66 a2 8c bd 08 18 e8 00 f6" }
        params: { foo: "base64 encoded md5 checksum" }
    }
])
