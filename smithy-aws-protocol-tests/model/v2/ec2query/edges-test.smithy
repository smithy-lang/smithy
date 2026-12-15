$version: "2"

namespace aws.protocoltests.corpus

use aws.protocols#ec2Query
use aws.protocoltests.config#ErrorCodeParams
use smithy.test#httpRequestTests
use smithy.test#httpResponseTests

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "Ec2QueryScalarMembersArbitraryPrecision"
        documentation: """
            Serializes integers and decimals too large for int64/float64 as decimal text, carrying every digit even though many parsers would route a number through a double"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BigIntegerMember=1234567890123456789012345678901234567890&BigDecimalMember=3.141592653589793238462643383279502884197"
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
        id: "Ec2QueryScalarMembersArbitraryPrecisionDeserialize"
        documentation: "Deserializes arbitrary-precision numbers without losing digits"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <bigIntegerMember>1234567890123456789012345678901234567890</bigIntegerMember>
                <bigDecimalMember>3.141592653589793238462643383279502884197</bigDecimalMember>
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
        id: "Ec2QueryScalarMembersNumericMinima"
        documentation: """
            Serializes the minimum value of a byte, short, and integer, including
            negatives. The long is -(2^53 + 1) rather than the minimum of the long
            type: it is the smallest negative integer a double cannot represent
            exactly, so it catches implementations that route longs through a
            double"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&ByteMember=-128&ShortMember=-32768&IntegerMember=-2147483648&LongMember=-9007199254740993"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { byteMember: -128, shortMember: -32768, integerMember: -2147483648, longMember: -9007199254740993 }
        tags: ["numeric-boundaries"]
    }
    {
        id: "Ec2QueryScalarMembersNumericMaxima"
        documentation: """
            Serializes the maximum value of each integral type, plus a long above
            2^53 and a double at full 17-significant-digit precision"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&ByteMember=127&ShortMember=32767&IntegerMember=2147483647&LongMember=9007199254740993&DoubleMember=123456789.12345679"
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
        id: "Ec2QueryScalarMembersNumericMinimaDeserialize"
        documentation: """
            Deserializes the minimum value of a byte, short, and integer,
            including negatives. The long is -(2^53 + 1) rather than the minimum
            of the long type: it is the smallest negative integer a double cannot
            represent exactly, so it catches implementations that route longs
            through a double"""
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <byteMember>-128</byteMember>
                <shortMember>-32768</shortMember>
                <integerMember>-2147483648</integerMember>
                <longMember>-9007199254740993</longMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { byteMember: -128, shortMember: -32768, integerMember: -2147483648, longMember: -9007199254740993 }
        tags: ["numeric-boundaries"]
    }
    {
        id: "Ec2QueryScalarMembersNumericMaximaDeserialize"
        documentation: "Deserializes maxima, a long above 2^53, and a full-precision double"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <byteMember>127</byteMember>
                <shortMember>32767</shortMember>
                <integerMember>2147483647</integerMember>
                <longMember>9007199254740993</longMember>
                <doubleMember>123456789.12345679</doubleMember>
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
        id: "Ec2QueryScalarMembersStringEscaping"
        documentation: "Escapes quotes, backslashes, control characters and preserves non-BMP text"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringMember=quote%20%22%20backslash%20%5C%20newline%20%0A%20tab%20%09%20control%20%01%20astral%20%F0%9F%98%80"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "quote \" backslash \\ newline \n tab \t control \u0001 astral \ud83d\ude00" }
        tags: ["string-escaping"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpRequestTests([
    {
        id: "Ec2QueryScalarMembersBlobPaddingOneByte"
        documentation: "Base64-encodes a one-byte blob, which requires two padding characters"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BlobMember=Zg%3D%3D"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "f" }
        tags: ["blob-encoding"]
    }
    {
        id: "Ec2QueryScalarMembersBlobPaddingTwoBytes"
        documentation: "Base64-encodes a two-byte blob, which requires one padding character"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&BlobMember=Zm8%3D"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { blobMember: "fo" }
        tags: ["blob-encoding"]
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "Ec2QueryScalarMembersBlobPaddingOneByteDeserialize"
        documentation: "Decodes a base64 blob with two padding characters"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <blobMember>Zg==</blobMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "f" }
        tags: ["blob-encoding"]
    }
    {
        id: "Ec2QueryScalarMembersBlobPaddingTwoBytesDeserialize"
        documentation: "Decodes a base64 blob with one padding character"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <blobMember>Zm8=</blobMember>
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
        id: "Ec2QueryScalarMembersFractionalSecondsDeserialize"
        documentation: "Preserves sub-second precision carried in the fraction of an epoch-seconds number"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <epochSecondsMember>1609502096.123</epochSecondsMember>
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
        id: "Ec2QueryScalarMembersDeserializeDateTimeNegativeOffset"
        tags: ["timestamp-offset"]
        documentation: """
            Normalizes a date-time with a negative UTC offset to the same
            instant as its UTC form"""
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <dateTimeMember>2021-01-01T11:34:56-01:00</dateTimeMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T12:34:56Z" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDateTimePositiveOffset"
        tags: ["timestamp-offset"]
        documentation: """
            Normalizes a date-time with a positive UTC offset to the same
            instant as its UTC form"""
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <dateTimeMember>2021-01-01T13:34:56+01:00</dateTimeMember>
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
        id: "Ec2QueryNoInputOutputDeserializeIgnoresUnknownFields"
        tags: ["unknown-fields"]
        documentation: """
            Ignores unmodeled elements, scalar and nested, in the response returned for an operation whose output targets the Unit shape"""
        protocol: ec2Query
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
        id: "Ec2QueryScalarMembersSerializeReservedCharacters"
        tags: ["string-escaping"]
        documentation: """
            Percent-encodes characters that are reserved in a form body: space,
            ampersand, equals, plus and slash"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringMember=a%20b%26c%3Dd%2Be%2Ff"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "a b&c=d+e/f" }
    }
    {
        id: "Ec2QueryScalarMembersServerIgnoresUnknownKeys"
        tags: ["unknown-fields"]
        documentation: "Servers ignore keys of the request that are not in the input structure"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringMember=foo&UnknownKey=ignored"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "foo" }
        appliesTo: "server"
    }
    {
        id: "Ec2QueryScalarMembersServerDecodesPlusAsSpace"
        tags: ["string-escaping"]
        documentation: """
            Servers read a plus sign in a value as a space, which is how form encoders
            without percent-encoding write one"""
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=ScalarMembers&Version=2020-01-08&StringMember=a+b"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: { stringMember: "a b" }
        appliesTo: "server"
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "Ec2QueryScalarMembersDeserializeXmlEscapedCharacters"
        tags: ["xml-escaping"]
        documentation: "Unescapes the five predefined XML entities in element text"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>quote &quot; apostrophe &apos; lt &lt; gt &gt; amp &amp;</stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "quote \" apostrophe ' lt < gt > amp &" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeDoesNotUnescapeTwice"
        tags: ["xml-escaping"]
        documentation: """
            Unescapes an entity once. An escaped ampersand followed by text that spells
            an entity stays literal text"""
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>&amp;lt; &amp;amp;</stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "&lt; &amp;" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeNumericCharacterReferences"
        tags: ["xml-escaping"]
        documentation: """
            Resolves decimal and hexadecimal numeric character references, including one
            outside the basic multilingual plane"""
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>&#65;&#x42;&#x1F600;</stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "AB😀" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeCDATA"
        tags: ["xml-misc-nodes"]
        documentation: "Reads the text of a CDATA section as the literal value"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember><![CDATA[<not-a-tag> & raw]]></stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "<not-a-tag> & raw" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeXmlDeclaration"
        tags: ["xml-misc-nodes"]
        documentation: "Accepts an XML declaration before the root element"
        protocol: ec2Query
        code: 200
        body: """
            <?xml version="1.0" encoding="UTF-8"?>
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>foo</stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "foo" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeComments"
        tags: ["xml-misc-nodes"]
        documentation: "Ignores comments between elements and inside element text"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <!-- before -->
                <stringMember>he<!-- inside -->llo</stringMember>
                <!-- after -->
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "hello" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeLeadingAndTrailingWhitespace"
        tags: ["xml-whitespace"]
        documentation: "Preserves leading and trailing whitespace in element text"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>  padded  </stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "  padded  " }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeWhitespaceOnlyString"
        tags: ["xml-whitespace"]
        documentation: "Preserves element text that is only whitespace"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember> </stringMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: " " }
    }
    {
        id: "Ec2QueryScalarMembersDeserializeSelfClosedString"
        tags: ["empty"]
        documentation: "Reads a self-closed element as an empty string"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember/>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { stringMember: "" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeSelfClosedBlob"
        tags: ["empty"]
        documentation: "Reads a self-closed element as an empty blob"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <blobMember/>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { blobMember: "" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeElementsInAnyOrder"
        documentation: "Reads members that appear in a different order than the structure declares them"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>foo</stringMember>
                <integerMember>1</integerMember>
                <booleanMember>true</booleanMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { booleanMember: true, integerMember: 1, stringMember: "foo" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeIgnoresRequestId"
        tags: ["unknown-fields"]
        documentation: "Ignores the requestId element that EC2 returns beside the output members"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>foo</stringMember>
                <requestId>requestid</requestId>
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
        id: "Ec2QueryNoInputOutputDeserializeEmptyBody"
        tags: ["absent-response-body"]
        documentation: "Accepts a response with no body for an operation whose output targets the Unit shape"
        protocol: ec2Query
        code: 200
        params: {}
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ListOfScalars @httpResponseTests([
    {
        id: "Ec2QueryListOfScalarsDeserializeEmptyElements"
        tags: ["empty"]
        documentation: """
            Reads lists written as an element with an opening and a closing tag and no
            content as empty lists"""
        protocol: ec2Query
        code: 200
        body: """
            <ListOfScalarsResponse xmlns="https://example.com/">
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
        id: "Ec2QueryMapOfScalarsDeserializeEmptyElements"
        tags: ["empty"]
        documentation: """
            Reads maps written as an element with an opening and a closing tag and no
            content as empty maps"""
        protocol: ec2Query
        code: 200
        body: """
            <MapOfScalarsResponse xmlns="https://example.com/">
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

apply smithy.protocoltests.corpus#SimpleError @httpResponseTests([
    {
        id: "Ec2QuerySimpleErrorDeserializeIgnoresUnknownElements"
        tags: ["unknown-fields"]
        documentation: "Ignores error elements the structure does not model"
        protocol: ec2Query
        code: 400
        body: """
            <Response>
                <Errors>
                    <Error>
                        <Code>SimpleError</Code>
                        <message>oops</message>
                        <unknownElement>ignored</unknownElement>
                    </Error>
                </Errors>
                <RequestID>foo-id</RequestID>
            </Response>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { message: "oops" }
        vendorParamsShape: ErrorCodeParams
        vendorParams: { code: "SimpleError" }
        appliesTo: "client"
    }
])

