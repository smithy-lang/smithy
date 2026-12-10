$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#awsQuery
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#FlattenedListOfScalars @httpRequestTests([
    {
        id: "AwsQueryFlattenedListOfScalarsSerialize"
        documentation: "Serializes flattened lists of each scalar type"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfScalars&Version=2020-01-08&booleans.1=true&booleans.2=false&bytes.1=5&bytes.2=6&shorts.1=256&shorts.2=257&integers.1=1&integers.2=2&longs.1=999999999999&longs.2=999999999998&floats.1=1.5&floats.2=2.5&doubles.1=3.5&doubles.2=4.5&strings.1=foo&strings.2=bar&blobs.1=Zm9v&blobs.2=YmFy&timestamps.1=2021-01-01T11%3A54%3A56Z&timestamps.2=2021-01-02T11%3A54%3A56Z&enums.1=Foo&enums.2=Bar&intEnums.1=1&intEnums.2=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: [true, false]
            bytes: [5, 6]
            shorts: [256, 257]
            integers: [1, 2]
            longs: [999999999999, 999999999998]
            floats: [1.5, 2.5]
            doubles: [3.5, 4.5]
            strings: ["foo", "bar"]
            blobs: ["foo", "bar"]
            timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
            enums: ["Foo", "Bar"]
            intEnums: [1, 2]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfScalars @httpResponseTests([
    {
        id: "AwsQueryFlattenedListOfScalarsDeserialize"
        documentation: "Deserializes flattened lists of each scalar type"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedListOfScalarsResponse xmlns="https://example.com/">
                <FlattenedListOfScalarsResult>
                    <booleans>true</booleans>
                    <booleans>false</booleans>
                    <bytes>5</bytes>
                    <bytes>6</bytes>
                    <shorts>256</shorts>
                    <shorts>257</shorts>
                    <integers>1</integers>
                    <integers>2</integers>
                    <longs>999999999999</longs>
                    <longs>999999999998</longs>
                    <floats>1.5</floats>
                    <floats>2.5</floats>
                    <doubles>3.5</doubles>
                    <doubles>4.5</doubles>
                    <strings>foo</strings>
                    <strings>bar</strings>
                    <blobs>Zm9v</blobs>
                    <blobs>YmFy</blobs>
                    <timestamps>2021-01-01T11:54:56Z</timestamps>
                    <timestamps>2021-01-02T11:54:56Z</timestamps>
                    <enums>Foo</enums>
                    <enums>Bar</enums>
                    <intEnums>1</intEnums>
                    <intEnums>2</intEnums>
                </FlattenedListOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedListOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: [true, false]
            bytes: [5, 6]
            shorts: [256, 257]
            integers: [1, 2]
            longs: [999999999999, 999999999998]
            floats: [1.5, 2.5]
            doubles: [3.5, 4.5]
            strings: ["foo", "bar"]
            blobs: ["foo", "bar"]
            timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
            enums: ["Foo", "Bar"]
            intEnums: [1, 2]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfStructs @httpRequestTests([
    {
        id: "AwsQueryFlattenedListOfStructsSerialize"
        documentation: "Serializes a flattened list of structures"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfStructs&Version=2020-01-08&values.1.stringMember=foo&values.1.integerMember=1&values.1.booleanMember=true&values.2.stringMember=bar&values.2.integerMember=2&values.2.booleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfStructs @httpResponseTests([
    {
        id: "AwsQueryFlattenedListOfStructsDeserialize"
        documentation: "Deserializes a flattened list of structures"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedListOfStructsResponse xmlns="https://example.com/">
                <FlattenedListOfStructsResult>
                    <values>
                        <stringMember>foo</stringMember>
                        <integerMember>1</integerMember>
                        <booleanMember>true</booleanMember>
                    </values>
                    <values>
                        <stringMember>bar</stringMember>
                        <integerMember>2</integerMember>
                        <booleanMember>false</booleanMember>
                    </values>
                </FlattenedListOfStructsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedListOfStructsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfLists @httpRequestTests([
    {
        id: "AwsQueryFlattenedListOfListsSerialize"
        documentation: "Serializes flattened lists of lists for each leaf type"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfLists&Version=2020-01-08&booleans.1.member.1=true&booleans.1.member.2=false&booleans.2.member.1=false&booleans.2.member.2=true&integers.1.member.1=1&integers.1.member.2=2&integers.2.member.1=2&integers.2.member.2=1&strings.1.member.1=foo&strings.1.member.2=bar&strings.2.member.1=bar&strings.2.member.2=foo&blobs.1.member.1=Zm9v&blobs.1.member.2=YmFy&blobs.2.member.1=YmFy&blobs.2.member.2=Zm9v&timestamps.1.member.1=2021-01-01T11%3A54%3A56Z&timestamps.1.member.2=2021-01-02T11%3A54%3A56Z&timestamps.2.member.1=2021-01-02T11%3A54%3A56Z&timestamps.2.member.2=2021-01-01T11%3A54%3A56Z&enums.1.member.1=Foo&enums.1.member.2=Bar&enums.2.member.1=Bar&enums.2.member.2=Foo&intEnums.1.member.1=1&intEnums.1.member.2=2&intEnums.2.member.1=2&intEnums.2.member.2=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: [
                [true, false]
                [false, true]
            ]
            integers: [
                [1, 2]
                [2, 1]
            ]
            strings: [
                ["foo", "bar"]
                ["bar", "foo"]
            ]
            blobs: [
                ["foo", "bar"]
                ["bar", "foo"]
            ]
            timestamps: [
                [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                [#timestamp "2021-01-02T11:54:56Z", #timestamp "2021-01-01T11:54:56Z"]
            ]
            enums: [
                ["Foo", "Bar"]
                ["Bar", "Foo"]
            ]
            intEnums: [
                [1, 2]
                [2, 1]
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfLists @httpResponseTests([
    {
        id: "AwsQueryFlattenedListOfListsDeserialize"
        documentation: "Deserializes flattened lists of lists for each leaf type"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedListOfListsResponse xmlns="https://example.com/">
                <FlattenedListOfListsResult>
                    <booleans>
                        <member>true</member>
                        <member>false</member>
                    </booleans>
                    <booleans>
                        <member>false</member>
                        <member>true</member>
                    </booleans>
                    <integers>
                        <member>1</member>
                        <member>2</member>
                    </integers>
                    <integers>
                        <member>2</member>
                        <member>1</member>
                    </integers>
                    <strings>
                        <member>foo</member>
                        <member>bar</member>
                    </strings>
                    <strings>
                        <member>bar</member>
                        <member>foo</member>
                    </strings>
                    <blobs>
                        <member>Zm9v</member>
                        <member>YmFy</member>
                    </blobs>
                    <blobs>
                        <member>YmFy</member>
                        <member>Zm9v</member>
                    </blobs>
                    <timestamps>
                        <member>2021-01-01T11:54:56Z</member>
                        <member>2021-01-02T11:54:56Z</member>
                    </timestamps>
                    <timestamps>
                        <member>2021-01-02T11:54:56Z</member>
                        <member>2021-01-01T11:54:56Z</member>
                    </timestamps>
                    <enums>
                        <member>Foo</member>
                        <member>Bar</member>
                    </enums>
                    <enums>
                        <member>Bar</member>
                        <member>Foo</member>
                    </enums>
                    <intEnums>
                        <member>1</member>
                        <member>2</member>
                    </intEnums>
                    <intEnums>
                        <member>2</member>
                        <member>1</member>
                    </intEnums>
                </FlattenedListOfListsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedListOfListsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: [
                [true, false]
                [false, true]
            ]
            integers: [
                [1, 2]
                [2, 1]
            ]
            strings: [
                ["foo", "bar"]
                ["bar", "foo"]
            ]
            blobs: [
                ["foo", "bar"]
                ["bar", "foo"]
            ]
            timestamps: [
                [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                [#timestamp "2021-01-02T11:54:56Z", #timestamp "2021-01-01T11:54:56Z"]
            ]
            enums: [
                ["Foo", "Bar"]
                ["Bar", "Foo"]
            ]
            intEnums: [
                [1, 2]
                [2, 1]
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfMaps @httpRequestTests([
    {
        id: "AwsQueryFlattenedListOfMapsSerialize"
        documentation: "Serializes flattened lists of maps for each leaf type"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfMaps&Version=2020-01-08&booleans.1.entry.1.key=a&booleans.1.entry.1.value=true&booleans.1.entry.2.key=b&booleans.1.entry.2.value=false&booleans.2.entry.1.key=c&booleans.2.entry.1.value=false&booleans.2.entry.2.key=d&booleans.2.entry.2.value=true&integers.1.entry.1.key=a&integers.1.entry.1.value=1&integers.1.entry.2.key=b&integers.1.entry.2.value=2&integers.2.entry.1.key=c&integers.2.entry.1.value=2&integers.2.entry.2.key=d&integers.2.entry.2.value=1&strings.1.entry.1.key=a&strings.1.entry.1.value=foo&strings.1.entry.2.key=b&strings.1.entry.2.value=bar&strings.2.entry.1.key=c&strings.2.entry.1.value=bar&strings.2.entry.2.key=d&strings.2.entry.2.value=foo&blobs.1.entry.1.key=a&blobs.1.entry.1.value=Zm9v&blobs.1.entry.2.key=b&blobs.1.entry.2.value=YmFy&blobs.2.entry.1.key=c&blobs.2.entry.1.value=YmFy&blobs.2.entry.2.key=d&blobs.2.entry.2.value=Zm9v&timestamps.1.entry.1.key=a&timestamps.1.entry.1.value=2021-01-01T11%3A54%3A56Z&timestamps.1.entry.2.key=b&timestamps.1.entry.2.value=2021-01-02T11%3A54%3A56Z&timestamps.2.entry.1.key=c&timestamps.2.entry.1.value=2021-01-02T11%3A54%3A56Z&timestamps.2.entry.2.key=d&timestamps.2.entry.2.value=2021-01-01T11%3A54%3A56Z&enums.1.entry.1.key=a&enums.1.entry.1.value=Foo&enums.1.entry.2.key=b&enums.1.entry.2.value=Bar&enums.2.entry.1.key=c&enums.2.entry.1.value=Bar&enums.2.entry.2.key=d&enums.2.entry.2.value=Foo&intEnums.1.entry.1.key=a&intEnums.1.entry.1.value=1&intEnums.1.entry.2.key=b&intEnums.1.entry.2.value=2&intEnums.2.entry.1.key=c&intEnums.2.entry.1.value=2&intEnums.2.entry.2.key=d&intEnums.2.entry.2.value=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: [
                {
                    a: true
                    b: false
                }
                {
                    c: false
                    d: true
                }
            ]
            integers: [
                {
                    a: 1
                    b: 2
                }
                {
                    c: 2
                    d: 1
                }
            ]
            strings: [
                {
                    a: "foo"
                    b: "bar"
                }
                {
                    c: "bar"
                    d: "foo"
                }
            ]
            blobs: [
                {
                    a: "foo"
                    b: "bar"
                }
                {
                    c: "bar"
                    d: "foo"
                }
            ]
            timestamps: [
                {
                    a: #timestamp "2021-01-01T11:54:56Z"
                    b: #timestamp "2021-01-02T11:54:56Z"
                }
                {
                    c: #timestamp "2021-01-02T11:54:56Z"
                    d: #timestamp "2021-01-01T11:54:56Z"
                }
            ]
            enums: [
                {
                    a: "Foo"
                    b: "Bar"
                }
                {
                    c: "Bar"
                    d: "Foo"
                }
            ]
            intEnums: [
                {
                    a: 1
                    b: 2
                }
                {
                    c: 2
                    d: 1
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfMaps @httpResponseTests([
    {
        id: "AwsQueryFlattenedListOfMapsDeserialize"
        documentation: "Deserializes flattened lists of maps for each leaf type"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedListOfMapsResponse xmlns="https://example.com/">
                <FlattenedListOfMapsResult>
                    <booleans>
                        <entry>
                            <key>a</key>
                            <value>true</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>false</value>
                        </entry>
                    </booleans>
                    <booleans>
                        <entry>
                            <key>c</key>
                            <value>false</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>true</value>
                        </entry>
                    </booleans>
                    <integers>
                        <entry>
                            <key>a</key>
                            <value>1</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>2</value>
                        </entry>
                    </integers>
                    <integers>
                        <entry>
                            <key>c</key>
                            <value>2</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>1</value>
                        </entry>
                    </integers>
                    <strings>
                        <entry>
                            <key>a</key>
                            <value>foo</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>bar</value>
                        </entry>
                    </strings>
                    <strings>
                        <entry>
                            <key>c</key>
                            <value>bar</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>foo</value>
                        </entry>
                    </strings>
                    <blobs>
                        <entry>
                            <key>a</key>
                            <value>Zm9v</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>YmFy</value>
                        </entry>
                    </blobs>
                    <blobs>
                        <entry>
                            <key>c</key>
                            <value>YmFy</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>Zm9v</value>
                        </entry>
                    </blobs>
                    <timestamps>
                        <entry>
                            <key>a</key>
                            <value>2021-01-01T11:54:56Z</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>2021-01-02T11:54:56Z</value>
                        </entry>
                    </timestamps>
                    <timestamps>
                        <entry>
                            <key>c</key>
                            <value>2021-01-02T11:54:56Z</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>2021-01-01T11:54:56Z</value>
                        </entry>
                    </timestamps>
                    <enums>
                        <entry>
                            <key>a</key>
                            <value>Foo</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>Bar</value>
                        </entry>
                    </enums>
                    <enums>
                        <entry>
                            <key>c</key>
                            <value>Bar</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>Foo</value>
                        </entry>
                    </enums>
                    <intEnums>
                        <entry>
                            <key>a</key>
                            <value>1</value>
                        </entry>
                        <entry>
                            <key>b</key>
                            <value>2</value>
                        </entry>
                    </intEnums>
                    <intEnums>
                        <entry>
                            <key>c</key>
                            <value>2</value>
                        </entry>
                        <entry>
                            <key>d</key>
                            <value>1</value>
                        </entry>
                    </intEnums>
                </FlattenedListOfMapsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedListOfMapsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: [
                {
                    a: true
                    b: false
                }
                {
                    c: false
                    d: true
                }
            ]
            integers: [
                {
                    a: 1
                    b: 2
                }
                {
                    c: 2
                    d: 1
                }
            ]
            strings: [
                {
                    a: "foo"
                    b: "bar"
                }
                {
                    c: "bar"
                    d: "foo"
                }
            ]
            blobs: [
                {
                    a: "foo"
                    b: "bar"
                }
                {
                    c: "bar"
                    d: "foo"
                }
            ]
            timestamps: [
                {
                    a: #timestamp "2021-01-01T11:54:56Z"
                    b: #timestamp "2021-01-02T11:54:56Z"
                }
                {
                    c: #timestamp "2021-01-02T11:54:56Z"
                    d: #timestamp "2021-01-01T11:54:56Z"
                }
            ]
            enums: [
                {
                    a: "Foo"
                    b: "Bar"
                }
                {
                    c: "Bar"
                    d: "Foo"
                }
            ]
            intEnums: [
                {
                    a: 1
                    b: 2
                }
                {
                    c: 2
                    d: 1
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfUnions @httpRequestTests([
    {
        id: "AwsQueryFlattenedListOfUnionsSerialize"
        documentation: "Serializes a flattened list of unions with different variants"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfUnions&Version=2020-01-08&values.1.stringValue=foo&values.2.integerValue=42&values.3.booleanValue=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: [
                {
                    stringValue: "foo"
                }
                {
                    integerValue: 42
                }
                {
                    booleanValue: true
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedListOfUnions @httpResponseTests([
    {
        id: "AwsQueryFlattenedListOfUnionsDeserialize"
        documentation: "Deserializes a flattened list of unions with different variants"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedListOfUnionsResponse xmlns="https://example.com/">
                <FlattenedListOfUnionsResult>
                    <values>
                        <stringValue>foo</stringValue>
                    </values>
                    <values>
                        <integerValue>42</integerValue>
                    </values>
                    <values>
                        <booleanValue>true</booleanValue>
                    </values>
                </FlattenedListOfUnionsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedListOfUnionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: [
                {
                    stringValue: "foo"
                }
                {
                    integerValue: 42
                }
                {
                    booleanValue: true
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfScalars @httpRequestTests([
    {
        id: "AwsQueryFlattenedMapOfScalarsSerialize"
        documentation: "Serializes flattened maps of each scalar type"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedMapOfScalars&Version=2020-01-08&booleans.1.key=a&booleans.1.value=true&booleans.2.key=b&booleans.2.value=false&bytes.1.key=a&bytes.1.value=5&bytes.2.key=b&bytes.2.value=6&shorts.1.key=a&shorts.1.value=256&shorts.2.key=b&shorts.2.value=257&integers.1.key=a&integers.1.value=1&integers.2.key=b&integers.2.value=2&longs.1.key=a&longs.1.value=999999999999&longs.2.key=b&longs.2.value=999999999998&floats.1.key=a&floats.1.value=1.5&floats.2.key=b&floats.2.value=2.5&doubles.1.key=a&doubles.1.value=3.5&doubles.2.key=b&doubles.2.value=4.5&strings.1.key=a&strings.1.value=foo&strings.2.key=b&strings.2.value=bar&blobs.1.key=a&blobs.1.value=Zm9v&blobs.2.key=b&blobs.2.value=YmFy&timestamps.1.key=a&timestamps.1.value=2021-01-01T11%3A54%3A56Z&timestamps.2.key=b&timestamps.2.value=2021-01-02T11%3A54%3A56Z&enums.1.key=a&enums.1.value=Foo&enums.2.key=b&enums.2.value=Bar&intEnums.1.key=a&intEnums.1.value=1&intEnums.2.key=b&intEnums.2.value=2"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: { a: true, b: false }
            bytes: { a: 5, b: 6 }
            shorts: { a: 256, b: 257 }
            integers: { a: 1, b: 2 }
            longs: { a: 999999999999, b: 999999999998 }
            floats: { a: 1.5, b: 2.5 }
            doubles: { a: 3.5, b: 4.5 }
            strings: { a: "foo", b: "bar" }
            blobs: { a: "foo", b: "bar" }
            timestamps: { a: #timestamp "2021-01-01T11:54:56Z", b: #timestamp "2021-01-02T11:54:56Z" }
            enums: { a: "Foo", b: "Bar" }
            intEnums: { a: 1, b: 2 }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfScalars @httpResponseTests([
    {
        id: "AwsQueryFlattenedMapOfScalarsDeserialize"
        documentation: "Deserializes flattened maps of each scalar type"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedMapOfScalarsResponse xmlns="https://example.com/">
                <FlattenedMapOfScalarsResult>
                    <booleans>
                        <key>a</key>
                        <value>true</value>
                    </booleans>
                    <booleans>
                        <key>b</key>
                        <value>false</value>
                    </booleans>
                    <bytes>
                        <key>a</key>
                        <value>5</value>
                    </bytes>
                    <bytes>
                        <key>b</key>
                        <value>6</value>
                    </bytes>
                    <shorts>
                        <key>a</key>
                        <value>256</value>
                    </shorts>
                    <shorts>
                        <key>b</key>
                        <value>257</value>
                    </shorts>
                    <integers>
                        <key>a</key>
                        <value>1</value>
                    </integers>
                    <integers>
                        <key>b</key>
                        <value>2</value>
                    </integers>
                    <longs>
                        <key>a</key>
                        <value>999999999999</value>
                    </longs>
                    <longs>
                        <key>b</key>
                        <value>999999999998</value>
                    </longs>
                    <floats>
                        <key>a</key>
                        <value>1.5</value>
                    </floats>
                    <floats>
                        <key>b</key>
                        <value>2.5</value>
                    </floats>
                    <doubles>
                        <key>a</key>
                        <value>3.5</value>
                    </doubles>
                    <doubles>
                        <key>b</key>
                        <value>4.5</value>
                    </doubles>
                    <strings>
                        <key>a</key>
                        <value>foo</value>
                    </strings>
                    <strings>
                        <key>b</key>
                        <value>bar</value>
                    </strings>
                    <blobs>
                        <key>a</key>
                        <value>Zm9v</value>
                    </blobs>
                    <blobs>
                        <key>b</key>
                        <value>YmFy</value>
                    </blobs>
                    <timestamps>
                        <key>a</key>
                        <value>2021-01-01T11:54:56Z</value>
                    </timestamps>
                    <timestamps>
                        <key>b</key>
                        <value>2021-01-02T11:54:56Z</value>
                    </timestamps>
                    <enums>
                        <key>a</key>
                        <value>Foo</value>
                    </enums>
                    <enums>
                        <key>b</key>
                        <value>Bar</value>
                    </enums>
                    <intEnums>
                        <key>a</key>
                        <value>1</value>
                    </intEnums>
                    <intEnums>
                        <key>b</key>
                        <value>2</value>
                    </intEnums>
                </FlattenedMapOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedMapOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: { a: true, b: false }
            bytes: { a: 5, b: 6 }
            shorts: { a: 256, b: 257 }
            integers: { a: 1, b: 2 }
            longs: { a: 999999999999, b: 999999999998 }
            floats: { a: 1.5, b: 2.5 }
            doubles: { a: 3.5, b: 4.5 }
            strings: { a: "foo", b: "bar" }
            blobs: { a: "foo", b: "bar" }
            timestamps: { a: #timestamp "2021-01-01T11:54:56Z", b: #timestamp "2021-01-02T11:54:56Z" }
            enums: { a: "Foo", b: "Bar" }
            intEnums: { a: 1, b: 2 }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfStructs @httpRequestTests([
    {
        id: "AwsQueryFlattenedMapOfStructsSerialize"
        documentation: "Serializes a flattened map of structures"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedMapOfStructs&Version=2020-01-08&values.1.key=a&values.1.value.stringMember=foo&values.1.value.integerMember=1&values.1.value.booleanMember=true&values.2.key=b&values.2.value.stringMember=bar&values.2.value.integerMember=2&values.2.value.booleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: {
                a: { stringMember: "foo", integerMember: 1, booleanMember: true }
                b: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfStructs @httpResponseTests([
    {
        id: "AwsQueryFlattenedMapOfStructsDeserialize"
        documentation: "Deserializes a flattened map of structures"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedMapOfStructsResponse xmlns="https://example.com/">
                <FlattenedMapOfStructsResult>
                    <values>
                        <key>a</key>
                        <value>
                            <stringMember>foo</stringMember>
                            <integerMember>1</integerMember>
                            <booleanMember>true</booleanMember>
                        </value>
                    </values>
                    <values>
                        <key>b</key>
                        <value>
                            <stringMember>bar</stringMember>
                            <integerMember>2</integerMember>
                            <booleanMember>false</booleanMember>
                        </value>
                    </values>
                </FlattenedMapOfStructsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedMapOfStructsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: {
                a: { stringMember: "foo", integerMember: 1, booleanMember: true }
                b: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfMaps @httpRequestTests([
    {
        id: "AwsQueryFlattenedMapOfMapsSerialize"
        documentation: "Serializes flattened maps of maps for each leaf type"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedMapOfMaps&Version=2020-01-08&booleans.1.key=a&booleans.1.value.entry.1.key=x&booleans.1.value.entry.1.value=true&booleans.1.value.entry.2.key=y&booleans.1.value.entry.2.value=false&booleans.2.key=b&booleans.2.value.entry.1.key=x&booleans.2.value.entry.1.value=false&booleans.2.value.entry.2.key=y&booleans.2.value.entry.2.value=true&integers.1.key=a&integers.1.value.entry.1.key=x&integers.1.value.entry.1.value=1&integers.1.value.entry.2.key=y&integers.1.value.entry.2.value=2&integers.2.key=b&integers.2.value.entry.1.key=x&integers.2.value.entry.1.value=2&integers.2.value.entry.2.key=y&integers.2.value.entry.2.value=1&strings.1.key=a&strings.1.value.entry.1.key=x&strings.1.value.entry.1.value=foo&strings.1.value.entry.2.key=y&strings.1.value.entry.2.value=bar&strings.2.key=b&strings.2.value.entry.1.key=x&strings.2.value.entry.1.value=bar&strings.2.value.entry.2.key=y&strings.2.value.entry.2.value=foo&blobs.1.key=a&blobs.1.value.entry.1.key=x&blobs.1.value.entry.1.value=Zm9v&blobs.1.value.entry.2.key=y&blobs.1.value.entry.2.value=YmFy&blobs.2.key=b&blobs.2.value.entry.1.key=x&blobs.2.value.entry.1.value=YmFy&blobs.2.value.entry.2.key=y&blobs.2.value.entry.2.value=Zm9v&timestamps.1.key=a&timestamps.1.value.entry.1.key=x&timestamps.1.value.entry.1.value=2021-01-01T11%3A54%3A56Z&timestamps.1.value.entry.2.key=y&timestamps.1.value.entry.2.value=2021-01-02T11%3A54%3A56Z&timestamps.2.key=b&timestamps.2.value.entry.1.key=x&timestamps.2.value.entry.1.value=2021-01-02T11%3A54%3A56Z&timestamps.2.value.entry.2.key=y&timestamps.2.value.entry.2.value=2021-01-01T11%3A54%3A56Z&enums.1.key=a&enums.1.value.entry.1.key=x&enums.1.value.entry.1.value=Foo&enums.1.value.entry.2.key=y&enums.1.value.entry.2.value=Bar&enums.2.key=b&enums.2.value.entry.1.key=x&enums.2.value.entry.1.value=Bar&enums.2.value.entry.2.key=y&enums.2.value.entry.2.value=Foo&intEnums.1.key=a&intEnums.1.value.entry.1.key=x&intEnums.1.value.entry.1.value=1&intEnums.1.value.entry.2.key=y&intEnums.1.value.entry.2.value=2&intEnums.2.key=b&intEnums.2.value.entry.1.key=x&intEnums.2.value.entry.1.value=2&intEnums.2.value.entry.2.key=y&intEnums.2.value.entry.2.value=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: {
                a: { x: true, y: false }
                b: { x: false, y: true }
            }
            integers: {
                a: { x: 1, y: 2 }
                b: { x: 2, y: 1 }
            }
            strings: {
                a: { x: "foo", y: "bar" }
                b: { x: "bar", y: "foo" }
            }
            blobs: {
                a: { x: "foo", y: "bar" }
                b: { x: "bar", y: "foo" }
            }
            timestamps: {
                a: { x: #timestamp "2021-01-01T11:54:56Z", y: #timestamp "2021-01-02T11:54:56Z" }
                b: { x: #timestamp "2021-01-02T11:54:56Z", y: #timestamp "2021-01-01T11:54:56Z" }
            }
            enums: {
                a: { x: "Foo", y: "Bar" }
                b: { x: "Bar", y: "Foo" }
            }
            intEnums: {
                a: { x: 1, y: 2 }
                b: { x: 2, y: 1 }
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfMaps @httpResponseTests([
    {
        id: "AwsQueryFlattenedMapOfMapsDeserialize"
        documentation: "Deserializes flattened maps of maps for each leaf type"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedMapOfMapsResponse xmlns="https://example.com/">
                <FlattenedMapOfMapsResult>
                    <booleans>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>true</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>false</value>
                            </entry>
                        </value>
                    </booleans>
                    <booleans>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>false</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>true</value>
                            </entry>
                        </value>
                    </booleans>
                    <integers>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>1</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>2</value>
                            </entry>
                        </value>
                    </integers>
                    <integers>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>2</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>1</value>
                            </entry>
                        </value>
                    </integers>
                    <strings>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>foo</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>bar</value>
                            </entry>
                        </value>
                    </strings>
                    <strings>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>bar</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>foo</value>
                            </entry>
                        </value>
                    </strings>
                    <blobs>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>Zm9v</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>YmFy</value>
                            </entry>
                        </value>
                    </blobs>
                    <blobs>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>YmFy</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>Zm9v</value>
                            </entry>
                        </value>
                    </blobs>
                    <timestamps>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>2021-01-01T11:54:56Z</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>2021-01-02T11:54:56Z</value>
                            </entry>
                        </value>
                    </timestamps>
                    <timestamps>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>2021-01-02T11:54:56Z</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>2021-01-01T11:54:56Z</value>
                            </entry>
                        </value>
                    </timestamps>
                    <enums>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>Foo</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>Bar</value>
                            </entry>
                        </value>
                    </enums>
                    <enums>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>Bar</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>Foo</value>
                            </entry>
                        </value>
                    </enums>
                    <intEnums>
                        <key>a</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>1</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>2</value>
                            </entry>
                        </value>
                    </intEnums>
                    <intEnums>
                        <key>b</key>
                        <value>
                            <entry>
                                <key>x</key>
                                <value>2</value>
                            </entry>
                            <entry>
                                <key>y</key>
                                <value>1</value>
                            </entry>
                        </value>
                    </intEnums>
                </FlattenedMapOfMapsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedMapOfMapsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: {
                a: { x: true, y: false }
                b: { x: false, y: true }
            }
            integers: {
                a: { x: 1, y: 2 }
                b: { x: 2, y: 1 }
            }
            strings: {
                a: { x: "foo", y: "bar" }
                b: { x: "bar", y: "foo" }
            }
            blobs: {
                a: { x: "foo", y: "bar" }
                b: { x: "bar", y: "foo" }
            }
            timestamps: {
                a: { x: #timestamp "2021-01-01T11:54:56Z", y: #timestamp "2021-01-02T11:54:56Z" }
                b: { x: #timestamp "2021-01-02T11:54:56Z", y: #timestamp "2021-01-01T11:54:56Z" }
            }
            enums: {
                a: { x: "Foo", y: "Bar" }
                b: { x: "Bar", y: "Foo" }
            }
            intEnums: {
                a: { x: 1, y: 2 }
                b: { x: 2, y: 1 }
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfLists @httpRequestTests([
    {
        id: "AwsQueryFlattenedMapOfListsSerialize"
        documentation: "Serializes flattened maps of lists for each leaf type"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedMapOfLists&Version=2020-01-08&booleans.1.key=a&booleans.1.value.member.1=true&booleans.1.value.member.2=false&booleans.2.key=b&booleans.2.value.member.1=false&booleans.2.value.member.2=true&integers.1.key=a&integers.1.value.member.1=1&integers.1.value.member.2=2&integers.2.key=b&integers.2.value.member.1=2&integers.2.value.member.2=1&strings.1.key=a&strings.1.value.member.1=foo&strings.1.value.member.2=bar&strings.2.key=b&strings.2.value.member.1=bar&strings.2.value.member.2=foo&blobs.1.key=a&blobs.1.value.member.1=Zm9v&blobs.1.value.member.2=YmFy&blobs.2.key=b&blobs.2.value.member.1=YmFy&blobs.2.value.member.2=Zm9v&timestamps.1.key=a&timestamps.1.value.member.1=2021-01-01T11%3A54%3A56Z&timestamps.1.value.member.2=2021-01-02T11%3A54%3A56Z&timestamps.2.key=b&timestamps.2.value.member.1=2021-01-02T11%3A54%3A56Z&timestamps.2.value.member.2=2021-01-01T11%3A54%3A56Z&enums.1.key=a&enums.1.value.member.1=Foo&enums.1.value.member.2=Bar&enums.2.key=b&enums.2.value.member.1=Bar&enums.2.value.member.2=Foo&intEnums.1.key=a&intEnums.1.value.member.1=1&intEnums.1.value.member.2=2&intEnums.2.key=b&intEnums.2.value.member.1=2&intEnums.2.value.member.2=1"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            booleans: {
                a: [true, false]
                b: [false, true]
            }
            integers: {
                a: [1, 2]
                b: [2, 1]
            }
            strings: {
                a: ["foo", "bar"]
                b: ["bar", "foo"]
            }
            blobs: {
                a: ["foo", "bar"]
                b: ["bar", "foo"]
            }
            timestamps: {
                a: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                b: [#timestamp "2021-01-02T11:54:56Z", #timestamp "2021-01-01T11:54:56Z"]
            }
            enums: {
                a: ["Foo", "Bar"]
                b: ["Bar", "Foo"]
            }
            intEnums: {
                a: [1, 2]
                b: [2, 1]
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfLists @httpResponseTests([
    {
        id: "AwsQueryFlattenedMapOfListsDeserialize"
        documentation: "Deserializes flattened maps of lists for each leaf type"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedMapOfListsResponse xmlns="https://example.com/">
                <FlattenedMapOfListsResult>
                    <booleans>
                        <key>a</key>
                        <value>
                            <member>true</member>
                            <member>false</member>
                        </value>
                    </booleans>
                    <booleans>
                        <key>b</key>
                        <value>
                            <member>false</member>
                            <member>true</member>
                        </value>
                    </booleans>
                    <integers>
                        <key>a</key>
                        <value>
                            <member>1</member>
                            <member>2</member>
                        </value>
                    </integers>
                    <integers>
                        <key>b</key>
                        <value>
                            <member>2</member>
                            <member>1</member>
                        </value>
                    </integers>
                    <strings>
                        <key>a</key>
                        <value>
                            <member>foo</member>
                            <member>bar</member>
                        </value>
                    </strings>
                    <strings>
                        <key>b</key>
                        <value>
                            <member>bar</member>
                            <member>foo</member>
                        </value>
                    </strings>
                    <blobs>
                        <key>a</key>
                        <value>
                            <member>Zm9v</member>
                            <member>YmFy</member>
                        </value>
                    </blobs>
                    <blobs>
                        <key>b</key>
                        <value>
                            <member>YmFy</member>
                            <member>Zm9v</member>
                        </value>
                    </blobs>
                    <timestamps>
                        <key>a</key>
                        <value>
                            <member>2021-01-01T11:54:56Z</member>
                            <member>2021-01-02T11:54:56Z</member>
                        </value>
                    </timestamps>
                    <timestamps>
                        <key>b</key>
                        <value>
                            <member>2021-01-02T11:54:56Z</member>
                            <member>2021-01-01T11:54:56Z</member>
                        </value>
                    </timestamps>
                    <enums>
                        <key>a</key>
                        <value>
                            <member>Foo</member>
                            <member>Bar</member>
                        </value>
                    </enums>
                    <enums>
                        <key>b</key>
                        <value>
                            <member>Bar</member>
                            <member>Foo</member>
                        </value>
                    </enums>
                    <intEnums>
                        <key>a</key>
                        <value>
                            <member>1</member>
                            <member>2</member>
                        </value>
                    </intEnums>
                    <intEnums>
                        <key>b</key>
                        <value>
                            <member>2</member>
                            <member>1</member>
                        </value>
                    </intEnums>
                </FlattenedMapOfListsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedMapOfListsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: {
                a: [true, false]
                b: [false, true]
            }
            integers: {
                a: [1, 2]
                b: [2, 1]
            }
            strings: {
                a: ["foo", "bar"]
                b: ["bar", "foo"]
            }
            blobs: {
                a: ["foo", "bar"]
                b: ["bar", "foo"]
            }
            timestamps: {
                a: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                b: [#timestamp "2021-01-02T11:54:56Z", #timestamp "2021-01-01T11:54:56Z"]
            }
            enums: {
                a: ["Foo", "Bar"]
                b: ["Bar", "Foo"]
            }
            intEnums: {
                a: [1, 2]
                b: [2, 1]
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfUnions @httpRequestTests([
    {
        id: "AwsQueryFlattenedMapOfUnionsSerialize"
        documentation: "Serializes a flattened map of unions with different variants"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedMapOfUnions&Version=2020-01-08&values.1.key=a&values.1.value.stringValue=foo&values.2.key=b&values.2.value.integerValue=42&values.3.key=c&values.3.value.booleanValue=true"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            values: {
                a: { stringValue: "foo" }
                b: { integerValue: 42 }
                c: { booleanValue: true }
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedMapOfUnions @httpResponseTests([
    {
        id: "AwsQueryFlattenedMapOfUnionsDeserialize"
        documentation: "Deserializes a flattened map of unions with different variants"
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedMapOfUnionsResponse xmlns="https://example.com/">
                <FlattenedMapOfUnionsResult>
                    <values>
                        <key>a</key>
                        <value>
                            <stringValue>foo</stringValue>
                        </value>
                    </values>
                    <values>
                        <key>b</key>
                        <value>
                            <integerValue>42</integerValue>
                        </value>
                    </values>
                    <values>
                        <key>c</key>
                        <value>
                            <booleanValue>true</booleanValue>
                        </value>
                    </values>
                </FlattenedMapOfUnionsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedMapOfUnionsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            values: {
                a: { stringValue: "foo" }
                b: { integerValue: 42 }
                c: { booleanValue: true }
            }
        }
    }
])

apply smithy.protocoltests.corpus#XmlAttributeMembers @httpRequestTests([
    {
        id: "AwsQueryXmlAttributeMembersSerialize"
        documentation: """
            Serializes scalar members marked @xmlAttribute as ordinary keys, which the
            trait does not change"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlAttributeMembers&Version=2020-01-08&value.booleanAttribute=true&value.byteAttribute=5&value.shortAttribute=256&value.integerAttribute=1234&value.longAttribute=999999999999&value.floatAttribute=1.5&value.doubleAttribute=3.5&value.stringAttribute=foo&value.dateTimeAttribute=2021-01-01T11%3A54%3A56Z&value.epochSecondsAttribute=1609588496&value.httpDateAttribute=Sun%2C%2003%20Jan%202021%2011%3A54%3A56%20GMT&value.enumAttribute=Foo&value.intEnumAttribute=1&value.renamed-attribute=bar&value.stringMember=baz"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: {
                booleanAttribute: true
                byteAttribute: 5
                shortAttribute: 256
                integerAttribute: 1234
                longAttribute: 999999999999
                floatAttribute: 1.5
                doubleAttribute: 3.5
                stringAttribute: "foo"
                dateTimeAttribute: #timestamp "2021-01-01T11:54:56Z"
                epochSecondsAttribute: #timestamp "2021-01-02T11:54:56Z"
                httpDateAttribute: #timestamp "2021-01-03T11:54:56Z"
                enumAttribute: "Foo"
                intEnumAttribute: 1
                renamedAttribute: "bar"
                stringMember: "baz"
            }
        }
    }
])

apply smithy.protocoltests.corpus#XmlAttributeMembers @httpResponseTests([
    {
        id: "AwsQueryXmlAttributeMembersDeserialize"
        documentation: """
            Deserializes scalar members marked @xmlAttribute from attributes of the
            structure's element"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlAttributeMembersResponse xmlns="https://example.com/">
                <XmlAttributeMembersResult>
                    <value booleanAttribute="true" byteAttribute="5" shortAttribute="256" integerAttribute="1234" longAttribute="999999999999" floatAttribute="1.5" doubleAttribute="3.5" stringAttribute="foo" dateTimeAttribute="2021-01-01T11:54:56Z" epochSecondsAttribute="1609588496" httpDateAttribute="Sun, 03 Jan 2021 11:54:56 GMT" enumAttribute="Foo" intEnumAttribute="1" renamed-attribute="bar">
                        <stringMember>baz</stringMember>
                    </value>
                </XmlAttributeMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlAttributeMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: {
                booleanAttribute: true
                byteAttribute: 5
                shortAttribute: 256
                integerAttribute: 1234
                longAttribute: 999999999999
                floatAttribute: 1.5
                doubleAttribute: 3.5
                stringAttribute: "foo"
                dateTimeAttribute: #timestamp "2021-01-01T11:54:56Z"
                epochSecondsAttribute: #timestamp "2021-01-02T11:54:56Z"
                httpDateAttribute: #timestamp "2021-01-03T11:54:56Z"
                enumAttribute: "Foo"
                intEnumAttribute: 1
                renamedAttribute: "bar"
                stringMember: "baz"
            }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamespaceMembers @httpRequestTests([
    {
        id: "AwsQueryXmlNamespaceMembersSerialize"
        documentation: """
            Serializes members carrying @xmlNamespace under their ordinary keys, which
            the trait does not change"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&nested.prefixedMember=a&nested.unprefixedMember=b&nested.namespacedList.member.1=c&nested.namespacedList.member.2=d&nested.plainMember=e"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: {
                prefixedMember: "a"
                unprefixedMember: "b"
                namespacedList: ["c", "d"]
                plainMember: "e"
            }
        }
    }
    {
        id: "AwsQueryXmlNamespaceMembersSerializeFlattenedList"
        documentation: "Serializes a flattened list whose member carries @xmlNamespace under its ordinary keys"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&nested.namespacedFlattenedList.1=a&nested.namespacedFlattenedList.2=b"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: {
                namespacedFlattenedList: ["a", "b"]
            }
        }
    }
    {
        id: "AwsQueryXmlNamespaceMembersSerializeFlattenedMap"
        documentation: """
            Serializes a flattened map whose entry, key and value carry @xmlNamespace
            under its ordinary keys"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&nested.KVP.1.K=a&nested.KVP.1.V=A&nested.KVP.2.K=b&nested.KVP.2.V=B"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: {
                namespacedFlattenedMap: { a: "A", b: "B" }
            }
        }
    }
    {
        id: "AwsQueryXmlNamespaceMembersSerializeShapeNamespace"
        documentation: "Serializes a member whose target structure carries @xmlNamespace under its ordinary keys"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&nested.shapeNamespaced.value=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            nested: {
                shapeNamespaced: { value: "foo" }
            }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamespaceMembers @httpResponseTests([
    {
        id: "AwsQueryXmlNamespaceMembersDeserialize"
        documentation: """
            Deserializes members carrying @xmlNamespace, with and without a prefix, on a
            member and on the member of a list"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <XmlNamespaceMembersResult>
                    <nested>
                        <prefixedMember xmlns:baz="https://prefixed.example.com">a</prefixedMember>
                        <unprefixedMember xmlns="https://member.example.com">b</unprefixedMember>
                        <namespacedList xmlns="https://list.example.com">
                            <member xmlns="https://list-member.example.com">c</member>
                            <member xmlns="https://list-member.example.com">d</member>
                        </namespacedList>
                        <plainMember>e</plainMember>
                    </nested>
                </XmlNamespaceMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamespaceMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            nested: {
                prefixedMember: "a"
                unprefixedMember: "b"
                namespacedList: ["c", "d"]
                plainMember: "e"
            }
        }
    }
    {
        id: "AwsQueryXmlNamespaceMembersDeserializeFlattenedList"
        documentation: """
            Deserializes a flattened list whose member carries @xmlNamespace, which is
            declared on each element"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <XmlNamespaceMembersResult>
                    <nested>
                        <namespacedFlattenedList xmlns="https://list-member.example.com">a</namespacedFlattenedList>
                        <namespacedFlattenedList xmlns="https://list-member.example.com">b</namespacedFlattenedList>
                    </nested>
                </XmlNamespaceMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamespaceMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            nested: {
                namespacedFlattenedList: ["a", "b"]
            }
        }
    }
    {
        id: "AwsQueryXmlNamespaceMembersDeserializeFlattenedMap"
        documentation: """
            Deserializes a flattened map whose entry, key and value carry @xmlNamespace,
            with the entry named by @xmlName"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <XmlNamespaceMembersResult>
                    <nested>
                        <KVP xmlns="https://map-member.example.com">
                            <K xmlns="https://map-key.example.com">a</K>
                            <V xmlns="https://map-value.example.com">A</V>
                        </KVP>
                        <KVP xmlns="https://map-member.example.com">
                            <K xmlns="https://map-key.example.com">b</K>
                            <V xmlns="https://map-value.example.com">B</V>
                        </KVP>
                    </nested>
                </XmlNamespaceMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamespaceMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            nested: {
                namespacedFlattenedMap: { a: "A", b: "B" }
            }
        }
    }
    {
        id: "AwsQueryXmlNamespaceMembersDeserializeShapeNamespace"
        documentation: """
            Deserializes a member whose target structure carries @xmlNamespace. The
            namespace on the shape is ignored, so the element declares none"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <XmlNamespaceMembersResult>
                    <nested>
                        <shapeNamespaced>
                            <value>foo</value>
                        </shapeNamespaced>
                    </nested>
                </XmlNamespaceMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamespaceMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            nested: {
                shapeNamespaced: { value: "foo" }
            }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamespaceOnUnion @httpRequestTests([
    {
        id: "AwsQueryXmlNamespaceOnUnionSerializeNamespacedVariant"
        documentation: """
            Serializes a union variant that carries @xmlNamespace, held by a member that
            carries one too"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceOnUnion&Version=2020-01-08&value.namespacedValue=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { namespacedValue: "foo" }
        }
    }
    {
        id: "AwsQueryXmlNamespaceOnUnionSerializePlainVariant"
        documentation: "Serializes a union variant without a namespace, held by a member that carries one"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceOnUnion&Version=2020-01-08&value.plainValue=bar"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { plainValue: "bar" }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamespaceOnUnion @httpResponseTests([
    {
        id: "AwsQueryXmlNamespaceOnUnionDeserializeNamespacedVariant"
        documentation: """
            Deserializes a union variant that carries @xmlNamespace, held by a member
            that carries one too"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamespaceOnUnionResponse xmlns="https://example.com/">
                <XmlNamespaceOnUnionResult>
                    <value xmlns="https://union-holder.example.com">
                        <namespacedValue xmlns="https://union-member.example.com">foo</namespacedValue>
                    </value>
                </XmlNamespaceOnUnionResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamespaceOnUnionResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { namespacedValue: "foo" }
        }
    }
    {
        id: "AwsQueryXmlNamespaceOnUnionDeserializePlainVariant"
        documentation: "Deserializes a union variant without a namespace, held by a member that carries one"
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamespaceOnUnionResponse xmlns="https://example.com/">
                <XmlNamespaceOnUnionResult>
                    <value xmlns="https://union-holder.example.com">
                        <plainValue>bar</plainValue>
                    </value>
                </XmlNamespaceOnUnionResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamespaceOnUnionResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { plainValue: "bar" }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamedListMembers @httpRequestTests([
    {
        id: "AwsQueryXmlNamedListMembersSerialize"
        documentation: "Serializes lists whose member has an @xmlName, which replaces member in the key"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamedListMembers&Version=2020-01-08&renamedMembers.item.1=a&renamedMembers.item.2=b&renamedStructMembers.item.1.stringMember=foo&renamedStructMembers.item.1.integerMember=1&renamedStructMembers.item.1.booleanMember=true&renamedStructMembers.item.2.stringMember=bar&renamedStructMembers.item.2.integerMember=2&renamedStructMembers.item.2.booleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            renamedMembers: ["a", "b"]
            renamedStructMembers: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamedListMembers @httpResponseTests([
    {
        id: "AwsQueryXmlNamedListMembersDeserialize"
        documentation: "Deserializes lists whose member has an @xmlName, which replaces member as the element name"
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamedListMembersResponse xmlns="https://example.com/">
                <XmlNamedListMembersResult>
                    <renamedMembers>
                        <item>a</item>
                        <item>b</item>
                    </renamedMembers>
                    <renamedStructMembers>
                        <item>
                            <stringMember>foo</stringMember>
                            <integerMember>1</integerMember>
                            <booleanMember>true</booleanMember>
                        </item>
                        <item>
                            <stringMember>bar</stringMember>
                            <integerMember>2</integerMember>
                            <booleanMember>false</booleanMember>
                        </item>
                    </renamedStructMembers>
                </XmlNamedListMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamedListMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            renamedMembers: ["a", "b"]
            renamedStructMembers: [
                {
                    stringMember: "foo"
                    integerMember: 1
                    booleanMember: true
                }
                {
                    stringMember: "bar"
                    integerMember: 2
                    booleanMember: false
                }
            ]
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamedMapMembers @httpRequestTests([
    {
        id: "AwsQueryXmlNamedMapMembersSerialize"
        documentation: "Serializes maps whose key and value have an @xmlName"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNamedMapMembers&Version=2020-01-08&renamedKeysAndValues.entry.1.K=a&renamedKeysAndValues.entry.1.V=A&renamedKeysAndValues.entry.2.K=b&renamedKeysAndValues.entry.2.V=B&renamedKeys.entry.1.K=c&renamedKeys.entry.1.value=C&renamedKeys.entry.2.K=d&renamedKeys.entry.2.value=D&renamedStructValues.entry.1.K=e&renamedStructValues.entry.1.V.stringMember=foo&renamedStructValues.entry.1.V.integerMember=1&renamedStructValues.entry.1.V.booleanMember=true&renamedStructValues.entry.2.K=f&renamedStructValues.entry.2.V.stringMember=bar&renamedStructValues.entry.2.V.integerMember=2&renamedStructValues.entry.2.V.booleanMember=false"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            renamedKeysAndValues: { a: "A", b: "B" }
            renamedKeys: { c: "C", d: "D" }
            renamedStructValues: {
                e: { stringMember: "foo", integerMember: 1, booleanMember: true }
                f: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNamedMapMembers @httpResponseTests([
    {
        id: "AwsQueryXmlNamedMapMembersDeserialize"
        documentation: "Deserializes maps whose key and value have an @xmlName"
        protocol: awsQuery
        code: 200
        body: """
            <XmlNamedMapMembersResponse xmlns="https://example.com/">
                <XmlNamedMapMembersResult>
                    <renamedKeysAndValues>
                        <entry>
                            <K>a</K>
                            <V>A</V>
                        </entry>
                        <entry>
                            <K>b</K>
                            <V>B</V>
                        </entry>
                    </renamedKeysAndValues>
                    <renamedKeys>
                        <entry>
                            <K>c</K>
                            <value>C</value>
                        </entry>
                        <entry>
                            <K>d</K>
                            <value>D</value>
                        </entry>
                    </renamedKeys>
                    <renamedStructValues>
                        <entry>
                            <K>e</K>
                            <V>
                                <stringMember>foo</stringMember>
                                <integerMember>1</integerMember>
                                <booleanMember>true</booleanMember>
                            </V>
                        </entry>
                        <entry>
                            <K>f</K>
                            <V>
                                <stringMember>bar</stringMember>
                                <integerMember>2</integerMember>
                                <booleanMember>false</booleanMember>
                            </V>
                        </entry>
                    </renamedStructValues>
                </XmlNamedMapMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNamedMapMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            renamedKeysAndValues: { a: "A", b: "B" }
            renamedKeys: { c: "C", d: "D" }
            renamedStructValues: {
                e: { stringMember: "foo", integerMember: 1, booleanMember: true }
                f: { stringMember: "bar", integerMember: 2, booleanMember: false }
            }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedXmlNamedListMembers @httpRequestTests([
    {
        id: "AwsQueryFlattenedXmlNamedListMembersSerialize"
        documentation: """
            Serializes a flattened list whose member is named by the @xmlName of the
            member holding it, not by the @xmlName of the list member"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedXmlNamedListMembers&Version=2020-01-08&Hi.1=a&Hi.2=b"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            renamedHolder: ["a", "b"]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedXmlNamedListMembers @httpResponseTests([
    {
        id: "AwsQueryFlattenedXmlNamedListMembersDeserialize"
        documentation: """
            Deserializes a flattened list whose member is named by the @xmlName of the
            member holding it, not by the @xmlName of the list member"""
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedXmlNamedListMembersResponse xmlns="https://example.com/">
                <FlattenedXmlNamedListMembersResult>
                    <Hi>a</Hi>
                    <Hi>b</Hi>
                </FlattenedXmlNamedListMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedXmlNamedListMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            renamedHolder: ["a", "b"]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedXmlNamedMapMembers @httpRequestTests([
    {
        id: "AwsQueryFlattenedXmlNamedMapMembersSerialize"
        documentation: """
            Serializes flattened maps. The @xmlName on the key and value members is
            kept, and the entry is named by the member holding the map"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=FlattenedXmlNamedMapMembers&Version=2020-01-08&Hi.1.K=a&Hi.1.V=A&Hi.2.K=b&Hi.2.V=B&unnamedHolder.1.K=c&unnamedHolder.1.V=C&unnamedHolder.2.K=d&unnamedHolder.2.V=D"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            renamedHolder: { a: "A", b: "B" }
            unnamedHolder: { c: "C", d: "D" }
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedXmlNamedMapMembers @httpResponseTests([
    {
        id: "AwsQueryFlattenedXmlNamedMapMembersDeserialize"
        documentation: """
            Deserializes flattened maps. The @xmlName on the key and value members is
            kept, and the entry is named by the member holding the map"""
        protocol: awsQuery
        code: 200
        body: """
            <FlattenedXmlNamedMapMembersResponse xmlns="https://example.com/">
                <FlattenedXmlNamedMapMembersResult>
                    <Hi>
                        <K>a</K>
                        <V>A</V>
                    </Hi>
                    <Hi>
                        <K>b</K>
                        <V>B</V>
                    </Hi>
                    <unnamedHolder>
                        <K>c</K>
                        <V>C</V>
                    </unnamedHolder>
                    <unnamedHolder>
                        <K>d</K>
                        <V>D</V>
                    </unnamedHolder>
                </FlattenedXmlNamedMapMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </FlattenedXmlNamedMapMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            renamedHolder: { a: "A", b: "B" }
            unnamedHolder: { c: "C", d: "D" }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNameOnTargetShape @httpRequestTests([
    {
        id: "AwsQueryXmlNameOnTargetShapeSerialize"
        documentation: """
            Serializes members that target shapes carrying @xmlName. The name on the
            shape is ignored and the member name is used"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=XmlNameOnTargetShape&Version=2020-01-08&structMember.stringMember=foo&unionMember.stringValue=bar"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            structMember: { stringMember: "foo" }
            unionMember: { stringValue: "bar" }
        }
    }
])

apply smithy.protocoltests.corpus#XmlNameOnTargetShape @httpResponseTests([
    {
        id: "AwsQueryXmlNameOnTargetShapeDeserialize"
        documentation: """
            Deserializes members that target shapes carrying @xmlName. The name on the
            shape is ignored and the member name is used"""
        protocol: awsQuery
        code: 200
        body: """
            <XmlNameOnTargetShapeResponse xmlns="https://example.com/">
                <XmlNameOnTargetShapeResult>
                    <structMember>
                        <stringMember>foo</stringMember>
                    </structMember>
                    <unionMember>
                        <stringValue>bar</stringValue>
                    </unionMember>
                </XmlNameOnTargetShapeResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </XmlNameOnTargetShapeResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            structMember: { stringMember: "foo" }
            unionMember: { stringValue: "bar" }
        }
    }
])
