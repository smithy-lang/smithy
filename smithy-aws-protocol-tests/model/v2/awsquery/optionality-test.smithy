$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#awsQuery
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#DefaultScalars @httpRequestTests([
    {
        id: "AwsQueryDefaultScalarsOmitsDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize top-level input defaults. The members are
            absent from params, so nothing is serialized: an explicitly provided
            value is always sent, even when it equals the default, so this case
            asserts the client does not fill them in on the caller's behalf."""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultScalars&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        appliesTo: "client"
        params: {}
    }
    {
        id: "AwsQueryDefaultScalarsSerializeNonDefaults"
        tags: ["explicit-over-default"]
        documentation: "Serializes members when explicitly set to non-default values"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultScalars&Version=2020-01-08&defaultBoolean=false&defaultByte=5&defaultShort=10&defaultInteger=42&defaultLong=100&defaultFloat=1.5&defaultDouble=2.5&defaultString=custom&defaultBlob=aGVsbG8%3D&defaultEnum=Bar&defaultIntEnum=2&zeroBoolean=true&zeroByte=1&zeroShort=1&zeroInteger=1&zeroLong=1&zeroFloat=3.25&zeroDouble=4.75&emptyString=not%20empty&emptyBlob=YWJj"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            defaultBoolean: false
            defaultByte: 5
            defaultShort: 10
            defaultInteger: 42
            defaultLong: 100
            defaultFloat: 1.5
            defaultDouble: 2.5
            defaultString: "custom"
            defaultBlob: "hello"
            defaultEnum: "Bar"
            defaultIntEnum: 2
            zeroBoolean: true
            zeroByte: 1
            zeroShort: 1
            zeroInteger: 1
            zeroLong: 1
            zeroFloat: 3.25
            zeroDouble: 4.75
            emptyString: "not empty"
            emptyBlob: "abc"
        }
    }
    {
        id: "AwsQueryDefaultScalarsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes members that are explicitly set to their default value.
            An explicitly provided value is always sent, even when it equals the
            default, including the zero values"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultScalars&Version=2020-01-08&defaultBoolean=true&defaultByte=7&defaultShort=8&defaultInteger=9&defaultLong=10&defaultFloat=1.25&defaultDouble=2.25&defaultString=default&defaultBlob=ZGVmYXVsdA%3D%3D&defaultEnum=Foo&defaultIntEnum=1&zeroBoolean=false&zeroByte=0&zeroShort=0&zeroInteger=0&zeroLong=0&zeroFloat=0&zeroDouble=0&emptyString=&emptyBlob="
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            defaultBoolean: true
            defaultByte: 7
            defaultShort: 8
            defaultInteger: 9
            defaultLong: 10
            defaultFloat: 1.25
            defaultDouble: 2.25
            defaultString: "default"
            defaultBlob: "default"
            defaultEnum: "Foo"
            defaultIntEnum: 1
            zeroBoolean: false
            zeroByte: 0
            zeroShort: 0
            zeroInteger: 0
            zeroLong: 0
            zeroFloat: 0
            zeroDouble: 0
            emptyString: ""
            emptyBlob: ""
        }
    }
])

