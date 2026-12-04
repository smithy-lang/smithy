$version: "2"

namespace smithy.protocoltests.corpus

use smithy.protocols#rpcv2Cbor
use smithy.test#InitialHttpRequest
use smithy.test#InitialHttpResponse
use smithy.test#eventStreamTests

// Every structure, union and implicit event payload in this file is the CBOR
// document for the case's params, written as an annotated #hex byte string
// with a bodyMediaType of application/cbor. A #hex literal parses to base64,
// the convention of model/rpcv2Cbor/, so a runner MUST base64-decode `body`
// before comparing it. A raw blob or string @eventPayload is not CBOR and is
// written as literal text instead.
//
// The bodies use definite-length maps, arrays and strings per RFC 8949 section
// 4.2.1, but the protocol constrains only the CBOR major types, so COMPARISON
// MUST BE SEMANTIC: decode the body and compare the data model. A conformant
// implementation may use indefinite-length encodings, may order map keys
// differently, and may write a float in any form that preserves its value, so
// a byte comparison of an rpcv2Cbor body is not a conformance test. A type
// difference still is one: a bare integer where tag 1, tag 2 or tag 4 is
// expected loses information and must fail.
//
// An output whose only member is the event stream has no non-stream members to
// serialize into an initial-response event. The cases here pin the reading
// under which the event is sent anyway, carrying the serialization of that
// empty set of members -- an empty CBOR map, written as the canonical
// definite-length 0xa0 -- plus an application/cbor :content-type. The
// competing reading is that such an output models no initial response at all,
// so none is sent. The event stream format's initial-message clause requires
// every member of the output except the event stream member to be serialized
// into the event payload but does not say what that payload is when there are
// none, and the streaming specification makes an initial-response optional
// without settling whether one exists here. That interaction is UNRESOLVED,
// and these cases therefore do NOT discriminate between the two readings: they
// assert one of them, so an implementation taking the other fails them for a
// reason no normative text establishes as nonconformance.
//
// A MODELED event whose structure has no members is a separate question and is
// answered the other way. HeartbeatEvent and EndStreamEvent are asserted to
// carry NO payload and therefore no :content-type, which is how the event
// stream format's own serialization example renders an event with nothing
// outside its headers.
//
// The :content-type of a serialized structure or union payload is asserted as
// application/cbor, inferred from this protocol's own media type, because the
// event stream format requires only that the value follow the rules of the
// service protocol and does not itself fix it.
apply EventStreamResponse @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseScalars"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Deserializes an event
            whose implicit payload carries every scalar type: the blob is a raw
            CBOR byte string rather than base64, the timestamp is tag 1 epoch
            seconds, the enum is its string value and the intEnum is an integer."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    scalarsEvent: {
                        booleanMember: true
                        byteMember: 9
                        shortMember: 512
                        integerMember: 1234
                        longMember: 9000000000
                        floatMember: 1.5
                        doubleMember: 2.25
                        stringMember: "scalars event"
                        blobMember: "foo"
                        timestampMember: #timestamp "2021-01-01T11:54:56Z"
                        stringEnum: "Foo"
                        intEnum: 1
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "scalarsEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    ac                                    # map(12)
                       6d 626f6f6c65616e4d656d626572      #   text(13) "booleanMember"
                       f5                                 #   true
                       6a 627974654d656d626572            #   text(10) "byteMember"
                       09                                 #   unsigned(9)
                       6b 73686f72744d656d626572          #   text(11) "shortMember"
                       19 0200                            #   unsigned(512)
                       6d 696e74656765724d656d626572      #   text(13) "integerMember"
                       19 04d2                            #   unsigned(1234)
                       6a 6c6f6e674d656d626572            #   text(10) "longMember"
                       1b 0000000218711a00                #   unsigned(9000000000)
                       6b 666c6f61744d656d626572          #   text(11) "floatMember"
                       fa 3fc00000                        #   float32(1.5)
                       6c 646f75626c654d656d626572        #   text(12) "doubleMember"
                       fa 40100000                        #   float32(2.25)
                       6c 737472696e674d656d626572        #   text(12) "stringMember"
                       6d 7363616c617273206576656e74      #   text(13) "scalars event"
                       6a 626c6f624d656d626572            #   text(10) "blobMember"
                       43 666f6f                          #   bytes(3) h'666f6f'
                       6f 74696d657374616d704d656d626572  #   text(15) "timestampMember"
                       c1                                 #   epoch datetime, tag(1)
                          1a 5fef0d90                     #     unsigned(1609502096)
                       6a 737472696e67456e756d            #   text(10) "stringEnum"
                       63 466f6f                          #   text(3) "Foo"
                       67 696e74456e756d                  #   text(7) "intEnum"
                       01                                 #   unsigned(1)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
    {
        id: "RpcV2CborEventStreamResponseList"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Deserializes an event
            whose payload carries lists of scalars as CBOR arrays."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    listEvent: {
                        strings: ["first", "second"]
                        integers: [1, 2, 3]
                        timestamps: [#timestamp "2021-01-01T11:54:56Z", #timestamp "2021-01-02T11:54:56Z"]
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "listEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a3                          # map(3)
                       67 737472696e6773        #   text(7) "strings"
                       82                       #   array(2)
                          65 6669727374         #     text(5) "first"
                          66 7365636f6e64       #     text(6) "second"
                       68 696e746567657273      #   text(8) "integers"
                       83                       #   array(3)
                          01                    #     unsigned(1)
                          02                    #     unsigned(2)
                          03                    #     unsigned(3)
                       6a 74696d657374616d7073  #   text(10) "timestamps"
                       82                       #   array(2)
                          c1                    #     epoch datetime, tag(1)
                             1a 5fef0d90        #       unsigned(1609502096)
                          c1                    #     epoch datetime, tag(1)
                             1a 5ff05f10        #       unsigned(1609588496)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
    {
        id: "RpcV2CborEventStreamResponseMap"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Deserializes an event
            whose payload carries maps of scalars as CBOR maps with text string
            keys."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    mapEvent: {
                        strings: { alpha: "first", beta: "second" }
                        integers: { one: 1, two: 2 }
                        timestamps: { start: #timestamp "2021-01-01T11:54:56Z", end: #timestamp "2021-01-02T11:54:56Z" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "mapEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a3                          # map(3)
                       67 737472696e6773        #   text(7) "strings"
                       a2                       #   map(2)
                          65 616c706861         #     text(5) "alpha"
                          65 6669727374         #     text(5) "first"
                          64 62657461           #     text(4) "beta"
                          66 7365636f6e64       #     text(6) "second"
                       68 696e746567657273      #   text(8) "integers"
                       a2                       #   map(2)
                          63 6f6e65             #     text(3) "one"
                          01                    #     unsigned(1)
                          63 74776f             #     text(3) "two"
                          02                    #     unsigned(2)
                       6a 74696d657374616d7073  #   text(10) "timestamps"
                       a2                       #   map(2)
                          65 7374617274         #     text(5) "start"
                          c1                    #     epoch datetime, tag(1)
                             1a 5fef0d90        #       unsigned(1609502096)
                          63 656e64             #     text(3) "end"
                          c1                    #     epoch datetime, tag(1)
                             1a 5ff05f10        #       unsigned(1609588496)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
    {
        id: "RpcV2CborEventStreamResponseStruct"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Deserializes an event
            whose payload nests a structure, which is a CBOR map keyed by member
            name like any other."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    structEvent: {
                        value: { stringMember: "nestedString", integerMember: 55, booleanMember: true }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "structEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                   # map(1)
                       65 76616c7565                     #   text(5) "value"
                       a3                                #   map(3)
                          6c 737472696e674d656d626572    #     text(12) "stringMember"
                          6c 6e6573746564537472696e67    #     text(12) "nestedString"
                          6d 696e74656765724d656d626572  #     text(13) "integerMember"
                          18 37                          #     unsigned(55)
                          6d 626f6f6c65616e4d656d626572  #     text(13) "booleanMember"
                          f5                             #     true
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
    {
        id: "RpcV2CborEventStreamResponseUnion"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Deserializes an event
            whose payload nests a union, serialized as a CBOR map with exactly
            one member set."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    unionEvent: {
                        value: { stringValue: "union event" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "unionEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                               # map(1)
                       65 76616c7565                 #   text(5) "value"
                       a1                            #   map(1)
                          6b 737472696e6756616c7565  #     text(11) "stringValue"
                          6b 756e696f6e206576656e74  #     text(11) "union event"
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
    {
        id: "RpcV2CborEventStreamResponseMultipleEvents"
        documentation: """
            EventStreamResponseOutput has no members besides the event stream,
            so there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Dispatches a sequence of
            events to the correct union variants. The heartbeat event models an
            empty structure, so it carries no payload."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    scalarsEvent: {
                        booleanMember: true
                        byteMember: 7
                        shortMember: 300
                        integerMember: 11
                        longMember: 8000000001
                        floatMember: 3.25
                        doubleMember: 4.75
                        stringMember: "first message"
                        blobMember: "bar"
                        timestampMember: #timestamp "2021-01-02T11:54:56Z"
                        stringEnum: "Bar"
                        intEnum: 2
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "scalarsEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    ac                                    # map(12)
                       6d 626f6f6c65616e4d656d626572      #   text(13) "booleanMember"
                       f5                                 #   true
                       6a 627974654d656d626572            #   text(10) "byteMember"
                       07                                 #   unsigned(7)
                       6b 73686f72744d656d626572          #   text(11) "shortMember"
                       19 012c                            #   unsigned(300)
                       6d 696e74656765724d656d626572      #   text(13) "integerMember"
                       0b                                 #   unsigned(11)
                       6a 6c6f6e674d656d626572            #   text(10) "longMember"
                       1b 00000001dcd65001                #   unsigned(8000000001)
                       6b 666c6f61744d656d626572          #   text(11) "floatMember"
                       fa 40500000                        #   float32(3.25)
                       6c 646f75626c654d656d626572        #   text(12) "doubleMember"
                       fa 40980000                        #   float32(4.75)
                       6c 737472696e674d656d626572        #   text(12) "stringMember"
                       6d 6669727374206d657373616765      #   text(13) "first message"
                       6a 626c6f624d656d626572            #   text(10) "blobMember"
                       43 626172                          #   bytes(3) h'626172'
                       6f 74696d657374616d704d656d626572  #   text(15) "timestampMember"
                       c1                                 #   epoch datetime, tag(1)
                          1a 5ff05f10                     #     unsigned(1609588496)
                       6a 737472696e67456e756d            #   text(10) "stringEnum"
                       63 426172                          #   text(3) "Bar"
                       67 696e74456e756d                  #   text(7) "intEnum"
                       02                                 #   unsigned(2)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    heartbeatEvent: {}
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "heartbeatEvent" }
                }
                body: ""
            }
            {
                type: "response"
                params: {
                    listEvent: {
                        strings: ["third", "fourth"]
                        integers: [4, 5]
                        timestamps: [#timestamp "2021-01-03T11:54:56Z", #timestamp "2021-01-04T11:54:56Z"]
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "listEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a3                          # map(3)
                       67 737472696e6773        #   text(7) "strings"
                       82                       #   array(2)
                          65 7468697264         #     text(5) "third"
                          66 666f75727468       #     text(6) "fourth"
                       68 696e746567657273      #   text(8) "integers"
                       82                       #   array(2)
                          04                    #     unsigned(4)
                          05                    #     unsigned(5)
                       6a 74696d657374616d7073  #   text(10) "timestamps"
                       82                       #   array(2)
                          c1                    #     epoch datetime, tag(1)
                             1a 5ff1b090        #       unsigned(1609674896)
                          c1                    #     epoch datetime, tag(1)
                             1a 5ff30210        #       unsigned(1609761296)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])

apply EventStreamResponseBlobPayload @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseBlobPayload"
        documentation: """
            EventStreamResponseBlobPayloadOutput has no members besides the
            event stream, so there are no non-stream members to serialize. This
            case pins the reading under which an initial-response event is sent
            anyway and its payload is the serialization of that empty set of
            members, an empty CBOR map, carrying an application/cbor
            :content-type. The competing reading, under which no initial
            response exists to be sent, is unresolved against it; see the file
            header. A blob @eventPayload is written as the raw message payload,
            neither CBOR nor base64, and takes the application/octet-stream
            content type. The modeled @eventHeader member is carried as a
            message header and does not appear in the payload."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    blobEvent: { contentType: "text/csv", data: "row1,row2" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "blobEvent" }
                    ":content-type": { string: "application/octet-stream" }
                    contentType: { string: "text/csv" }
                }
                body: "row1,row2"
                bodyMediaType: "application/octet-stream"
            }
        ]
    }
])

apply EventStreamResponseStructPayload @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseStructPayload"
        documentation: """
            EventStreamResponseStructPayloadOutput has no members besides the
            event stream, so there are no non-stream members to serialize. This
            case pins the reading under which an initial-response event is sent
            anyway and its payload is the serialization of that empty set of
            members, an empty CBOR map, carrying an application/cbor
            :content-type. The competing reading, under which no initial
            response exists to be sent, is unresolved against it; see the file
            header. A structure @eventPayload is written as the CBOR message
            payload and takes the application/cbor content type. The modeled
            @eventHeader member is carried as a message header and does not
            appear in the payload."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    structPayloadEvent: {
                        contentType: "custom-metadata"
                        payload: { stringMember: "payloadString", integerMember: 21, booleanMember: false }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "structPayloadEvent" }
                    ":content-type": { string: "application/cbor" }
                    contentType: { string: "custom-metadata" }
                }
                body: #hex """
                    a3                                # map(3)
                       6c 737472696e674d656d626572    #   text(12) "stringMember"
                       6d 7061796c6f6164537472696e67  #   text(13) "payloadString"
                       6d 696e74656765724d656d626572  #   text(13) "integerMember"
                       15                             #   unsigned(21)
                       6d 626f6f6c65616e4d656d626572  #   text(13) "booleanMember"
                       f4                             #   false
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])

