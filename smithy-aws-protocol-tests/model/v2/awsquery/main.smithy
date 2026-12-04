$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#awsQuery
use smithy.protocoltests.corpus#CoreProtocolTestService
use smithy.protocoltests.corpus#MiscSerdeTraitProtocolTestService
use smithy.protocoltests.corpus#NamingProtocolTestService
use smithy.protocoltests.corpus#OptionalityProtocolTestService
use smithy.protocoltests.corpus#XmlTraitsProtocolTestService

@awsQuery
@xmlNamespace(uri: "https://example.com/")
@aws.api#service(sdkId: "QueryCorpus", arnNamespace: "querycorpus")
@aws.auth#sigv4(name: "querycorpus")
@title("AWS Query Corpus Protocol Tests")
service AwsQueryCorpusTests with [
    CoreProtocolTestService
    OptionalityProtocolTestService
    XmlTraitsProtocolTestService
    NamingProtocolTestService
    MiscSerdeTraitProtocolTestService
] {
    version: "2020-01-08"
    operations: [
        QueryCompatErrorOp
    ]
}
