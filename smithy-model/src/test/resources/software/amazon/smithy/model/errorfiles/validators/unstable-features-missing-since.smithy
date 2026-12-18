$version: "2.0"

namespace smithy.example

@unstableFeatures(
    MISSING_SINCE_PREVIEW: { reason: "PREVIEW" }
)
service MyService {
    version: "2020-01-01"
    operations: [
        MissingSinceOperation
    ]
}

@unstable(featureId: "MISSING_SINCE_PREVIEW")
operation MissingSinceOperation {}
