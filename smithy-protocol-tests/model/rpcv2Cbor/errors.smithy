$version: "2"

namespace smithy.protocoltests.rpcv2Cbor

use smithy.protocols#rpcv2Cbor
use smithy.test#httpResponseTests

/// This operation has three possible return values:
///
/// 1. A successful response in the form of GreetingWithErrorsOutput
/// 2. An InvalidGreeting error.
/// 3. A ComplexError error.
///
/// Implementations must be able to successfully take a response and
/// properly deserialize successful and error responses.
@idempotent
operation GreetingWithErrors {
    output: GreetingWithErrorsOutput
    errors: [
        InvalidGreeting
        ComplexError
    ]
}

structure GreetingWithErrorsOutput {
    greeting: String
}

/// This error is thrown when an invalid greeting value is provided.
@error("client")
structure InvalidGreeting {
    Message: String
}

apply InvalidGreeting @httpResponseTests([
    {
        id: "RpcV2CborInvalidGreetingError"
        documentation: "Parses simple RpcV2 Cbor errors"
        protocol: rpcv2Cbor
        params: { Message: "Hi" }
        code: 400
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex """
            bf                    # map(*)
               66 5f5f74797065    #   text(6) "__type"
               78 2e              #   text(46) "smithy.protocoltests.rpcv2Cbor#InvalidGreeting"
                  736d697468792e70726f746f636f6c74657374732e727063763243626f722349
                  6e76616c69644772656574696e67
               67 4d657373616765  #   text(7) "Message"
               62 4869            #   text(2) "Hi"
            ff                    # break
            """
        bodyMediaType: "application/cbor"
    }
])

/// This error is thrown when a request is invalid.
@error("client")
structure ComplexError {
    TopLevel: String
    Nested: ComplexNestedErrorData
}

structure ComplexNestedErrorData {
    Foo: String
}

apply ComplexError @httpResponseTests([
    {
        id: "RpcV2CborComplexError"
        documentation: "Parses a complex error with no message member"
        protocol: rpcv2Cbor
        params: {
            TopLevel: "Top level"
            Nested: { Foo: "bar" }
        }
        code: 400
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex """
            bf                        # map(*)
               66 5f5f74797065        #   text(6) "__type"
               78 2b                  #   text(43) "smithy.protocoltests.rpcv2Cbor#ComplexError"
                  736d697468792e70726f746f636f6c74657374732e727063763243626f722343
                  6f6d706c65784572726f72
               68 546f704c6576656c    #   text(8) "TopLevel"
               69 546f70206c6576656c  #   text(9) "Top level"
               66 4e6573746564        #   text(6) "Nested"
               bf                     #   map(*)
                  63 466f6f           #     text(3) "Foo"
                  63 626172           #     text(3) "bar"
               ff                     #   break
            ff                        # break
            """
        bodyMediaType: "application/cbor"
    }
    {
        id: "RpcV2CborEmptyComplexError"
        protocol: rpcv2Cbor
        code: 400
        headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/cbor" }
        body: #hex """
            bf                  # map(*)
               66 5f5f74797065  #   text(6) "__type"
               78 2b            #   text(43) "smithy.protocoltests.rpcv2Cbor#ComplexError"
                  736d697468792e70726f746f636f6c74657374732e727063763243626f722343
                  6f6d706c65784572726f72
            ff                  # break
            """
        bodyMediaType: "application/cbor"
    }
])
