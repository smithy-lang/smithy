$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#NamedScalarMembers @httpRequestTests([
    {
        id: "Ec2QueryNamedScalarMembersSerialize"
        documentation: """
            ec2Query names every member by its @xmlName and ignores @jsonName, so each member serializes under its @xmlName with the first letter uppercased"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedScalarMembers&Version=2020-01-08&XmlBooleanMember=true&XmlByteMember=7&XmlShortMember=300&XmlIntegerMember=70000&XmlLongMember=9000000000&XmlFloatMember=3.25&XmlDoubleMember=6.125&XmlStringMember=named&XmlBlobMember=YmFy&XmlTimestampMember=2021-01-01T11%3A54%3A56Z&XmlEnumMember=Bar&XmlIntEnumMember=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleanMember: true
            byteMember: 7
            shortMember: 300
            integerMember: 70000
            longMember: 9000000000
            floatMember: 3.25
            doubleMember: 6.125
            stringMember: "named"
            blobMember: "bar"
            timestampMember: #timestamp "2021-01-01T11:54:56Z"
            enumMember: "Bar"
            intEnumMember: 2
        }
    }
])

apply smithy.protocoltests.corpus#NamedScalarMembers @httpResponseTests([
    {
        id: "Ec2QueryNamedScalarMembersDeserialize"
        documentation: """
            ec2Query names every member by its @xmlName and ignores @jsonName, so each member deserializes from its @xmlName"""
        protocol: ec2Query
        code: 200
        body: """
            <NamedScalarMembersResponse xmlns="https://example.com/">
                <xmlBooleanMember>true</xmlBooleanMember>
                <xmlByteMember>7</xmlByteMember>
                <xmlShortMember>300</xmlShortMember>
                <xmlIntegerMember>70000</xmlIntegerMember>
                <xmlLongMember>9000000000</xmlLongMember>
                <xmlFloatMember>3.25</xmlFloatMember>
                <xmlDoubleMember>6.125</xmlDoubleMember>
                <xmlStringMember>named</xmlStringMember>
                <xmlBlobMember>YmFy</xmlBlobMember>
                <xmlTimestampMember>2021-01-01T11:54:56Z</xmlTimestampMember>
                <xmlEnumMember>Bar</xmlEnumMember>
                <xmlIntEnumMember>2</xmlIntEnumMember>
            </NamedScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleanMember: true
            byteMember: 7
            shortMember: 300
            integerMember: 70000
            longMember: 9000000000
            floatMember: 3.25
            doubleMember: 6.125
            stringMember: "named"
            blobMember: "bar"
            timestampMember: #timestamp "2021-01-01T11:54:56Z"
            enumMember: "Bar"
            intEnumMember: 2
        }
    }
])

apply smithy.protocoltests.corpus#NamedStructOfScalars @httpRequestTests([
    {
        id: "Ec2QueryNamedStructOfScalarsSerialize"
        documentation: "Serializes a nested structure whose members carry naming traits, under the @xmlName of each member with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedStructOfScalars&Version=2020-01-08&XmlNested.XmlStringMember=nestedNamed&XmlNested.XmlIntegerMember=91&XmlNested.XmlBooleanMember=true&XmlNested.XmlTimestampMember=2021-01-02T11%3A54%3A56Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: {
                stringMember: "nestedNamed"
                integerMember: 91
                booleanMember: true
                timestampMember: #timestamp "2021-01-02T11:54:56Z"
            }
        }
    }
])

apply smithy.protocoltests.corpus#NamedStructOfScalars @httpResponseTests([
    {
        id: "Ec2QueryNamedStructOfScalarsDeserialize"
        documentation: "Deserializes a nested structure whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedStructOfScalarsResponse xmlns="https://example.com/">
                <xmlNested>
                    <xmlStringMember>nestedNamed</xmlStringMember>
                    <xmlIntegerMember>91</xmlIntegerMember>
                    <xmlBooleanMember>true</xmlBooleanMember>
                    <xmlTimestampMember>2021-01-02T11:54:56Z</xmlTimestampMember>
                </xmlNested>
            </NamedStructOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            nested: {
                stringMember: "nestedNamed"
                integerMember: 91
                booleanMember: true
                timestampMember: #timestamp "2021-01-02T11:54:56Z"
            }
        }
    }
])