apply smithy.protocoltests.corpus#DefaultScalars @httpResponseTests([
    {
        id: "AwsQueryDefaultScalarsPopulatesDefaultsOnDeserialize"
        documentation: "Client fills default values when members are absent in response"
        protocol: awsQuery
        code: 200
        body: """
            <DefaultScalarsResponse xmlns="https://example.com/">
                <DefaultScalarsResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </DefaultScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {
            defaultBoolean: true
            defaultByte: 7
            defaultShort: 8
            defaultInteger: 9
            defaultLong: 10
            defaultFloat: 1.25
            defaultDouble: 2.25
            defaultString: "default"
            defaultBlob: "default"
            defaultEnum: "Foo"
            defaultIntEnum: 1
            zeroBoolean: false
            zeroByte: 0
            zeroShort: 0
            zeroInteger: 0
            zeroLong: 0
            zeroFloat: 0
            zeroDouble: 0
            emptyString: ""
            emptyBlob: ""
        }
    }
])

apply smithy.protocoltests.corpus#DefaultCollections @httpRequestTests([
    {
        id: "AwsQueryDefaultCollectionsOmitsEmptyDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize the top-level empty list/map defaults. The
            members are absent from params rather than explicitly set to [] and
            {}, which would have to be serialized."""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultCollections&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        appliesTo: "client"
        params: {}
    }
    {
        id: "AwsQueryDefaultCollectionsSerializeNonEmpty"
        tags: ["explicit-over-default"]
        documentation: "Serializes non-empty list and map"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultCollections&Version=2020-01-08&defaultList.member.1=a&defaultList.member.2=b&defaultMap.entry.1.key=key1&defaultMap.entry.1.value=value1&defaultMap.entry.2.key=key2&defaultMap.entry.2.value=value2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            defaultList: ["a", "b"]
            defaultMap: { key1: "value1", key2: "value2" }
        }
    }
    {
        id: "AwsQueryDefaultCollectionsSerializeExplicitEmpty"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes an explicitly provided empty list as a key with an empty value, and omits the empty map. An explicitly provided value is always sent, even when it equals the default"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultCollections&Version=2020-01-08&defaultList="
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
])

apply smithy.protocoltests.corpus#NestedDefaults @httpRequestTests([
    {
        id: "AwsQueryNestedDefaultsSerialize"
        documentation: "Serializes nested structs with defaults populated"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=NestedDefaults&Version=2020-01-08&topLevel.nested.greeting=hello&topLevel.nested.count=0&topLevel.nested.inner.farewell=goodbye&topLevel.nestedList.member.1.greeting=hi&topLevel.nestedList.member.1.count=5&topLevel.nestedList.member.1.inner.farewell=bye&topLevel.nestedList.member.2.greeting=yo&topLevel.nestedList.member.2.count=6&topLevel.nestedList.member.2.inner.farewell=later&topLevel.nestedMap.entry.1.key=entry1&topLevel.nestedMap.entry.1.value.greeting=hey&topLevel.nestedMap.entry.1.value.count=10&topLevel.nestedMap.entry.1.value.inner.farewell=ciao&topLevel.nestedMap.entry.2.key=entry2&topLevel.nestedMap.entry.2.value.greeting=sup&topLevel.nestedMap.entry.2.value.count=11&topLevel.nestedMap.entry.2.value.inner.farewell=adios"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            topLevel: {
                nested: {
                    greeting: "hello"
                    count: 0
                    inner: { farewell: "goodbye" }
                }
                nestedList: [
                    {
                        greeting: "hi"
                        count: 5
                        inner: { farewell: "bye" }
                    }
                    {
                        greeting: "yo"
                        count: 6
                        inner: { farewell: "later" }
                    }
                ]
                nestedMap: {
                    entry1: {
                        greeting: "hey"
                        count: 10
                        inner: { farewell: "ciao" }
                    }
                    entry2: {
                        greeting: "sup"
                        count: 11
                        inner: { farewell: "adios" }
                    }
                }
            }
        }
    }
])

