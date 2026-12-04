$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#awsQuery
use aws.protocoltests.config#ErrorCodeParams
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "AwsQueryScalarMembersArbitraryPrecision"
        documentation: """
            Serializes integers and decimals too large for int64/float64 as decimal text, carrying every digit even though many parsers would route a number through a double"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&bigIntegerMember=1234567890123456789012345678901234567890&bigDecimalMember=3.141592653589793238462643383279502884197"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            bigIntegerMember: 1234567890123456789012345678901234567890
            bigDecimalMember: 3.141592653589793238462643383279502884197
        }
        tags: ["arbitrary-precision"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersArbitraryPrecisionDeserialize"
        documentation: "Deserializes arbitrary-precision numbers without losing digits"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <bigIntegerMember>1234567890123456789012345678901234567890</bigIntegerMember>
                    <bigDecimalMember>3.141592653589793238462643383279502884197</bigDecimalMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            bigIntegerMember: 1234567890123456789012345678901234567890
            bigDecimalMember: 3.141592653589793238462643383279502884197
        }
        tags: ["arbitrary-precision"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "AwsQueryScalarMembersNumericMinima"
        documentation: """
            Serializes the minimum value of a byte, short, and integer, including
            negatives. The long is -(2^53 + 1) rather than the minimum of the long
            type: it is the smallest negative integer a double cannot represent
            exactly, so it catches implementations that route longs through a
            double"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&byteMember=-128&shortMember=-32768&integerMember=-2147483648&longMember=-9007199254740993"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { byteMember: -128, shortMember: -32768, integerMember: -2147483648, longMember: -9007199254740993 }
        tags: ["numeric-boundaries"]
    }
    {
        id: "AwsQueryScalarMembersNumericMaxima"
        documentation: """
            Serializes the maximum value of each integral type, plus a long above
            2^53 and a double at full 17-significant-digit precision"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&byteMember=127&shortMember=32767&integerMember=2147483647&longMember=9007199254740993&doubleMember=123456789.12345679"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            byteMember: 127
            shortMember: 32767
            integerMember: 2147483647
            longMember: 9007199254740993
            doubleMember: 123456789.12345679
        }
        tags: ["numeric-boundaries"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersNumericMinimaDeserialize"
        documentation: """
            Deserializes the minimum value of a byte, short, and integer,
            including negatives. The long is -(2^53 + 1) rather than the minimum
            of the long type: it is the smallest negative integer a double cannot
            represent exactly, so it catches implementations that route longs
            through a double"""
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <byteMember>-128</byteMember>
                    <shortMember>-32768</shortMember>
                    <integerMember>-2147483648</integerMember>
                    <longMember>-9007199254740993</longMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { byteMember: -128, shortMember: -32768, integerMember: -2147483648, longMember: -9007199254740993 }
        tags: ["numeric-boundaries"]
    }
    {
        id: "AwsQueryScalarMembersNumericMaximaDeserialize"
        documentation: "Deserializes maxima, a long above 2^53, and a full-precision double"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <byteMember>127</byteMember>
                    <shortMember>32767</shortMember>
                    <integerMember>2147483647</integerMember>
                    <longMember>9007199254740993</longMember>
                    <doubleMember>123456789.12345679</doubleMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            byteMember: 127
            shortMember: 32767
            integerMember: 2147483647
            longMember: 9007199254740993
            doubleMember: 123456789.12345679
        }
        tags: ["numeric-boundaries"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "AwsQueryScalarMembersStringEscaping"
        documentation: "Escapes quotes, backslashes, control characters and preserves non-BMP text"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringMember=quote%20%22%20backslash%20%5C%20newline%20%0A%20tab%20%09%20control%20%01%20astral%20%F0%9F%98%80"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "quote \" backslash \\ newline \n tab \t control \u0001 astral \ud83d\ude00" }
        tags: ["string-escaping"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "AwsQueryScalarMembersBlobPaddingOneByte"
        documentation: "Base64-encodes a one-byte blob, which requires two padding characters"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&blobMember=Zg%3D%3D"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "f" }
        tags: ["blob-encoding"]
    }
    {
        id: "AwsQueryScalarMembersBlobPaddingTwoBytes"
        documentation: "Base64-encodes a two-byte blob, which requires one padding character"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&blobMember=Zm8%3D"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "fo" }
        tags: ["blob-encoding"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersBlobPaddingOneByteDeserialize"
        documentation: "Decodes a base64 blob with two padding characters"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <blobMember>Zg==</blobMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "f" }
        tags: ["blob-encoding"]
    }
    {
        id: "AwsQueryScalarMembersBlobPaddingTwoBytesDeserialize"
        documentation: "Decodes a base64 blob with one padding character"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <blobMember>Zm8=</blobMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "fo" }
        tags: ["blob-encoding"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersFractionalSecondsDeserialize"
        documentation: "Preserves sub-second precision carried in the fraction of an epoch-seconds number"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <epochSecondsMember>1609502096.123</epochSecondsMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { epochSecondsMember: #timestamp "2021-01-01T11:54:56.123Z" }
        appliesTo: "client"
        tags: ["timestamp-fractional-seconds"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersDeserializeDateTimeNegativeOffset"
        tags: ["timestamp-offset"]
        documentation: """
            Normalizes a date-time with a negative UTC offset to the same
            instant as its UTC form"""
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <dateTimeMember>2021-01-01T11:34:56-01:00</dateTimeMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeDateTimePositiveOffset"
        tags: ["timestamp-offset"]
        documentation: """
            Normalizes a date-time with a positive UTC offset to the same
            instant as its UTC form"""
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <dateTimeMember>2021-01-01T13:34:56+01:00</dateTimeMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#NoInputOutput @httpResponseTests([
    {
        id: "AwsQueryNoInputOutputDeserializeIgnoresUnknownFields"
        tags: ["unknown-fields"]
        documentation: """
            Ignores unmodeled elements, scalar and nested, in the response returned for an operation whose output targets the Unit shape"""
        protocol: awsQuery
        code: 200
        body: """
            <NoInputOutputResponse xmlns="https://example.com/">
                <unexpected>true</unexpected>
                <unexpectedNested>
                    <items>
                        <member>1</member>
                        <member>2</member>
                    </items>
                    <label>ignored</label>
                </unexpectedNested>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </NoInputOutputResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "AwsQueryScalarMembersSerializeReservedCharacters"
        tags: ["string-escaping"]
        documentation: """
            Percent-encodes characters that are reserved in a form body: space,
            ampersand, equals, plus and slash"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringMember=a%20b%26c%3Dd%2Be%2Ff"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "a b&c=d+e/f" }
    }
    {
        id: "AwsQueryScalarMembersServerIgnoresUnknownKeys"
        tags: ["unknown-fields"]
        documentation: "Servers ignore keys of the request that are not in the input structure"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringMember=foo&unknownKey=ignored"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "foo" }
        appliesTo: "server"
    }
    {
        id: "AwsQueryScalarMembersServerDecodesPlusAsSpace"
        tags: ["string-escaping"]
        documentation: """
            Servers read a plus sign in a value as a space, which is how form encoders
            without percent-encoding write one"""
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&stringMember=a+b"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "a b" }
        appliesTo: "server"
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersDeserializeXmlEscapedCharacters"
        tags: ["xml-escaping"]
        documentation: "Unescapes the five predefined XML entities in element text"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>quote &quot; apostrophe &apos; lt &lt; gt &gt; amp &amp;</stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "quote \" apostrophe ' lt < gt > amp &" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeDoesNotUnescapeTwice"
        tags: ["xml-escaping"]
        documentation: """
            Unescapes an entity once. An escaped ampersand followed by text that spells
            an entity stays literal text"""
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>&amp;lt; &amp;amp;</stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "&lt; &amp;" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeNumericCharacterReferences"
        tags: ["xml-escaping"]
        documentation: """
            Resolves decimal and hexadecimal numeric character references, including one
            outside the basic multilingual plane"""
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>&#65;&#x42;&#x1F600;</stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "AB😀" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeCDATA"
        tags: ["xml-misc-nodes"]
        documentation: "Reads the text of a CDATA section as the literal value"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember><![CDATA[<not-a-tag> & raw]]></stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "<not-a-tag> & raw" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeXmlDeclaration"
        tags: ["xml-misc-nodes"]
        documentation: "Accepts an XML declaration before the root element"
        protocol: awsQuery
        code: 200
        body: """
            <?xml version="1.0" encoding="UTF-8"?>
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>foo</stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "foo" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeComments"
        tags: ["xml-misc-nodes"]
        documentation: "Ignores comments between elements and inside element text"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <!-- before -->
                    <stringMember>he<!-- inside -->llo</stringMember>
                    <!-- after -->
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "hello" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeLeadingAndTrailingWhitespace"
        tags: ["xml-whitespace"]
        documentation: "Preserves leading and trailing whitespace in element text"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>  padded  </stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "  padded  " }
    }
    {
        id: "AwsQueryScalarMembersDeserializeWhitespaceOnlyString"
        tags: ["xml-whitespace"]
        documentation: "Preserves element text that is only whitespace"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember> </stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: " " }
    }
    {
        id: "AwsQueryScalarMembersDeserializeSelfClosedString"
        tags: ["empty"]
        documentation: "Reads a self-closed element as an empty string"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember/>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeSelfClosedBlob"
        tags: ["empty"]
        documentation: "Reads a self-closed element as an empty blob"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <blobMember/>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeElementsInAnyOrder"
        documentation: "Reads members that appear in a different order than the structure declares them"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>foo</stringMember>
                    <integerMember>1</integerMember>
                    <booleanMember>true</booleanMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { booleanMember: true, integerMember: 1, stringMember: "foo" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeWithoutResponseMetadata"
        documentation: "Accepts a response that has no ResponseMetadata element"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>foo</stringMember>
                </ScalarMembersResult>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "foo" }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#NoInputOutput @httpResponseTests([
    {
        id: "AwsQueryNoInputOutputDeserializeEmptyBody"
        tags: ["absent-response-body"]
        documentation: "Accepts a response with no body for an operation whose output targets the Unit shape"
        protocol: awsQuery
        code: 200
        params: {}
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ListOfScalars @httpResponseTests([
    {
        id: "AwsQueryListOfScalarsDeserializeEmptyElements"
        tags: ["empty"]
        documentation: """
            Reads lists written as an element with an opening and a closing tag and no
            content as empty lists"""
        protocol: awsQuery
        code: 200
        body: """
            <ListOfScalarsResponse xmlns="https://example.com/">
                <ListOfScalarsResult>
                    <booleans></booleans>
                    <bytes></bytes>
                    <shorts></shorts>
                    <integers></integers>
                    <longs></longs>
                    <floats></floats>
                    <doubles></doubles>
                    <strings></strings>
                    <blobs></blobs>
                    <timestamps></timestamps>
                    <enums></enums>
                    <intEnums></intEnums>
                </ListOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ListOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: []
            bytes: []
            shorts: []
            integers: []
            longs: []
            floats: []
            doubles: []
            strings: []
            blobs: []
            timestamps: []
            enums: []
            intEnums: []
        }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#MapOfScalars @httpResponseTests([
    {
        id: "AwsQueryMapOfScalarsDeserializeEmptyElements"
        tags: ["empty"]
        documentation: """
            Reads maps written as an element with an opening and a closing tag and no
            content as empty maps"""
        protocol: awsQuery
        code: 200
        body: """
            <MapOfScalarsResponse xmlns="https://example.com/">
                <MapOfScalarsResult>
                    <booleans></booleans>
                    <bytes></bytes>
                    <shorts></shorts>
                    <integers></integers>
                    <longs></longs>
                    <floats></floats>
                    <doubles></doubles>
                    <strings></strings>
                    <blobs></blobs>
                    <timestamps></timestamps>
                    <enums></enums>
                    <intEnums></intEnums>
                </MapOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </MapOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            booleans: {}
            bytes: {}
            shorts: {}
            integers: {}
            longs: {}
            floats: {}
            doubles: {}
            strings: {}
            blobs: {}
            timestamps: {}
            enums: {}
            intEnums: {}
        }
        appliesTo: "client"
    }
])

apply aws.protocoltests.corpus#QueryCompatCustomCodeError @httpResponseTests([
    {
        id: "AwsQueryCustomCodeErrorDeserialize"
        tags: ["error-discrimination"]
        documentation: """
            Resolves the error from the code and status of its @awsQueryError trait
            instead of its shape name"""
        protocol: awsQuery
        code: 402
        body: """
            <ErrorResponse>
                <Error>
                    <Type>Sender</Type>
                    <Code>CustomCode</Code>
                    <message>oops</message>
                </Error>
                <RequestId>foo-id</RequestId>
            </ErrorResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { message: "oops" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "CustomCode", type: "Sender" }
    }
])

apply smithy.protocoltests.corpus#SimpleError @httpResponseTests([
    {
        id: "AwsQuerySimpleErrorDeserializeIgnoresUnknownElements"
        tags: ["unknown-fields"]
        documentation: "Ignores error elements the structure does not model"
        protocol: awsQuery
        code: 400
        body: """
            <ErrorResponse>
                <Error>
                    <Type>Sender</Type>
                    <Code>SimpleError</Code>
                    <message>oops</message>
                    <unknownElement>ignored</unknownElement>
                </Error>
                <RequestId>foo-id</RequestId>
            </ErrorResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { message: "oops" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "SimpleError", type: "Sender" }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "AwsQueryScalarMembersDeserializeDateTimeFractionalSeconds"
        tags: ["timestamp-fractional-seconds"]
        documentation: "Preserves sub-second precision carried in the fraction of a date-time"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <dateTimeMember>2021-01-01T11:54:56.123Z</dateTimeMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T11:54:56.123Z" }
        appliesTo: "client"
    }
    {
        id: "AwsQueryScalarMembersDeserializeContentTypeWithParameter"
        documentation: "Accepts a response whose Content-Type carries a charset parameter"
        protocol: awsQuery
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <ScalarMembersResult>
                    <stringMember>foo</stringMember>
                </ScalarMembersResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml;charset=UTF-8" }
        params: { stringMember: "foo" }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#NoInputOutput @httpResponseTests([
    {
        id: "AwsQueryNoInputOutputDeserializeWithoutNamespace"
        documentation: "Accepts a response whose root element declares no namespace"
        protocol: awsQuery
        code: 200
        body: """
            <NoInputOutputResponse>
                <ResponseMetadata>
                    <RequestId>abc-123</RequestId>
                </ResponseMetadata>
            </NoInputOutputResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ErrorOperation @httpResponseTests([
    {
        id: "AwsQueryErrorOperationDeserialize"
        documentation: "Deserializes the successful response of an operation that declares modeled errors"
        protocol: awsQuery
        code: 200
        body: """
            <ErrorOperationResponse xmlns="https://example.com/">
                <ErrorOperationResult/>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </ErrorOperationResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
    }
])

