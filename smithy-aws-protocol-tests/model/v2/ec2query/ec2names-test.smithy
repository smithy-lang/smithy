$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply aws.protocoltests.corpus#QueryNameMembers @httpRequestTests([
    {
        id: "Ec2QueryQueryNameMembersSerializeUsesQueryName"
        documentation: "Serializes a member under its @ec2QueryName"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=QueryNameMembers&Version=2020-01-08&QueryNamed=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { hasQueryName: "foo" }
    }
    {
        id: "Ec2QueryQueryNameMembersSerializeQueryNameOverXmlName"
        documentation: "Serializes a member that has both traits under its @ec2QueryName, not its @xmlName"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=QueryNameMembers&Version=2020-01-08&QueryNamedOverXml=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { hasQueryAndXmlName: "foo" }
    }
    {
        id: "Ec2QueryQueryNameMembersSerializeUppercasedXmlName"
        documentation: """
            Serializes a member that only has an @xmlName under that name with the first
            letter uppercased"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=QueryNameMembers&Version=2020-01-08&XmlNamed=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { hasXmlName: "foo" }
    }
    {
        id: "Ec2QueryQueryNameMembersSerializeUppercasedMemberName"
        documentation: """
            Serializes a member with no naming trait under its member name with the
            first letter uppercased"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=QueryNameMembers&Version=2020-01-08&PlainMember=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { plainMember: "foo" }
    }
    {
        id: "Ec2QueryQueryNameMembersSerializeNamedList"
        documentation: """
            Serializes a list under the @ec2QueryName of the member holding it. The
            @xmlName of that member is not used"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=QueryNameMembers&Version=2020-01-08&QueryNamedList.1=foo&QueryNamedList.2=bar"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            namedList: ["foo", "bar"]
        }
    }
    {
        id: "Ec2QueryQueryNameMembersSerializeNested"
        documentation: "Applies the naming rules to the members of a nested structure"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=QueryNameMembers&Version=2020-01-08&Nested.NestedQueryNamed=foo&Nested.NestedXmlNamed=bar&Nested.PlainMember=baz"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: { hasQueryName: "foo", hasXmlName: "bar", plainMember: "baz" }
        }
    }
])

apply aws.protocoltests.corpus#QueryNameMembers @httpResponseTests([
    {
        id: "Ec2QueryQueryNameMembersDeserialize"
        documentation: """
            Reads members by their @xmlName or member name. The @ec2QueryName trait only
            affects requests"""
        protocol: ec2Query
        code: 200
        body: """
            <QueryNameMembersResponse xmlns="https://example.com/">
                <hasQueryName>a</hasQueryName>
                <xmlNameForResponse>b</xmlNameForResponse>
                <xmlNamed>c</xmlNamed>
                <plainMember>d</plainMember>
                <xmlNamedList>
                    <member>e</member>
                    <member>f</member>
                </xmlNamedList>
                <nested>
                    <hasQueryName>g</hasQueryName>
                    <nestedXmlNamed>h</nestedXmlNamed>
                    <plainMember>i</plainMember>
                </nested>
            </QueryNameMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            hasQueryName: "a"
            hasQueryAndXmlName: "b"
            hasXmlName: "c"
            plainMember: "d"
            namedList: ["e", "f"]
            nested: { hasQueryName: "g", hasXmlName: "h", plainMember: "i" }
        }
    }
])