apply EventStreamResponseUnionPayload @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseUnionPayload"
        documentation: """
            EventStreamResponseUnionPayloadOutput has no members besides the
            event stream, so there are no non-stream members to serialize. This
            case pins the reading under which an initial-response event is sent
            anyway and its payload is the serialization of that empty set of
            members, an empty CBOR map, carrying an application/cbor
            :content-type. The competing reading, under which no initial
            response exists to be sent, is unresolved against it; see the file
            header. A union @eventPayload is written as the CBOR message payload
            and takes the application/cbor content type. The modeled
            @eventHeader member is carried as a message header and does not
            appear in the payload."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    unionPayloadEvent: {
                        contentType: "custom-metadata"
                        payload: { stringValue: "payloadUnion" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "unionPayloadEvent" }
                    ":content-type": { string: "application/cbor" }
                    contentType: { string: "custom-metadata" }
                }
                body: #hex """
                    a1                              # map(1)
                       6b 737472696e6756616c7565    #   text(11) "stringValue"
                       6c 7061796c6f6164556e696f6e  #   text(12) "payloadUnion"
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])

apply EventStreamResponseHeaders @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseHeaders"
        documentation: """
            EventStreamResponseHeadersOutput has no members besides the event
            stream, so there are no non-stream members to serialize. This case
            pins the reading under which an initial-response event is sent
            anyway and its payload is the serialization of that empty set of
            members, an empty CBOR map, carrying an application/cbor
            :content-type. The competing reading, under which no initial
            response exists to be sent, is unresolved against it; see the file
            header. Each @eventHeader member is carried as a typed event stream
            message header rather than in the payload, so the event stream
            framing fixes their encoding and this protocol does not. A string
            @eventPayload is written as raw text and takes the text/plain
            content type."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    headerEvent: {
                        stringHeader: "headerString"
                        integerHeader: 1234
                        booleanHeader: true
                        byteHeader: 9
                        shortHeader: 512
                        longHeader: 9000000000
                        timestampHeader: #timestamp "2021-01-01T11:54:56Z"
                        blobHeader: "header"
                        body: "event payload text"
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headerEvent" }
                    ":content-type": { string: "text/plain" }
                    stringHeader: { string: "headerString" }
                    integerHeader: { integer: 1234 }
                    booleanHeader: { boolean: true }
                    byteHeader: { byte: 9 }
                    shortHeader: { short: 512 }
                    longHeader: { long: 9000000000 }
                    timestampHeader: { timestamp: #timestamp "2021-01-01T11:54:56Z" }
                    blobHeader: { blob: #b "header" }
                }
                body: "event payload text"
                bodyMediaType: "text/plain"
            }
        ]
    }
])

apply EventStreamResponseImplicitPayload @eventStreamTests([
    {
        id: "RpcV2CborEventStreamResponseImplicitPayload"
        documentation: """
            EventStreamResponseImplicitPayloadOutput has no members besides the
            event stream, so the initial-response event carries an empty CBOR
            map; see the file header. With no @eventPayload member, the
            remaining non-header members form an implicit CBOR payload. The
            @eventHeader member is excluded from that payload and appears only
            as a message header."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    dataEvent: {
                        requestId: "request-91"
                        content: "implicit payload content"
                        count: 33
                        nested: { stringMember: "nestedString", integerMember: 44, booleanMember: true }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "dataEvent" }
                    ":content-type": { string: "application/cbor" }
                    requestId: { string: "request-91" }
                }
                body: #hex """
                    a3                                                      # map(3)
                       67 636f6e74656e74                                    #   text(7) "content"
                       78 18                                                #   text(24) "implicit payload content"
                          696d706c69636974207061796c6f616420636f6e74656e74
                       65 636f756e74                                        #   text(5) "count"
                       18 21                                                #   unsigned(33)
                       66 6e6573746564                                      #   text(6) "nested"
                       a3                                                   #   map(3)
                          6c 737472696e674d656d626572                       #     text(12) "stringMember"
                          6c 6e6573746564537472696e67                       #     text(12) "nestedString"
                          6d 696e74656765724d656d626572                     #     text(13) "integerMember"
                          18 2c                                             #     unsigned(44)
                          6d 626f6f6c65616e4d656d626572                     #     text(13) "booleanMember"
                          f5                                                #     true
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])

