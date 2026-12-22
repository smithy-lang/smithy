$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#FlattenedListOfScalars @httpRequestTests([
    {
        id: "Ec2QueryFlattenedListOfScalarsSerialize"
        documentation: "Serializes flattened lists of each scalar type"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfScalars&Version=2020-01-08&Booleans.1=true&Booleans.2=false&Bytes.1=5&Bytes.2=6&Shorts.1=256&Shorts.2=257&Integers.1=1&Integers.2=2&Longs.1=999999999999&Longs.2=999999999998&Floats.1=1.5&Floats.2=2.5&Doubles.1=3.5&Doubles.2=4.5&Strings.1=foo&Strings.2=bar&Blobs.1=Zm9v&Blobs.2=YmFy&Timestamps.1=2021-01-01T11%3A54%3A56Z&Timestamps.2=2021-01-02T11%3A54%3A56Z&Enums.1=Foo&Enums.2=Bar&IntEnums.1=1&IntEnums.2=2"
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
        id: "Ec2QueryFlattenedListOfScalarsDeserialize"
        documentation: "Deserializes flattened lists of each scalar type"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedListOfScalarsResponse xmlns="https://example.com/">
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
        id: "Ec2QueryFlattenedListOfStructsSerialize"
        documentation: "Serializes a flattened list of structures"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfStructs&Version=2020-01-08&Values.1.StringMember=foo&Values.1.IntegerMember=1&Values.1.BooleanMember=true&Values.2.StringMember=bar&Values.2.IntegerMember=2&Values.2.BooleanMember=false"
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
        id: "Ec2QueryFlattenedListOfStructsDeserialize"
        documentation: "Deserializes a flattened list of structures"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedListOfStructsResponse xmlns="https://example.com/">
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
        id: "Ec2QueryFlattenedListOfListsSerialize"
        documentation: "Serializes flattened lists of lists for each leaf type"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfLists&Version=2020-01-08&Booleans.1.1=true&Booleans.1.2=false&Booleans.2.1=false&Booleans.2.2=true&Integers.1.1=1&Integers.1.2=2&Integers.2.1=2&Integers.2.2=1&Strings.1.1=foo&Strings.1.2=bar&Strings.2.1=bar&Strings.2.2=foo&Blobs.1.1=Zm9v&Blobs.1.2=YmFy&Blobs.2.1=YmFy&Blobs.2.2=Zm9v&Timestamps.1.1=2021-01-01T11%3A54%3A56Z&Timestamps.1.2=2021-01-02T11%3A54%3A56Z&Timestamps.2.1=2021-01-02T11%3A54%3A56Z&Timestamps.2.2=2021-01-01T11%3A54%3A56Z&Enums.1.1=Foo&Enums.1.2=Bar&Enums.2.1=Bar&Enums.2.2=Foo&IntEnums.1.1=1&IntEnums.1.2=2&IntEnums.2.1=2&IntEnums.2.2=1"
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
        id: "Ec2QueryFlattenedListOfListsDeserialize"
        documentation: "Deserializes flattened lists of lists for each leaf type"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedListOfListsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#FlattenedListOfMaps @httpResponseTests([
    {
        id: "Ec2QueryFlattenedListOfMapsDeserialize"
        documentation: "Deserializes flattened lists of maps for each leaf type"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedListOfMapsResponse xmlns="https://example.com/">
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
        id: "Ec2QueryFlattenedListOfUnionsSerialize"
        documentation: "Serializes a flattened list of unions with different variants"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=FlattenedListOfUnions&Version=2020-01-08&Values.1.StringValue=foo&Values.2.IntegerValue=42&Values.3.BooleanValue=true"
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
        id: "Ec2QueryFlattenedListOfUnionsDeserialize"
        documentation: "Deserializes a flattened list of unions with different variants"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedListOfUnionsResponse xmlns="https://example.com/">
                <values>
                    <stringValue>foo</stringValue>
                </values>
                <values>
                    <integerValue>42</integerValue>
                </values>
                <values>
                    <booleanValue>true</booleanValue>
                </values>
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

apply smithy.protocoltests.corpus#FlattenedMapOfScalars @httpResponseTests([
    {
        id: "Ec2QueryFlattenedMapOfScalarsDeserialize"
        documentation: "Deserializes flattened maps of each scalar type"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedMapOfScalarsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#FlattenedMapOfStructs @httpResponseTests([
    {
        id: "Ec2QueryFlattenedMapOfStructsDeserialize"
        documentation: "Deserializes a flattened map of structures"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedMapOfStructsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#FlattenedMapOfMaps @httpResponseTests([
    {
        id: "Ec2QueryFlattenedMapOfMapsDeserialize"
        documentation: "Deserializes flattened maps of maps for each leaf type"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedMapOfMapsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#FlattenedMapOfLists @httpResponseTests([
    {
        id: "Ec2QueryFlattenedMapOfListsDeserialize"
        documentation: "Deserializes flattened maps of lists for each leaf type"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedMapOfListsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#FlattenedMapOfUnions @httpResponseTests([
    {
        id: "Ec2QueryFlattenedMapOfUnionsDeserialize"
        documentation: "Deserializes a flattened map of unions with different variants"
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedMapOfUnionsResponse xmlns="https://example.com/">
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
        id: "Ec2QueryXmlAttributeMembersSerialize"
        documentation: """
            Serializes scalar members marked @xmlAttribute as ordinary keys, which the
            trait does not change"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlAttributeMembers&Version=2020-01-08&Value.BooleanAttribute=true&Value.ByteAttribute=5&Value.ShortAttribute=256&Value.IntegerAttribute=1234&Value.LongAttribute=999999999999&Value.FloatAttribute=1.5&Value.DoubleAttribute=3.5&Value.StringAttribute=foo&Value.DateTimeAttribute=2021-01-01T11%3A54%3A56Z&Value.EpochSecondsAttribute=1609588496&Value.HttpDateAttribute=Sun%2C%2003%20Jan%202021%2011%3A54%3A56%20GMT&Value.EnumAttribute=Foo&Value.IntEnumAttribute=1&Value.Renamed-attribute=bar&Value.StringMember=baz"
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
        id: "Ec2QueryXmlAttributeMembersDeserialize"
        documentation: """
            Deserializes scalar members marked @xmlAttribute from attributes of the
            structure's element"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlAttributeMembersResponse xmlns="https://example.com/">
                <value booleanAttribute="true" byteAttribute="5" shortAttribute="256" integerAttribute="1234" longAttribute="999999999999" floatAttribute="1.5" doubleAttribute="3.5" stringAttribute="foo" dateTimeAttribute="2021-01-01T11:54:56Z" epochSecondsAttribute="1609588496" httpDateAttribute="Sun, 03 Jan 2021 11:54:56 GMT" enumAttribute="Foo" intEnumAttribute="1" renamed-attribute="bar">
                    <stringMember>baz</stringMember>
                </value>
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
        id: "Ec2QueryXmlNamespaceMembersSerialize"
        documentation: """
            Serializes members carrying @xmlNamespace under their ordinary keys, which
            the trait does not change"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&Nested.PrefixedMember=a&Nested.UnprefixedMember=b&Nested.NamespacedList.1=c&Nested.NamespacedList.2=d&Nested.PlainMember=e"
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
        id: "Ec2QueryXmlNamespaceMembersSerializeFlattenedList"
        documentation: "Serializes a flattened list whose member carries @xmlNamespace under its ordinary keys"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&Nested.NamespacedFlattenedList.1=a&Nested.NamespacedFlattenedList.2=b"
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
        id: "Ec2QueryXmlNamespaceMembersSerializeShapeNamespace"
        documentation: "Serializes a member whose target structure carries @xmlNamespace under its ordinary keys"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceMembers&Version=2020-01-08&Nested.ShapeNamespaced.Value=foo"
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
        id: "Ec2QueryXmlNamespaceMembersDeserialize"
        documentation: """
            Deserializes members carrying @xmlNamespace, with and without a prefix, on a
            member and on the member of a list"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <nested>
                    <prefixedMember xmlns:baz="https://prefixed.example.com">a</prefixedMember>
                    <unprefixedMember xmlns="https://member.example.com">b</unprefixedMember>
                    <namespacedList xmlns="https://list.example.com">
                        <member xmlns="https://list-member.example.com">c</member>
                        <member xmlns="https://list-member.example.com">d</member>
                    </namespacedList>
                    <plainMember>e</plainMember>
                </nested>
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
        id: "Ec2QueryXmlNamespaceMembersDeserializeFlattenedList"
        documentation: """
            Deserializes a flattened list whose member carries @xmlNamespace, which is
            declared on each element"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <nested>
                    <namespacedFlattenedList xmlns="https://list-member.example.com">a</namespacedFlattenedList>
                    <namespacedFlattenedList xmlns="https://list-member.example.com">b</namespacedFlattenedList>
                </nested>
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
        id: "Ec2QueryXmlNamespaceMembersDeserializeFlattenedMap"
        documentation: """
            Deserializes a flattened map whose entry, key and value carry @xmlNamespace,
            with the entry named by @xmlName"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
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
        id: "Ec2QueryXmlNamespaceMembersDeserializeShapeNamespace"
        documentation: """
            Deserializes a member whose target structure carries @xmlNamespace. The
            namespace on the shape is ignored, so the element declares none"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamespaceMembersResponse xmlns="https://example.com/">
                <nested>
                    <shapeNamespaced>
                        <value>foo</value>
                    </shapeNamespaced>
                </nested>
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
        id: "Ec2QueryXmlNamespaceOnUnionSerializeNamespacedVariant"
        documentation: """
            Serializes a union variant that carries @xmlNamespace, held by a member that
            carries one too"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceOnUnion&Version=2020-01-08&Value.NamespacedValue=foo"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { namespacedValue: "foo" }
        }
    }
    {
        id: "Ec2QueryXmlNamespaceOnUnionSerializePlainVariant"
        documentation: "Serializes a union variant without a namespace, held by a member that carries one"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNamespaceOnUnion&Version=2020-01-08&Value.PlainValue=bar"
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
        id: "Ec2QueryXmlNamespaceOnUnionDeserializeNamespacedVariant"
        documentation: """
            Deserializes a union variant that carries @xmlNamespace, held by a member
            that carries one too"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamespaceOnUnionResponse xmlns="https://example.com/">
                <value xmlns="https://union-holder.example.com">
                    <namespacedValue xmlns="https://union-member.example.com">foo</namespacedValue>
                </value>
            </XmlNamespaceOnUnionResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { namespacedValue: "foo" }
        }
    }
    {
        id: "Ec2QueryXmlNamespaceOnUnionDeserializePlainVariant"
        documentation: "Deserializes a union variant without a namespace, held by a member that carries one"
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamespaceOnUnionResponse xmlns="https://example.com/">
                <value xmlns="https://union-holder.example.com">
                    <plainValue>bar</plainValue>
                </value>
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
        id: "Ec2QueryXmlNamedListMembersSerialize"
        documentation: "Serializes lists as flat keys, ignoring the @xmlName of the list member"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNamedListMembers&Version=2020-01-08&RenamedMembers.1=a&RenamedMembers.2=b&RenamedStructMembers.1.StringMember=foo&RenamedStructMembers.1.IntegerMember=1&RenamedStructMembers.1.BooleanMember=true&RenamedStructMembers.2.StringMember=bar&RenamedStructMembers.2.IntegerMember=2&RenamedStructMembers.2.BooleanMember=false"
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
        id: "Ec2QueryXmlNamedListMembersDeserialize"
        documentation: "Deserializes lists whose member has an @xmlName, which replaces member as the element name"
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamedListMembersResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#XmlNamedMapMembers @httpResponseTests([
    {
        id: "Ec2QueryXmlNamedMapMembersDeserialize"
        documentation: "Deserializes maps whose key and value have an @xmlName"
        protocol: ec2Query
        code: 200
        body: """
            <XmlNamedMapMembersResponse xmlns="https://example.com/">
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
        id: "Ec2QueryFlattenedXmlNamedListMembersSerialize"
        documentation: """
            Serializes a flattened list whose member is named by the @xmlName of the
            member holding it, not by the @xmlName of the list member"""
        protocol: ec2Query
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
        id: "Ec2QueryFlattenedXmlNamedListMembersDeserialize"
        documentation: """
            Deserializes a flattened list whose member is named by the @xmlName of the
            member holding it, not by the @xmlName of the list member"""
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedXmlNamedListMembersResponse xmlns="https://example.com/">
                <Hi>a</Hi>
                <Hi>b</Hi>
            </FlattenedXmlNamedListMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            renamedHolder: ["a", "b"]
        }
    }
])

apply smithy.protocoltests.corpus#FlattenedXmlNamedMapMembers @httpResponseTests([
    {
        id: "Ec2QueryFlattenedXmlNamedMapMembersDeserialize"
        documentation: """
            Deserializes flattened maps. The @xmlName on the key and value members is
            kept, and the entry is named by the member holding the map"""
        protocol: ec2Query
        code: 200
        body: """
            <FlattenedXmlNamedMapMembersResponse xmlns="https://example.com/">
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
        id: "Ec2QueryXmlNameOnTargetShapeSerialize"
        documentation: """
            Serializes members that target shapes carrying @xmlName. The name on the
            shape is ignored and the member name is used"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=XmlNameOnTargetShape&Version=2020-01-08&StructMember.StringMember=foo&UnionMember.StringValue=bar"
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
        id: "Ec2QueryXmlNameOnTargetShapeDeserialize"
        documentation: """
            Deserializes members that target shapes carrying @xmlName. The name on the
            shape is ignored and the member name is used"""
        protocol: ec2Query
        code: 200
        body: """
            <XmlNameOnTargetShapeResponse xmlns="https://example.com/">
                <structMember>
                    <stringMember>foo</stringMember>
                </structMember>
                <unionMember>
                    <stringValue>bar</stringValue>
                </unionMember>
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