apply smithy.protocoltests.corpus#NamedListOfScalars @httpRequestTests([
    {
        id: "Ec2QueryNamedListOfScalarsSerialize"
        documentation: "Serializes lists under the @xmlName of the member holding them with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedListOfScalars&Version=2020-01-08&XmlStrings.1=alpha&XmlStrings.2=beta&XmlIntegers.1=11&XmlIntegers.2=22&XmlTimestamps.1=2021-01-01T11%3A54%3A56Z&XmlTimestamps.2=2021-01-02T11%3A54%3A56Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            strings: ["alpha", "beta"]
            integers: [11, 22]
            timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
        }
    }
])

apply smithy.protocoltests.corpus#NamedListOfScalars @httpResponseTests([
    {
        id: "Ec2QueryNamedListOfScalarsDeserialize"
        documentation: "Deserializes lists under the @xmlName of the member holding them"
        protocol: ec2Query
        code: 200
        body: """
            <NamedListOfScalarsResponse xmlns="https://example.com/">
                <xmlStrings>
                    <member>alpha</member>
                    <member>beta</member>
                </xmlStrings>
                <xmlIntegers>
                    <member>11</member>
                    <member>22</member>
                </xmlIntegers>
                <xmlTimestamps>
                    <member>2021-01-01T11:54:56Z</member>
                    <member>2021-01-02T11:54:56Z</member>
                </xmlTimestamps>
            </NamedListOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            strings: ["alpha", "beta"]
            integers: [11, 22]
            timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
        }
    }
])

apply smithy.protocoltests.corpus#NamedMapOfScalars @httpResponseTests([
    {
        id: "Ec2QueryNamedMapOfScalarsDeserialize"
        documentation: "Deserializes maps under the @xmlName of the member holding them"
        protocol: ec2Query
        code: 200
        body: """
            <NamedMapOfScalarsResponse xmlns="https://example.com/">
                <xmlStrings>
                    <entry>
                        <key>stringKeyOne</key>
                        <value>gamma</value>
                    </entry>
                    <entry>
                        <key>stringKeyTwo</key>
                        <value>delta</value>
                    </entry>
                </xmlStrings>
                <xmlIntegers>
                    <entry>
                        <key>integerKeyOne</key>
                        <value>33</value>
                    </entry>
                    <entry>
                        <key>integerKeyTwo</key>
                        <value>44</value>
                    </entry>
                </xmlIntegers>
                <xmlTimestamps>
                    <entry>
                        <key>timestampKeyOne</key>
                        <value>2021-01-03T11:54:56Z</value>
                    </entry>
                    <entry>
                        <key>timestampKeyTwo</key>
                        <value>2021-01-04T11:54:56Z</value>
                    </entry>
                </xmlTimestamps>
            </NamedMapOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            strings: { stringKeyOne: "gamma", stringKeyTwo: "delta" }
            integers: { integerKeyOne: 33, integerKeyTwo: 44 }
            timestamps: { timestampKeyOne: #timestamp "2021-01-03T11:54:56Z", timestampKeyTwo: #timestamp "2021-01-04T11:54:56Z" }
        }
    }
])