apply smithy.protocoltests.corpus#ScalarMembers @httpResponseTests([
    {
        id: "Ec2QueryScalarMembersDeserializeDateTimeFractionalSeconds"
        tags: ["timestamp-fractional-seconds"]
        documentation: "Preserves sub-second precision carried in the fraction of a date-time"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <dateTimeMember>2021-01-01T11:54:56.123Z</dateTimeMember>
            </ScalarMembersResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: { dateTimeMember: #timestamp "2021-01-01T11:54:56.123Z" }
        appliesTo: "client"
    }
    {
        id: "Ec2QueryScalarMembersDeserializeContentTypeWithParameter"
        documentation: "Accepts a response whose Content-Type carries a charset parameter"
        protocol: ec2Query
        code: 200
        body: """
            <ScalarMembersResponse xmlns="https://example.com/">
                <stringMember>foo</stringMember>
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
        id: "Ec2QueryNoInputOutputDeserializeWithoutNamespace"
        documentation: "Accepts a response whose root element declares no namespace"
        protocol: ec2Query
        code: 200
        body: """
            <NoInputOutputResponse>
                <requestId>abc-123</requestId>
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
        id: "Ec2QueryErrorOperationDeserialize"
        documentation: "Deserializes the successful response of an operation that declares modeled errors"
        protocol: ec2Query
        code: 200
        body: "<ErrorOperationResponse xmlns=\"https://example.com/\"/>"
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {}
    }
])