apply smithy.protocoltests.corpus#NestedDefaults @httpResponseTests([
    {
        id: "AwsQueryNestedDefaultsDeserializePopulatesDefaults"
        documentation: "Client fills defaults for absent nested fields"
        protocol: awsQuery
        code: 200
        body: """
            <NestedDefaultsResponse xmlns="https://example.com/">
                <NestedDefaultsResult>
                    <topLevel>
                        <nested/>
                        <nestedList>
                            <member/>
                            <member/>
                        </nestedList>
                        <nestedMap>
                            <entry>
                                <key>entry1</key>
                                <value/>
                            </entry>
                            <entry>
                                <key>entry2</key>
                                <value/>
                            </entry>
                        </nestedMap>
                    </topLevel>
                </NestedDefaultsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </NestedDefaultsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {
            topLevel: {
                nested: { greeting: "hello", count: 0 }
                nestedList: [
                    {
                        greeting: "hello"
                        count: 0
                    }
                    {
                        greeting: "hello"
                        count: 0
                    }
                ]
                nestedMap: {
                    entry1: { greeting: "hello", count: 0 }
                    entry2: { greeting: "hello", count: 0 }
                }
            }
        }
    }
])

apply smithy.protocoltests.corpus#RequiredMembers @httpRequestTests([
    {
        id: "AwsQueryRequiredMembersSerialize"
        documentation: "Serializes explicitly provided values for all required members"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=RequiredMembers&Version=2020-01-08&requiredString=hello&requiredInteger=42&requiredBoolean=true&requiredList.member.1=a&requiredList.member.2=b&requiredMap.entry.1.key=key1&requiredMap.entry.1.value=value1&requiredMap.entry.2.key=key2&requiredMap.entry.2.value=value2&requiredStringWithDefault=custom&requiredIntegerWithDefault=5&requiredBooleanWithDefault=true&requiredListWithDefault.member.1=c&requiredListWithDefault.member.2=d&requiredMapWithDefault.entry.1.key=k1&requiredMapWithDefault.entry.1.value=v1&requiredMapWithDefault.entry.2.key=k2&requiredMapWithDefault.entry.2.value=v2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            requiredString: "hello"
            requiredInteger: 42
            requiredBoolean: true
            requiredList: ["a", "b"]
            requiredMap: { key1: "value1", key2: "value2" }
            requiredStringWithDefault: "custom"
            requiredIntegerWithDefault: 5
            requiredBooleanWithDefault: true
            requiredListWithDefault: ["c", "d"]
            requiredMapWithDefault: { k1: "v1", k2: "v2" }
        }
    }
])

apply smithy.protocoltests.corpus#RequiredMembers @httpResponseTests([
    {
        id: "AwsQueryRequiredMembersDeserializeZeroValues"
        tags: ["error-correction"]
        documentation: "Client fills zero-values for required fields without defaults when server omits them"
        protocol: awsQuery
        code: 200
        body: """
            <RequiredMembersResponse xmlns="https://example.com/">
                <RequiredMembersResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </RequiredMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {
            requiredString: ""
            requiredInteger: 0
            requiredBoolean: false
            requiredList: []
            requiredMap: {}
            requiredStringWithDefault: "default"
            requiredIntegerWithDefault: 0
            requiredBooleanWithDefault: false
            requiredListWithDefault: []
            requiredMapWithDefault: {}
        }
    }
    {
        id: "AwsQueryRequiredMembersDeserializeDefaults"
        tags: ["error-correction"]
        documentation: "Client fills defaults for required fields with @default when server omits them"
        protocol: awsQuery
        code: 200
        body: """
            <RequiredMembersResponse xmlns="https://example.com/">
                <RequiredMembersResult>
                    <requiredString>provided</requiredString>
                    <requiredInteger>1</requiredInteger>
                    <requiredBoolean>true</requiredBoolean>
                    <requiredList>
                        <member>x</member>
                        <member>y</member>
                    </requiredList>
                    <requiredMap>
                        <entry>
                            <key>a</key>
                            <value>b</value>
                        </entry>
                        <entry>
                            <key>c</key>
                            <value>d</value>
                        </entry>
                    </requiredMap>
                </RequiredMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </RequiredMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {
            requiredString: "provided"
            requiredInteger: 1
            requiredBoolean: true
            requiredList: ["x", "y"]
            requiredMap: { a: "b", c: "d" }
            requiredStringWithDefault: "default"
            requiredIntegerWithDefault: 0
            requiredBooleanWithDefault: false
            requiredListWithDefault: []
            requiredMapWithDefault: {}
        }
    }
])

apply smithy.protocoltests.corpus#ClientOptionalDefaults @httpRequestTests([
    {
        id: "AwsQueryClientOptionalDefaultsNotPopulated"
        tags: ["client-optional-default"]
        documentation: "Client does not populate defaults for @clientOptional members"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ClientOptionalDefaults&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        appliesTo: "client"
        params: {}
    }
])

apply smithy.protocoltests.corpus#DefaultTimestamps @httpRequestTests([
    {
        id: "AwsQueryDefaultTimestampsOmitsDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize top-level input defaults, so nothing is serialized"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultTimestamps&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        appliesTo: "client"
        params: {}
    }
    {
        id: "AwsQueryDefaultTimestampsSerializeNonDefaults"
        tags: ["explicit-over-default"]
        documentation: "Serializes timestamp members when explicitly set to non-default values"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultTimestamps&Version=2020-01-08&defaultTimestamp=2021-01-01T12%3A34%3A56Z&zeroTimestamp=2021-03-04T05%3A06%3A07Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { defaultTimestamp: #timestamp "2021-01-01T12:34:56Z", zeroTimestamp: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "AwsQueryDefaultTimestampsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes timestamp members explicitly set to their default values, including the zero timestamp"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=DefaultTimestamps&Version=2020-01-08&defaultTimestamp=2021-01-01T11%3A54%3A56Z&zeroTimestamp=1970-01-01T00%3A00%3A00Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { defaultTimestamp: #timestamp "2021-01-01T11:54:56Z", zeroTimestamp: 0 }
    }
])

apply smithy.protocoltests.corpus#DefaultTimestamps @httpResponseTests([
    {
        id: "AwsQueryDefaultTimestampsPopulatesDefaultsOnDeserialize"
        documentation: """
            Client fills default timestamp values when members are absent in response"""
        protocol: awsQuery
        code: 200
        body: """
            <DefaultTimestampsResponse xmlns="https://example.com/">
                <DefaultTimestampsResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </DefaultTimestampsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: { defaultTimestamp: #timestamp "2021-01-01T11:54:56Z", zeroTimestamp: 0 }
    }
])