apply smithy.protocoltests.corpus#UnionOfScalars @httpRequestTests([
    {
        id: "AwsQueryUnionOfScalarsBigIntegerSerialize"
        tags: ["arbitrary-precision"]
        documentation: "Serializes union bigInteger variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.bigIntegerValue=1234567890123456789012345678901234567890"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { bigIntegerValue: 1234567890123456789012345678901234567890 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsBigDecimalSerialize"
        tags: ["arbitrary-precision"]
        documentation: "Serializes union bigDecimal variant"
        protocol: awsQuery
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&value.bigDecimalValue=3.141592653589793"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { bigDecimalValue: 3.141592653589793 }
        }
    }
])

apply smithy.protocoltests.corpus#UnionOfScalars @httpResponseTests([
    {
        id: "AwsQueryUnionOfScalarsBigIntegerDeserialize"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes union bigInteger variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <bigIntegerValue>1234567890123456789012345678901234567890</bigIntegerValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { bigIntegerValue: 1234567890123456789012345678901234567890 }
        }
    }
    {
        id: "AwsQueryUnionOfScalarsBigDecimalDeserialize"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes union bigDecimal variant"
        protocol: awsQuery
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <UnionOfScalarsResult>
                    <value>
                        <bigDecimalValue>3.141592653589793</bigDecimalValue>
                    </value>
                </UnionOfScalarsResult>
                <ResponseMetadata>
                    <RequestId>requestid</RequestId>
                </ResponseMetadata>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { bigDecimalValue: 3.141592653589793 }
        }
    }
])
