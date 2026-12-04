$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use smithy.protocoltests.corpus#CoreProtocolTestService
use smithy.protocoltests.corpus#MiscSerdeTraitProtocolTestService
use smithy.protocoltests.corpus#NamingProtocolTestService
use smithy.protocoltests.corpus#OptionalityProtocolTestService
use smithy.protocoltests.corpus#XmlTraitsProtocolTestService

@ec2Query
@xmlNamespace(uri: "https://example.com/")
@aws.api#service(sdkId: "Ec2QueryCorpus", arnNamespace: "ec2querycorpus")
@aws.auth#sigv4(name: "ec2querycorpus")
@title("EC2 Query Corpus Protocol Tests")
service Ec2QueryCorpusTests with [
    CoreProtocolTestService
    OptionalityProtocolTestService
    XmlTraitsProtocolTestService
    NamingProtocolTestService
    MiscSerdeTraitProtocolTestService
    Ec2QueryNamesProtocolTestService
] { version: "2020-01-08" }