apply smithy.protocoltests.corpus#DefaultCollections @httpResponseTests([
    {
        id: "AwsQueryDefaultCollectionsPopulatesEmptyDefaultsOnDeserialize"
        documentation: """
            Client fills the empty list and map defaults when the members are absent in response"""
        protocol: awsQuery
        code: 200
        body: """
            <DefaultCollectionsResponse xmlns="https://example.com/">
                <DefaultCollectionsResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </DefaultCollectionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
    {
        id: "AwsQueryDefaultCollectionsDeserializeNonEmpty"
        tags: ["explicit-over-default"]
        documentation: "Deserializes non-empty list and map"
        protocol: awsQuery
        code: 200
        body: """
            <DefaultCollectionsResponse xmlns="https://example.com/">
                <DefaultCollectionsResult>
                    <defaultList>
                        <member>a</member>
                        <member>b</member>
                    </defaultList>
                    <defaultMap>
                        <entry>
                            <key>key1</key>
                            <value>value1</value>
                        </entry>
                        <entry>
                            <key>key2</key>
                            <value>value2</value>
                        </entry>
                    </defaultMap>
                </DefaultCollectionsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </DefaultCollectionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            defaultList: ["a", "b"]
            defaultMap: { key1: "value1", key2: "value2" }
        }
    }
    {
        id: "AwsQueryDefaultCollectionsDeserializeExplicitEmpty"
        tags: ["explicit-over-default"]
        documentation: """
            Deserializes an explicitly empty list and map present in the response, which is not the same as the members being absent"""
        protocol: awsQuery
        code: 200
        body: """
            <DefaultCollectionsResponse xmlns="https://example.com/">
                <DefaultCollectionsResult>
                    <defaultList/>
                    <defaultMap/>
                </DefaultCollectionsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </DefaultCollectionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
])

apply smithy.protocoltests.corpus#ClientOptionalDefaults @httpResponseTests([
    {
        id: "AwsQueryClientOptionalDefaultsNotPopulatedOnDeserialize"
        tags: ["client-optional-default"]
        documentation: """
            Client does not populate defaults for @clientOptional members that are absent in response"""
        protocol: awsQuery
        code: 200
        body: """
            <ClientOptionalDefaultsResponse xmlns="https://example.com/">
                <ClientOptionalDefaultsResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ClientOptionalDefaultsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {}
    }
])
