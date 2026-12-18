$version: "2.0"

namespace smithy.example

// Guards around an @unstableFeatures entry's `since`. In -b, UPDATED_PREVIEW changes its since (blocking) and
// GRADUATED_PREVIEW is removed as its feature becomes GA (allowed). Removing `since` from an entry that remains is
// prevented by `since` being required. PreviewSvc is itself a preview owner, but changing its since must stay
// blocking.
@unstableFeatures(
    UPDATED_PREVIEW: { reason: "PREVIEW", since: "2026-01-01" }
    GRADUATED_PREVIEW: { reason: "PREVIEW", since: "2026-01-01" }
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

@unstable(featureId: "GRADUATED_PREVIEW")
operation GraduatedOp {}

// A service that is itself a preview owner.
@unstableFeatures(
    SERVICE_PREVIEW: { reason: "PREVIEW", since: "2026-01-01" }
)
@unstable(featureId: "SERVICE_PREVIEW")
service PreviewSvc {
    version: "2020-01-01"
}
