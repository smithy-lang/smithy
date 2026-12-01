$version: "2"

namespace smithy.example

use smithy.contracts#contracts

service Crypto {
    operations: [Encrypt]
    resources: [Key]
}

resource Key {
    identifiers: {keyId: String}
}

// The `before` snapshot holds two instances of the one service. A world snapshot may hold
// at most one instance of each service shape, so the snapshot itself is invalid. The
// contract does not read `before`, so the only event is the world-snapshot one.
@contracts({
    KeyRefPresent: {
        documentation: "A trivial precondition that does not read the world snapshot."
        expression: "requires(@, &(input.keyRef != `null`))"
    }
})
@examples([
    {
        title: "Two instances of one service"
        input: {keyRef: "k1"}
        output: {}
        before: {"smithy.example#Crypto": [{resources: {}}, {resources: {}}]}
    }
])
operation Encrypt {
    input: EncryptInput
    output: EncryptOutput
}

@input
structure EncryptInput {
    @required
    keyRef: String
}

@output
structure EncryptOutput {}