apply smithy.protocoltests.corpus#NamedUnionMembers @httpRequestTests([
    {
        id: "Ec2QueryNamedUnionStringSerialize"
        documentation: "Serializes the string variant of a union whose members carry naming traits, under the @xmlName of each member with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&XmlValue.XmlStringMember=unionString"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { stringMember: "unionString" }
        }
    }
    {
        id: "Ec2QueryNamedUnionIntegerSerialize"
        documentation: "Serializes the integer variant of a union whose members carry naming traits, under the @xmlName of each member with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&XmlValue.XmlIntegerMember=55"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { integerMember: 55 }
        }
    }
    {
        id: "Ec2QueryNamedUnionBooleanSerialize"
        documentation: "Serializes the boolean variant of a union whose members carry naming traits, under the @xmlName of each member with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&XmlValue.XmlBooleanMember=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { booleanMember: true }
        }
    }
    {
        id: "Ec2QueryNamedUnionListSerialize"
        documentation: "Serializes the list variant of a union whose members carry naming traits, under the @xmlName of each member with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&XmlValue.XmlListMember.1=epsilon&XmlValue.XmlListMember.2=zeta"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                listMember: ["epsilon", "zeta"]
            }
        }
    }
    {
        id: "Ec2QueryNamedUnionStructSerialize"
        documentation: "Serializes the structure variant of a union whose members carry naming traits, under the @xmlName of each member with the first letter uppercased"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&XmlValue.XmlStructMember.XmlStringMember=unionNested&XmlValue.XmlStructMember.XmlIntegerMember=63&XmlValue.XmlStructMember.XmlBooleanMember=true&XmlValue.XmlStructMember.XmlTimestampMember=2021-01-03T11%3A54%3A56Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                structMember: {
                    stringMember: "unionNested"
                    integerMember: 63
                    booleanMember: true
                    timestampMember: #timestamp "2021-01-03T11:54:56Z"
                }
            }
        }
    }
])

apply smithy.protocoltests.corpus#NamedUnionMembers @httpResponseTests([
    {
        id: "Ec2QueryNamedUnionStringDeserialize"
        documentation: "Deserializes the string variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <xmlValue>
                    <xmlStringMember>unionString</xmlStringMember>
                </xmlValue>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { stringMember: "unionString" }
        }
    }
    {
        id: "Ec2QueryNamedUnionIntegerDeserialize"
        documentation: "Deserializes the integer variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <xmlValue>
                    <xmlIntegerMember>55</xmlIntegerMember>
                </xmlValue>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { integerMember: 55 }
        }
    }
    {
        id: "Ec2QueryNamedUnionBooleanDeserialize"
        documentation: "Deserializes the boolean variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <xmlValue>
                    <xmlBooleanMember>true</xmlBooleanMember>
                </xmlValue>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { booleanMember: true }
        }
    }
    {
        id: "Ec2QueryNamedUnionListDeserialize"
        documentation: "Deserializes the list variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <xmlValue>
                    <xmlListMember>
                        <member>epsilon</member>
                        <member>zeta</member>
                    </xmlListMember>
                </xmlValue>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                listMember: ["epsilon", "zeta"]
            }
        }
    }
    {
        id: "Ec2QueryNamedUnionMapDeserialize"
        documentation: "Deserializes the map variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <xmlValue>
                    <xmlMapMember>
                        <entry>
                            <key>mapKeyOne</key>
                            <value>eta</value>
                        </entry>
                        <entry>
                            <key>mapKeyTwo</key>
                            <value>theta</value>
                        </entry>
                    </xmlMapMember>
                </xmlValue>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                mapMember: { mapKeyOne: "eta", mapKeyTwo: "theta" }
            }
        }
    }
    {
        id: "Ec2QueryNamedUnionStructDeserialize"
        documentation: "Deserializes the structure variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: ec2Query
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <xmlValue>
                    <xmlStructMember>
                        <xmlStringMember>unionNested</xmlStringMember>
                        <xmlIntegerMember>63</xmlIntegerMember>
                        <xmlBooleanMember>true</xmlBooleanMember>
                        <xmlTimestampMember>2021-01-03T11:54:56Z</xmlTimestampMember>
                    </xmlStructMember>
                </xmlValue>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                structMember: {
                    stringMember: "unionNested"
                    integerMember: 63
                    booleanMember: true
                    timestampMember: #timestamp "2021-01-03T11:54:56Z"
                }
            }
        }
    }
])
