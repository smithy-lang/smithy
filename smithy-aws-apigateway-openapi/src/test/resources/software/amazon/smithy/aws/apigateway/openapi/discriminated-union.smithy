$version: "2.0"

namespace example.smithy

use aws.protocols#restJson1

@restJson1
service MyService {
    version: "2026-12-11"
    operations: [PutShape]
}

@http(method: "PUT", uri: "/shape")
@idempotent
operation PutShape {
    input := {
        shape: Shape
    }
}

@discriminated("type")
union Shape {
    circle: CircleData
    rounded_rectangle: RectangleData
}

structure CircleData {
    radius: Integer
}

structure RectangleData {
    width: Integer
    height: Integer
}
