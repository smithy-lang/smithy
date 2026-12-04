$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2QueryName

// Ec2QueryNamesProtocolTestService tests @ec2QueryName, which only ec2Query
// reads, and only when serializing a request. A member without it falls back to
// its @xmlName with the first letter uppercased, then to its own name with the
// first letter uppercased.
@mixin
service Ec2QueryNamesProtocolTestService {
    operations: [
        Ec2QueryNames
    ]
}

operation Ec2QueryNames {
    input := with [Ec2QueryNamesMixin] {}
    output := with [Ec2QueryNamesMixin] {}
}

@mixin
structure Ec2QueryNamesMixin {
    @ec2QueryName("QueryNamed")
    hasQueryName: String

    @ec2QueryName("QueryNamedOverXml")
    @xmlName("xmlNameForResponse")
    hasQueryAndXmlName: String

    @xmlName("xmlNamed")
    hasXmlName: String

    plainMember: String

    @ec2QueryName("QueryNamedList")
    @xmlName("xmlNamedList")
    namedList: Ec2QueryNamesList

    nested: Ec2QueryNamesNested
}

list Ec2QueryNamesList {
    member: String
}

structure Ec2QueryNamesNested {
    @ec2QueryName("NestedQueryNamed")
    hasQueryName: String

    @xmlName("nestedXmlNamed")
    hasXmlName: String

    plainMember: String
}
