$version: "2.0"

namespace smithy.example

use aws.protocols#restJson1

@restJson1
service Example {
    version: "2026-12-01"
    operations: [PutShape]
}

@http(uri: "/", method: "PUT")
@idempotent
operation PutShape {
    input := {
        shape: Shape
        defaulted: DefaultDiscriminator
        conflict: ShapeCircle
    }
}

/// A shape.
@discriminated("type")
union Shape {
    circle: CircleData

    /// The jsonName trait has no effect on the discriminator value.
    @jsonName("rect")
    rectangle: RectangleData

    rounded_rectangle: RectangleData
}

structure CircleData {
    radius: Integer
}

structure RectangleData {
    width: Integer
    height: Integer
}

@discriminated
union DefaultDiscriminator {
    circle: CircleData
}

// Conflicts with the name generated for the `circle` member of `Shape`.
structure ShapeCircle {
    foo: String
}

// Discriminated unions that aren't part of the service are ignored.
@discriminated
union Unused {
    circle: CircleData
}