apply EventStreamError @eventStreamTests([
    {
        id: "RpcV2CborEventStreamErrorModeled"
        documentation: """
            EventStreamErrorOutput has no members besides the event stream, so
            there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. A modeled error event
            uses :message-type "exception" and names the union member in
            :exception-type, and resolves to the modeled error shape rather than
            a generic failure."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    streamError: { message: "stream failed", code: 57 }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "streamError" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                # map(2)
                       67 6d657373616765              #   text(7) "message"
                       6d 73747265616d206661696c6564  #   text(13) "stream failed"
                       64 636f6465                    #   text(4) "code"
                       18 39                          #   unsigned(57)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
        expectation: {
            failure: { errorId: StreamError }
        }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborEventStreamErrorAfterMessage"
        documentation: """
            EventStreamErrorOutput has no members besides the event stream, so
            there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. An error event arriving
            after successfully delivered events still resolves to the modeled
            error shape, so the events preceding it must not mask it."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    messageEvent: { content: "delivered before failure", sequence: 66 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "messageEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                                      # map(2)
                       67 636f6e74656e74                                    #   text(7) "content"
                       78 18                                                #   text(24) "delivered before failure"
                          64656c697665726564206265666f7265206661696c757265
                       68 73657175656e6365                                  #   text(8) "sequence"
                       18 42                                                #   unsigned(66)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    streamError: { message: "stream failed", code: 57 }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "streamError" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                # map(2)
                       67 6d657373616765              #   text(7) "message"
                       6d 73747265616d206661696c6564  #   text(13) "stream failed"
                       64 636f6465                    #   text(4) "code"
                       18 39                          #   unsigned(57)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
        expectation: {
            failure: { errorId: StreamError }
        }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborEventStreamErrorUnmodeled"
        documentation: """
            EventStreamErrorOutput has no members besides the event stream, so
            there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. Clients must handle a
            structured but unmodeled error, which uses :message-type "error"
            with the code and message carried entirely in headers and no
            payload. No specification fixes the value of either :error-code or
            :error-message, so only their presence is asserted."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                headers: {
                    ":message-type": { string: "error" }
                }
                forbidHeaders: [":content-type"]
                requireHeaders: [":error-code", ":error-message"]
                body: ""
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "RpcV2CborEventStreamErrorModeledServer"
        documentation: """
            EventStreamErrorOutput has no members besides the event stream, so
            there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. A modeled error is sent
            as an event with :message-type "exception" naming the union member
            in :exception-type, with the error shape serialized as the CBOR
            payload."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    streamError: { message: "stream failed", code: 57 }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "streamError" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                # map(2)
                       67 6d657373616765              #   text(7) "message"
                       6d 73747265616d206661696c6564  #   text(13) "stream failed"
                       64 636f6465                    #   text(4) "code"
                       18 39                          #   unsigned(57)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
        appliesTo: "server"
    }
    {
        id: "RpcV2CborEventStreamErrorAfterMessageServer"
        documentation: """
            EventStreamErrorOutput has no members besides the event stream, so
            there are no non-stream members to serialize. This case pins the
            reading under which an initial-response event is sent anyway and its
            payload is the serialization of that empty set of members, an empty
            CBOR map, carrying an application/cbor :content-type. The competing
            reading, under which no initial response exists to be sent, is
            unresolved against it; see the file header. A modeled error raised
            after events have already been sent is still sent as an exception
            event, following the events that preceded it."""
        protocol: rpcv2Cbor
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    messageEvent: { content: "delivered before failure", sequence: 66 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "messageEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                                      # map(2)
                       67 636f6e74656e74                                    #   text(7) "content"
                       78 18                                                #   text(24) "delivered before failure"
                          64656c697665726564206265666f7265206661696c757265
                       68 73657175656e6365                                  #   text(8) "sequence"
                       18 42                                                #   unsigned(66)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    streamError: { message: "stream failed", code: 57 }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "streamError" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                # map(2)
                       67 6d657373616765              #   text(7) "message"
                       6d 73747265616d206661696c6564  #   text(13) "stream failed"
                       64 636f6465                    #   text(4) "code"
                       18 39                          #   unsigned(57)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
        appliesTo: "server"
    }
])

apply EventStreamRequest @eventStreamTests([
    {
        id: "RpcV2CborEventStreamRequestSendMessage"
        documentation: """
            EventStreamRequestInput has no members besides the event stream, so
            no initial request is modeled and there are no non-stream members to
            serialize. This case pins the behavior of sending an initial-request
            event anyway, ahead of the stream's events, carrying the
            serialization of that empty set of members -- an empty CBOR map,
            written as the canonical definite-length 0xa0 -- plus an
            application/cbor :content-type. The streaming specification states
            that when an initial request is not modeled a client MUST NOT send
            one and a server MUST NOT expect one, and that a client or server
            MUST NOT fail when an initial message containing only optional
            members is not received. This case therefore asserts behavior the
            specification forbids a client to produce, and it does NOT establish
            conformance: a client that correctly omits the event fails it, and a
            client that passes it has not been shown to conform. Serializes a
            single struct-payload event onto a request stream as CBOR. An event
            streaming request sets Content-Type to the event stream media type,
            must not set a Content-Length, and must not name the operation in
            either target header."""
        protocol: rpcv2Cbor
        initialRequest: {
            method: "POST"
            uri: "/service/RpcV2CborCorpusTests/operation/EventStreamRequest"
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream", Accept: "application/cbor" }
            forbidHeaders: ["Content-Length", "X-Amz-Target", "X-Amzn-Target"]
        }
        initialRequestShape: InitialHttpRequest
        events: [
            {
                type: "request"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-request" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "request"
                params: {
                    sendMessage: { content: "outbound message" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "sendMessage" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                      # map(1)
                       67 636f6e74656e74                    #   text(7) "content"
                       70 6f7574626f756e64206d657373616765  #   text(16) "outbound message"
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
    {
        id: "RpcV2CborEventStreamRequestMultipleEvents"
        documentation: """
            EventStreamRequestInput has no members besides the event stream, so
            no initial request is modeled and there are no non-stream members to
            serialize. This case pins the behavior of sending an initial-request
            event anyway, ahead of the stream's events, carrying the
            serialization of that empty set of members -- an empty CBOR map,
            written as the canonical definite-length 0xa0 -- plus an
            application/cbor :content-type. The streaming specification states
            that when an initial request is not modeled a client MUST NOT send
            one and a server MUST NOT expect one, and that a client or server
            MUST NOT fail when an initial message containing only optional
            members is not received. This case therefore asserts behavior the
            specification forbids a client to produce, and it does NOT establish
            conformance: a client that correctly omits the event fails it, and a
            client that passes it has not been shown to conform. Serializes a
            sequence of events onto a request stream, closing with an
            empty-structure event that carries no payload."""
        protocol: rpcv2Cbor
        initialRequest: {
            method: "POST"
            uri: "/service/RpcV2CborCorpusTests/operation/EventStreamRequest"
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream", Accept: "application/cbor" }
            forbidHeaders: ["Content-Length", "X-Amz-Target", "X-Amzn-Target"]
        }
        initialRequestShape: InitialHttpRequest
        events: [
            {
                type: "request"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-request" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a0  # map(0)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "request"
                params: {
                    sendMessage: { content: "outbound message" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "sendMessage" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                      # map(1)
                       67 636f6e74656e74                    #   text(7) "content"
                       70 6f7574626f756e64206d657373616765  #   text(16) "outbound message"
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "request"
                params: {
                    sendMessage: { content: "second outbound message" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "sendMessage" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                                    # map(1)
                       67 636f6e74656e74                                  #   text(7) "content"
                       77 7365636f6e64206f7574626f756e64206d657373616765  #   text(23) "second outbound message"
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "request"
                params: {
                    endStream: {}
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "endStream" }
                }
                body: ""
            }
        ]
    }
])

apply EventStreamInitialResponse @eventStreamTests([
    {
        id: "RpcV2CborEventStreamInitialResponse"
        documentation: """
            Non-stream output members are delivered ahead of the stream. Under
            rpcv2Cbor the operation's @httpHeader bindings are ignored, so
            every non-stream output member travels in the CBOR payload of an
            initial-response event rather than in HTTP response headers. This
            output has non-stream members and values are provided for them, so
            the initial-response event must be sent and the question the file
            header leaves open does not arise here."""
        protocol: rpcv2Cbor
        initialResponse: {
            code: 200
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream" }
            forbidHeaders: ["X-Session-Id", "X-Timeout"]
        }
        initialResponseParams: { sessionId: "session4a2f", timeout: 30 }
        initialResponseShape: InitialHttpResponse
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                            # map(2)
                       69 73657373696f6e4964      #   text(9) "sessionId"
                       6b 73657373696f6e34613266  #   text(11) "session4a2f"
                       67 74696d656f7574          #   text(7) "timeout"
                       18 1e                      #   unsigned(30)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    scalarsEvent: { stringMember: "message after initial response", integerMember: 77 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "scalarsEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                                                  # map(2)
                       6c 737472696e674d656d626572                                      #   text(12) "stringMember"
                       78 1e                                                            #   text(30) "message after initial response"
                          6d65737361676520616674657220696e697469616c20726573706f6e7365
                       6d 696e74656765724d656d626572                                    #   text(13) "integerMember"
                       18 4d                                                            #   unsigned(77)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])

apply EventStreamInitialRequest @eventStreamTests([
    {
        id: "RpcV2CborEventStreamInitialRequest"
        documentation: """
            Non-stream input members are sent ahead of the stream. Under
            rpcv2Cbor the operation's @httpHeader bindings are ignored, so
            every non-stream input member travels in the CBOR payload of an
            initial-request event rather than in HTTP headers."""
        protocol: rpcv2Cbor
        initialRequestParams: { requestId: "request-5f1c", priority: 7 }
        initialRequest: {
            method: "POST"
            uri: "/service/RpcV2CborCorpusTests/operation/EventStreamInitialRequest"
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream", Accept: "application/cbor" }
            forbidHeaders: ["Content-Length", "X-Amz-Target", "X-Amzn-Target", "X-Request-Id", "X-Priority"]
        }
        initialRequestShape: InitialHttpRequest
        events: [
            {
                type: "request"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-request" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                              # map(2)
                       69 726571756573744964        #   text(9) "requestId"
                       6c 726571756573742d35663163  #   text(12) "request-5f1c"
                       68 7072696f72697479          #   text(8) "priority"
                       07                           #   unsigned(7)
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "request"
                params: {
                    sendMessage: { content: "after initial request" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "sendMessage" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                                # map(1)
                       67 636f6e74656e74                              #   text(7) "content"
                       75 616674657220696e697469616c2072657175657374  #   text(21) "after initial request"
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])

apply EventStreamDuplex @eventStreamTests([
    {
        id: "RpcV2CborEventStreamDuplex"
        documentation: """
            A duplex stream carries both initial messages: the input members
            go out in an initial-request event and the output members come
            back in an initial-response event, each ahead of their own
            stream's events. Accept and Content-Type are both the event stream
            media type because both directions stream."""
        protocol: rpcv2Cbor
        initialRequestParams: { requestId: "duplex-3ba9" }
        initialRequest: {
            method: "POST"
            uri: "/service/RpcV2CborCorpusTests/operation/EventStreamDuplex"
            headers: {
                "smithy-protocol": "rpc-v2-cbor"
                "Content-Type": "application/vnd.amazon.eventstream"
                Accept: "application/vnd.amazon.eventstream"
            }
            forbidHeaders: ["Content-Length", "X-Amz-Target", "X-Amzn-Target", "X-Request-Id"]
        }
        initialRequestShape: InitialHttpRequest
        initialResponseParams: { sessionId: "duplex-session-77" }
        initialResponse: {
            code: 200
            headers: { "smithy-protocol": "rpc-v2-cbor", "Content-Type": "application/vnd.amazon.eventstream" }
            forbidHeaders: ["X-Session-Id"]
        }
        initialResponseShape: InitialHttpResponse
        events: [
            {
                type: "request"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-request" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                            # map(1)
                       69 726571756573744964      #   text(9) "requestId"
                       6b 6475706c65782d33626139  #   text(11) "duplex-3ba9"
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "request"
                params: {
                    sendMessage: { content: "duplex outbound" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "sendMessage" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                    # map(1)
                       67 636f6e74656e74                  #   text(7) "content"
                       6f 6475706c6578206f7574626f756e64  #   text(15) "duplex outbound"
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "initial-response" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a1                                        # map(1)
                       69 73657373696f6e4964                  #   text(9) "sessionId"
                       71 6475706c65782d73657373696f6e2d3737  #   text(17) "duplex-session-77"
                    """
                bodyMediaType: "application/cbor"
            }
            {
                type: "response"
                params: {
                    scalarsEvent: { stringMember: "duplex inbound", integerMember: 88 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "scalarsEvent" }
                    ":content-type": { string: "application/cbor" }
                }
                body: #hex """
                    a2                                  # map(2)
                       6c 737472696e674d656d626572      #   text(12) "stringMember"
                       6e 6475706c657820696e626f756e64  #   text(14) "duplex inbound"
                       6d 696e74656765724d656d626572    #   text(13) "integerMember"
                       18 58                            #   unsigned(88)
                    """
                bodyMediaType: "application/cbor"
            }
        ]
    }
])
