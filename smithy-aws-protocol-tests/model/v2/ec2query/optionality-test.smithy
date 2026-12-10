$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#DefaultScalars @httpRequestTests([
    {
        id: "Ec2QueryDefaultScalarsOmitsDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize top-level input defaults. The members are
            absent from params, so nothing is serialized: an explicitly provided
            value is always sent, even when it equals the default, so this case
            asserts the client does not fill them in on the caller's behalf."""
        protocol: ec2Query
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
        id: "Ec2QueryDefaultScalarsSerializeNonDefaults"
        tags: ["explicit-over-default"]
        documentation: "Serializes members when explicitly set to non-default values"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=DefaultScalars&Version=2020-01-08&DefaultBoolean=false&DefaultByte=5&DefaultShort=10&DefaultInteger=42&DefaultLong=100&DefaultFloat=1.5&DefaultDouble=2.5&DefaultString=custom&DefaultBlob=aGVsbG8%3D&DefaultEnum=Bar&DefaultIntEnum=2&ZeroBoolean=true&ZeroByte=1&ZeroShort=1&ZeroInteger=1&ZeroLong=1&ZeroFloat=3.25&ZeroDouble=4.75&EmptyString=not%20empty&EmptyBlob=YWJj"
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
        id: "Ec2QueryDefaultScalarsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes members that are explicitly set to their default value.
            An explicitly provided value is always sent, even when it equals the
            default, including the zero values"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=DefaultScalars&Version=2020-01-08&DefaultBoolean=true&DefaultByte=7&DefaultShort=8&DefaultInteger=9&DefaultLong=10&DefaultFloat=1.25&DefaultDouble=2.25&DefaultString=default&DefaultBlob=ZGVmYXVsdA%3D%3D&DefaultEnum=Foo&DefaultIntEnum=1&ZeroBoolean=false&ZeroByte=0&ZeroShort=0&ZeroInteger=0&ZeroLong=0&ZeroFloat=0&ZeroDouble=0&EmptyString=&EmptyBlob="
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
        id: "Ec2QueryDefaultScalarsPopulatesDefaultsOnDeserialize"
        documentation: "Client fills default values when members are absent in response"
        protocol: ec2Query
        code: 200
        body: "<DefaultScalarsResponse xmlns=\"https://example.com/\"/>"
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
        id: "Ec2QueryDefaultCollectionsOmitsEmptyDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize the top-level empty list/map defaults. The
            members are absent from params rather than explicitly set to [] and
            {}, which would have to be serialized."""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=DefaultCollections&Version=2020-01-08"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        appliesTo: "client"
        params: {}
    }
])

apply smithy.protocoltests.corpus#NestedDefaults @httpResponseTests([
    {
        id: "Ec2QueryNestedDefaultsDeserializePopulatesDefaults"
        documentation: "Client fills defaults for absent nested fields"
        protocol: ec2Query
        code: 200
        body: """
            <NestedDefaultsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#RequiredMembers @httpResponseTests([
    {
        id: "Ec2QueryRequiredMembersDeserializeZeroValues"
        tags: ["error-correction"]
        documentation: "Client fills zero-values for required fields without defaults when server omits them"
        protocol: ec2Query
        code: 200
        body: "<RequiredMembersResponse xmlns=\"https://example.com/\"/>"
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
        id: "Ec2QueryRequiredMembersDeserializeDefaults"
        tags: ["error-correction"]
        documentation: "Client fills defaults for required fields with @default when server omits them"
        protocol: ec2Query
        code: 200
        body: """
            <RequiredMembersResponse xmlns="https://example.com/">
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
        id: "Ec2QueryClientOptionalDefaultsNotPopulated"
        tags: ["client-optional-default"]
        documentation: "Client does not populate defaults for @clientOptional members"
        protocol: ec2Query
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
        id: "Ec2QueryDefaultTimestampsOmitsDefaults"
        tags: ["top-level-default-omission"]
        documentation: """
            Client does not synthesize top-level input defaults, so nothing is serialized"""
        protocol: ec2Query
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
        id: "Ec2QueryDefaultTimestampsSerializeNonDefaults"
        tags: ["explicit-over-default"]
        documentation: "Serializes timestamp members when explicitly set to non-default values"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=DefaultTimestamps&Version=2020-01-08&DefaultTimestamp=2021-01-01T12%3A34%3A56Z&ZeroTimestamp=2021-03-04T05%3A06%3A07Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { defaultTimestamp: #timestamp "2021-01-01T12:34:56Z", zeroTimestamp: #timestamp "2021-03-04T05:06:07Z" }
    }
    {
        id: "Ec2QueryDefaultTimestampsSerializeExplicitDefaults"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes timestamp members explicitly set to their default values, including the zero timestamp"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=DefaultTimestamps&Version=2020-01-08&DefaultTimestamp=2021-01-01T11%3A54%3A56Z&ZeroTimestamp=1970-01-01T00%3A00%3A00Z"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { defaultTimestamp: #timestamp "2021-01-01T11:54:56Z", zeroTimestamp: 0 }
    }
])

apply smithy.protocoltests.corpus#DefaultTimestamps @httpResponseTests([
    {
        id: "Ec2QueryDefaultTimestampsPopulatesDefaultsOnDeserialize"
        documentation: """
            Client fills default timestamp values when members are absent in response"""
        protocol: ec2Query
        code: 200
        body: "<DefaultTimestampsResponse xmlns=\"https://example.com/\"/>"
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: { defaultTimestamp: #timestamp "2021-01-01T11:54:56Z", zeroTimestamp: 0 }
    }
])

apply smithy.protocoltests.corpus#DefaultCollections @httpResponseTests([
    {
        id: "Ec2QueryDefaultCollectionsPopulatesEmptyDefaultsOnDeserialize"
        documentation: """
            Client fills the empty list and map defaults when the members are absent in response"""
        protocol: ec2Query
        code: 200
        body: "<DefaultCollectionsResponse xmlns=\"https://example.com/\"/>"
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {
            defaultList: []
            defaultMap: {}
        }
    }
    {
        id: "Ec2QueryDefaultCollectionsDeserializeNonEmpty"
        tags: ["explicit-over-default"]
        documentation: "Deserializes non-empty list and map"
        protocol: ec2Query
        code: 200
        body: """
            <DefaultCollectionsResponse xmlns="https://example.com/">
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
        id: "Ec2QueryDefaultCollectionsDeserializeExplicitEmpty"
        tags: ["explicit-over-default"]
        documentation: """
            Deserializes an explicitly empty list and map present in the response, which is not the same as the members being absent"""
        protocol: ec2Query
        code: 200
        body: """
            <DefaultCollectionsResponse xmlns="https://example.com/">
                <defaultList/>
                <defaultMap/>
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
        id: "Ec2QueryClientOptionalDefaultsNotPopulatedOnDeserialize"
        tags: ["client-optional-default"]
        documentation: """
            Client does not populate defaults for @clientOptional members that are absent in response"""
        protocol: ec2Query
        code: 200
        body: "<ClientOptionalDefaultsResponse xmlns=\"https://example.com/\"/>"
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        appliesTo: "client"
        params: {}
    }
])

apply smithy.protocoltests.corpus#NestedDefaults @httpRequestTests([
    {
        id: "Ec2QueryNestedDefaultsSerialize"
        documentation: """
            Serializes nested structs with defaults populated. The optional map member
            is left unset because ec2Query has no request encoding for maps"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=NestedDefaults&Version=2020-01-08&TopLevel.Nested.Greeting=hello&TopLevel.Nested.Count=0&TopLevel.Nested.Inner.Farewell=goodbye&TopLevel.NestedList.1.Greeting=hi&TopLevel.NestedList.1.Count=5&TopLevel.NestedList.1.Inner.Farewell=bye&TopLevel.NestedList.2.Greeting=yo&TopLevel.NestedList.2.Count=6&TopLevel.NestedList.2.Inner.Farewell=later"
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
            }
        }
    }
])

apply smithy.protocoltests.corpus#DefaultCollections @httpRequestTests([
    {
        id: "Ec2QueryDefaultCollectionsSerializeNonEmpty"
        tags: ["explicit-over-default"]
        documentation: """
            Serializes a non-empty list. The map member is left unset because ec2Query
            has no request encoding for maps"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=DefaultCollections&Version=2020-01-08&DefaultList.1=a&DefaultList.2=b"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            defaultList: ["a", "b"]
        }
    }
])
