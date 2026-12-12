$version: "2.0"

namespace smithy.example

structure Container {
    shape: Shape
    defaulted: DefaultDiscriminator
}

/// A shape.
@discriminated("type")
union Shape {
    circle: CircleData

    /// The jsonName trait has no effect on the discriminator value.
    @jsonName("rect")
    rectangle: RectangleData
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
