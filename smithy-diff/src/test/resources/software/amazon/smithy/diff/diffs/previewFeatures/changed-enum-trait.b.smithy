$version: "2.0"

namespace smithy.example

// ChangedEnumTrait on an enum reachable only through an operation-level preview owner. Value B is removed.
@unstableFeatures(
    EXAMPLE_PREVIEW: { message: "preview", reason: "PREVIEW", since: "2026-01-01" }
)
service Example {
    version: "2020-01-01"
    operations: [
        PreviewOp
    ]
}

@unstable(featureId: "EXAMPLE_PREVIEW")
operation PreviewOp {
    input: PreviewIn
}

structure PreviewIn {
    e: En
}

enum En {
    A
}
