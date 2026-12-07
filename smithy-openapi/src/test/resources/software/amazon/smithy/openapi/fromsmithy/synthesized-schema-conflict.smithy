$version: "2.0"

namespace smithy.example

use aws.protocols#restJson1

@restJson1
service Example {
    version: "2026-12-02"
    operations: [PutThing]
}

@http(uri: "/", method: "PUT")
@idempotent
operation PutThing {
    input := {
        name: String
        thing: PutThingRequestContent
    }
}

// Conflicts with the name of the schema synthesized for the request body of PutThing.
structure PutThingRequestContent {
    value: Integer
}
