$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#awsQuery
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#NamedScalarMembers @httpRequestTests([
    {
        id: "AwsQueryNamedScalarMembersSerialize"
        documentation: """
            awsQuery names every member by its @xmlName and ignores @jsonName, so each member serializes under its @xmlName"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedScalarMembers&Version=2020-01-08&xmlBooleanMember=true&xmlByteMember=7&xmlShortMember=300&xmlIntegerMember=70000&xmlLongMember=9000000000&xmlFloatMember=3.25&xmlDoubleMember=6.125&xmlStringMember=named&xmlBlobMember=YmFy&xmlTimestampMember=2021-01-01T11%3A54%3A56Z&xmlEnumMember=Bar&xmlIntEnumMember=2"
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
        id: "AwsQueryNamedScalarMembersDeserialize"
        documentation: """
            awsQuery names every member by its @xmlName and ignores @jsonName, so each member deserializes from its @xmlName"""
        protocol: awsQuery
        code: 200
        body: """
            <NamedScalarMembersResponse xmlns="https://example.com/">
                <NamedScalarMembersResult>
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
                </NamedScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryNamedStructOfScalarsSerialize"
        documentation: "Serializes a nested structure whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedStructOfScalars&Version=2020-01-08&xmlNested.xmlStringMember=nestedNamed&xmlNested.xmlIntegerMember=91&xmlNested.xmlBooleanMember=true&xmlNested.xmlTimestampMember=2021-01-02T11%3A54%3A56Z"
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
        id: "AwsQueryNamedStructOfScalarsDeserialize"
        documentation: "Deserializes a nested structure whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedStructOfScalarsResponse xmlns="https://example.com/">
                <NamedStructOfScalarsResult>
                    <xmlNested>
                        <xmlStringMember>nestedNamed</xmlStringMember>
                        <xmlIntegerMember>91</xmlIntegerMember>
                        <xmlBooleanMember>true</xmlBooleanMember>
                        <xmlTimestampMember>2021-01-02T11:54:56Z</xmlTimestampMember>
                    </xmlNested>
                </NamedStructOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryNamedListOfScalarsSerialize"
        documentation: "Serializes lists under the @xmlName of the member holding them"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedListOfScalars&Version=2020-01-08&xmlStrings.member.1=alpha&xmlStrings.member.2=beta&xmlIntegers.member.1=11&xmlIntegers.member.2=22&xmlTimestamps.member.1=2021-01-01T11%3A54%3A56Z&xmlTimestamps.member.2=2021-01-02T11%3A54%3A56Z"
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
        id: "AwsQueryNamedListOfScalarsDeserialize"
        documentation: "Deserializes lists under the @xmlName of the member holding them"
        protocol: awsQuery
        code: 200
        body: """
            <NamedListOfScalarsResponse xmlns="https://example.com/">
                <NamedListOfScalarsResult>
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
                </NamedListOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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

apply smithy.protocoltests.corpus#NamedMapOfScalars @httpRequestTests([
    {
        id: "AwsQueryNamedMapOfScalarsSerialize"
        documentation: "Serializes maps under the @xmlName of the member holding them"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedMapOfScalars&Version=2020-01-08&xmlStrings.entry.1.key=stringKeyOne&xmlStrings.entry.1.value=gamma&xmlStrings.entry.2.key=stringKeyTwo&xmlStrings.entry.2.value=delta&xmlIntegers.entry.1.key=integerKeyOne&xmlIntegers.entry.1.value=33&xmlIntegers.entry.2.key=integerKeyTwo&xmlIntegers.entry.2.value=44&xmlTimestamps.entry.1.key=timestampKeyOne&xmlTimestamps.entry.1.value=2021-01-03T11%3A54%3A56Z&xmlTimestamps.entry.2.key=timestampKeyTwo&xmlTimestamps.entry.2.value=2021-01-04T11%3A54%3A56Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            strings: { stringKeyOne: "gamma", stringKeyTwo: "delta" }
            integers: { integerKeyOne: 33, integerKeyTwo: 44 }
            timestamps: { timestampKeyOne: #timestamp "2021-01-03T11:54:56Z", timestampKeyTwo: #timestamp "2021-01-04T11:54:56Z" }
        }
    }
])

apply smithy.protocoltests.corpus#NamedMapOfScalars @httpResponseTests([
    {
        id: "AwsQueryNamedMapOfScalarsDeserialize"
        documentation: "Deserializes maps under the @xmlName of the member holding them"
        protocol: awsQuery
        code: 200
        body: """
            <NamedMapOfScalarsResponse xmlns="https://example.com/">
                <NamedMapOfScalarsResult>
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
                </NamedMapOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryNamedUnionStringSerialize"
        documentation: "Serializes the string variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&xmlValue.xmlStringMember=unionString"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { stringMember: "unionString" }
        }
    }
    {
        id: "AwsQueryNamedUnionIntegerSerialize"
        documentation: "Serializes the integer variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&xmlValue.xmlIntegerMember=55"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { integerMember: 55 }
        }
    }
    {
        id: "AwsQueryNamedUnionBooleanSerialize"
        documentation: "Serializes the boolean variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&xmlValue.xmlBooleanMember=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { booleanMember: true }
        }
    }
    {
        id: "AwsQueryNamedUnionListSerialize"
        documentation: "Serializes the list variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&xmlValue.xmlListMember.member.1=epsilon&xmlValue.xmlListMember.member.2=zeta"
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
        id: "AwsQueryNamedUnionMapSerialize"
        documentation: "Serializes the map variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&xmlValue.xmlMapMember.entry.1.key=mapKeyOne&xmlValue.xmlMapMember.entry.1.value=eta&xmlValue.xmlMapMember.entry.2.key=mapKeyTwo&xmlValue.xmlMapMember.entry.2.value=theta"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                mapMember: { mapKeyOne: "eta", mapKeyTwo: "theta" }
            }
        }
    }
    {
        id: "AwsQueryNamedUnionStructSerialize"
        documentation: "Serializes the structure variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NamedUnionMembers&Version=2020-01-08&xmlValue.xmlStructMember.xmlStringMember=unionNested&xmlValue.xmlStructMember.xmlIntegerMember=63&xmlValue.xmlStructMember.xmlBooleanMember=true&xmlValue.xmlStructMember.xmlTimestampMember=2021-01-03T11%3A54%3A56Z"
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
        id: "AwsQueryNamedUnionStringDeserialize"
        documentation: "Deserializes the string variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <NamedUnionMembersResult>
                    <xmlValue>
                        <xmlStringMember>unionString</xmlStringMember>
                    </xmlValue>
                </NamedUnionMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { stringMember: "unionString" }
        }
    }
    {
        id: "AwsQueryNamedUnionIntegerDeserialize"
        documentation: "Deserializes the integer variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <NamedUnionMembersResult>
                    <xmlValue>
                        <xmlIntegerMember>55</xmlIntegerMember>
                    </xmlValue>
                </NamedUnionMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { integerMember: 55 }
        }
    }
    {
        id: "AwsQueryNamedUnionBooleanDeserialize"
        documentation: "Deserializes the boolean variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <NamedUnionMembersResult>
                    <xmlValue>
                        <xmlBooleanMember>true</xmlBooleanMember>
                    </xmlValue>
                </NamedUnionMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </NamedUnionMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { booleanMember: true }
        }
    }
    {
        id: "AwsQueryNamedUnionListDeserialize"
        documentation: "Deserializes the list variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <NamedUnionMembersResult>
                    <xmlValue>
                        <xmlListMember>
                            <member>epsilon</member>
                            <member>zeta</member>
                        </xmlListMember>
                    </xmlValue>
                </NamedUnionMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryNamedUnionMapDeserialize"
        documentation: "Deserializes the map variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <NamedUnionMembersResult>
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
                </NamedUnionMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
        id: "AwsQueryNamedUnionStructDeserialize"
        documentation: "Deserializes the structure variant of a union whose members carry naming traits, under the @xmlName of each member"
        protocol: awsQuery
        code: 200
        body: """
            <NamedUnionMembersResponse xmlns="https://example.com/">
                <NamedUnionMembersResult>
                    <xmlValue>
                        <xmlStructMember>
                            <xmlStringMember>unionNested</xmlStringMember>
                            <xmlIntegerMember>63</xmlIntegerMember>
                            <xmlBooleanMember>true</xmlBooleanMember>
                            <xmlTimestampMember>2021-01-03T11:54:56Z</xmlTimestampMember>
                        </xmlStructMember>
                    </xmlValue>
                </NamedUnionMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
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
