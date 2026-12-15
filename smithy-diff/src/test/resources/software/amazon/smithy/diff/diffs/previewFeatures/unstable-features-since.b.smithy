$version: "2.0"

namespace smithy.example

@unstableFeatures(
    UPDATED_PREVIEW: { reason: "PREVIEW", since: "2026-02-01" }
)
service Example {
    version: "2020-01-01"
    operations: [
        UpdatedOp
        GraduatedOp
    ]
}

@unstable(featureId: "UPDATED_PREVIEW")
operation UpdatedOp {}

operation GraduatedOp {}

// A service that is itself a preview owner.
@unstableFeatures(
    SERVICE_PREVIEW: { reason: "PREVIEW", since: "2026-02-01" }
)
@unstable(featureId: "SERVICE_PREVIEW")
service PreviewSvc {
    version: "2020-01-01"
}