apply smithy.protocoltests.corpus#UnionOfScalars @httpRequestTests([
    {
        id: "Ec2QueryUnionOfScalarsBigIntegerSerialize"
        tags: ["arbitrary-precision"]
        documentation: "Serializes union bigInteger variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.BigIntegerValue=1234567890123456789012345678901234567890"
        bodyMediaType: "application/x-www-form-urlencoded"
        headers: { "Content-Type": "application/x-www-form-urlencoded" }
        requireHeaders: ["Content-Length"]
        params: {
            value: { bigIntegerValue: 1234567890123456789012345678901234567890 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsBigDecimalSerialize"
        tags: ["arbitrary-precision"]
        documentation: "Serializes union bigDecimal variant"
        protocol: ec2Query
        method: "POST"
        uri: "/"
        body: "Action=UnionOfScalars&Version=2020-01-08&Value.BigDecimalValue=3.141592653589793"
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
        id: "Ec2QueryUnionOfScalarsBigIntegerDeserialize"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes union bigInteger variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <bigIntegerValue>1234567890123456789012345678901234567890</bigIntegerValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { bigIntegerValue: 1234567890123456789012345678901234567890 }
        }
    }
    {
        id: "Ec2QueryUnionOfScalarsBigDecimalDeserialize"
        tags: ["arbitrary-precision"]
        documentation: "Deserializes union bigDecimal variant"
        protocol: ec2Query
        code: 200
        body: """
            <UnionOfScalarsResponse xmlns="https://example.com/">
                <value>
                    <bigDecimalValue>3.141592653589793</bigDecimalValue>
                </value>
            </UnionOfScalarsResponse>
            """
        bodyMediaType: "application/xml"
        headers: { "Content-Type": "text/xml" }
        params: {
            value: { bigDecimalValue: 3.141592653589793 }
        }
    }
])
