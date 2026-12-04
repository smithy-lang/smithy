$version: "2"

namespace aws.protocoltests.restjson

use aws.protocols#restJson1
use aws.protocoltests.shared#DateTime
use smithy.test#InitialHttpRequest
use smithy.test#InitialHttpResponse
use smithy.test#eventStreamTests

@streaming
union EventStream {
    headers: HeadersEvent
    blobPayload: BlobPayloadEvent
    stringPayload: StringPayloadEvent
    structurePayload: StructurePayloadEvent
    unionPayload: UnionPayloadEvent
    headersAndExplicitPayload: HeadersAndExplicitPayloadEvent
    headersAndImplicitPayload: HeadersAndImplicitPayloadEvent
    error: ErrorEvent
}

structure HeadersEvent {
    @eventHeader
    booleanHeader: Boolean

    @eventHeader
    byteHeader: Byte

    @eventHeader
    shortHeader: Short

    @eventHeader
    intHeader: Integer

    @eventHeader
    longHeader: Long

    @eventHeader
    blobHeader: Blob

    @eventHeader
    stringHeader: String

    @eventHeader
    timestampHeader: DateTime
}

structure BlobPayloadEvent {
    @eventPayload
    payload: Blob
}

structure StringPayloadEvent {
    @eventPayload
    payload: String
}

structure StructurePayloadEvent {
    @eventPayload
    payload: PayloadStructure
}

structure PayloadStructure {
    structureMember: String
}

structure UnionPayloadEvent {
    @eventPayload
    payload: PayloadUnion
}

union PayloadUnion {
    unionMember: String
}

structure HeadersAndExplicitPayloadEvent {
    @eventHeader
    header: String

    @eventPayload
    payload: PayloadStructure
}

structure HeadersAndImplicitPayloadEvent {
    @eventHeader
    header: String

    payload: String
}

@error("client")
structure ErrorEvent {
    message: String
}

@eventStreamTests([
    {
        id: "BooleanHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { booleanHeader: true }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    b827d5ac                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "ByteHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { byteHeader: 1 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    byteHeader: { byte: 1 }
                }
                bytes: #hex """
                    00000049 00000039 6fc46d59                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 62797465486561646572 02 01                     # byteHeader = byte(1)
                    2854e68e                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "ShortHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { shortHeader: 2 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    shortHeader: { short: 2 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0b 73686f7274486561646572 03 0002                 # shortHeader = short(2)
                    f5113b0a                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "IntegerHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { intHeader: 3 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    intHeader: { integer: 3 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    09 696e74486561646572 04 00000003                 # intHeader = integer(3)
                    e5c94adb                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "LongHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { longHeader: 4294967294 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    longHeader: { long: 4294967294 }
                }
                bytes: #hex """
                    00000050 00000040 2bed5132                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 6c6f6e67486561646572 05 00000000fffffffe       # longHeader = long(4294967294)
                    e76777f2                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "BlobHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { blobHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    blobHeader: { blob: #b "foo" }
                }
                bytes: #hex """
                    0000004d 0000003d 9d290f80                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 626c6f62486561646572 06 0003 666f6f            # blobHeader = blob "foo"
                    9b1b6c63                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "StringHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { stringHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    stringHeader: { string: "foo" }
                }
                bytes: #hex """
                    0000004f 0000003f 09e73dcc                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    c53fb630                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "RestJsonEventStreamOversizedStringHeader"
        documentation: """
            String header values are limited to 2^15-1 (32767) bytes. This string is
            32768 single-byte ASCII characters, one byte over the limit, so
            implementations MUST fail to serialize the event rather than emitting a
            truncated or corrupt frame."""
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: {
                        stringHeader: "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
                    }
                }
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "RestJsonEventStreamMultibyteStringHeaderExceedsByteLimit"
        documentation: """
            String header values are limited to 2^15-1 (32767) bytes, measured as
            UTF-8 bytes, not characters. This string is 8192 four-byte emoji: 8192
            characters and 16384 UTF-16 code units, but 32768 UTF-8 bytes, one byte
            over the limit. An implementation that measures the limit in characters or
            UTF-16 units would serialize this header, so implementations MUST instead
            fail to serialize the event rather than emitting a truncated or corrupt
            frame."""
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: {
                        stringHeader: "😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀😀"
                    }
                }
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "TimestampHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { timestampHeader: "2024-10-31T14:15:14Z" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    timestampHeader: { timestamp: "2024-10-31T14:15:14Z" }
                }
                bytes: #hex """
                    00000055 00000045 93672acd                             # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74       # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273       # :event-type = "headers"
                    0f 74696d657374616d70486561646572 08 00000192e2ee3150  # timestampHeader = timestamp(1730384114000)
                    eae57712                                               # message CRC
                    """
            }
        ]
    }
    {
        id: "MultipleHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { booleanHeader: true, stringHeader: "foo", blobHeader: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                    stringHeader: { string: "foo" }
                    blobHeader: { blob: #b "bar" }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    0a 626c6f62486561646572 06 0003 626172            # blobHeader = blob "bar"
                    035dba3b                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "StringPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    stringPayload: { payload: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "stringPayload" }
                    ":content-type": { string: "text/plain" }
                }
                body: "foo"
                bodyMediaType: "text/plain"
                bytes: #hex """
                    00000060 0000004d f47d9509                                    # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74              # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000d 737472696e675061796c6f6164  # :event-type = "stringPayload"
                    0d 3a636f6e74656e742d74797065 07 000a 746578742f706c61696e    # :content-type = "text/plain"
                    666f6f                                                        # payload foo
                    46d442eb                                                      # message CRC
                    """
            }
        ]
    }
    {
        id: "BlobPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    blobPayload: { payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "blobPayload" }
                    ":content-type": { string: "application/octet-stream" }
                }
                body: "bar"
                bodyMediaType: "application/octet-stream"
                bytes: #hex """
                    0000006c 00000059 2b57ac75                                   # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74             # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000b 626c6f625061796c6f6164     # :event-type = "blobPayload"
                    0d 3a636f6e74656e742d74797065                                # :content-type
                       07 0018 6170706c69636174696f6e2f6f637465742d73747265616d  #   "application/octet-stream"
                    626172                                                       # payload bar
                    6fe67189                                                     # message CRC
                    """
            }
        ]
    }
    {
        id: "StructurePayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    structurePayload: {
                        payload: { structureMember: "foo" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "structurePayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"structureMember":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0b 3a6576656e742d74797065                           # :event-type
                       07 0010 7374727563747572655061796c6f6164         #   "structurePayload"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    7b227374727563747572654d656d626572223a22666f6f227d  # payload {"structureMember":"foo"}
                    adc21154                                            # message CRC
                    """
            }
        ]
    }
    {
        id: "UnionPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    unionPayload: {
                        payload: { unionMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "unionPayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"unionMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000077 00000052 abb5d36e                                  # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74            # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000c 756e696f6e5061796c6f6164  # :event-type = "unionPayload"
                    0d 3a636f6e74656e742d74797065                               # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                 #   "application/json"
                    7b22756e696f6e4d656d626572223a22626172227d                  # payload {"unionMember":"bar"}
                    c643303e                                                    # message CRC
                    """
            }
        ]
    }
    {
        id: "HeadersAndExplicitPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    369f297b                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "HeadersAndImplicitPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndImplicitPayload: { header: "foo", payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndImplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"payload":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000008d 0000006c 68508639                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e64496d706c696369745061796c6f6164  #   "headersAndImplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227061796c6f6164223a22626172227d                             # payload {"payload":"bar"}
                    79959b53                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "ServerErrorInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        expectation: {
            failure: { errorId: ErrorEvent }
        }
        appliesTo: "server"
    }
    {
        id: "ClientErrorInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        appliesTo: "client"
    }
    {
        id: "ServerUnexpectedErrorInput"
        documentation: "Servers must be able to handle structured, but unmodeled errors."
        protocol: restJson1
        events: [
            {
                type: "request"
                headers: {
                    ":message-type": { string: "error" }
                    ":error-code": { string: "internal-error" }
                    ":error-message": { string: "An unknown error occurred." }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                                       # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6572726f72                 # :message-type = "error"
                    0b 3a6572726f722d636f6465                                        # :error-code
                       07 000e 696e7465726e616c2d6572726f72                          #   "internal-error"
                    0e 3a6572726f722d6d657373616765                                  # :error-message
                       07 001a 416e20756e6b6e6f776e206572726f72206f636375727265642e  #   "An unknown error occurred."
                    24ba7d2d                                                         # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "MissingMessageTypeInput"
        documentation: "Servers must reject events that don't contain a :message-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                                     # total length, headers length, prelude CRC
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    f0b7b126                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "MalformedMessageTypeInput"
        documentation: "Servers must reject events that contain a malformed :message-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { blob: #b "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 06 0005 6576656e74               # :message-type = blob "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    5c1d7f35                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "MissingEventTypeInput"
        documentation: "Servers must reject message events that don't contain an :event-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000006d 00000044 7531e91c                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    06 686561646572 07 0003 666f6f                      # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d  # payload {"structureMember":"bar"}
                    ae2cb41a                                            # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "MalformedEventTypeInput"
        documentation: "Servers must reject message events that contain a malformed :event-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { blob: #b "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       06 0019 68656164657273416e644578706c696369745061796c6f6164  #   blob "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    c3fa28b9                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
])
@http(method: "POST", uri: "/InputStream")
operation InputStream {
    input := {
        @httpPayload
        stream: EventStream
    }
}

@eventStreamTests([
    {
        id: "BooleanHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { booleanHeader: true }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    b827d5ac                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "ByteHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { byteHeader: 1 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    byteHeader: { byte: 1 }
                }
                bytes: #hex """
                    00000049 00000039 6fc46d59                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 62797465486561646572 02 01                     # byteHeader = byte(1)
                    2854e68e                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "ShortHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { shortHeader: 2 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    shortHeader: { short: 2 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0b 73686f7274486561646572 03 0002                 # shortHeader = short(2)
                    f5113b0a                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "IntegerHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { intHeader: 3 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    intHeader: { integer: 3 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    09 696e74486561646572 04 00000003                 # intHeader = integer(3)
                    e5c94adb                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "LongHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { longHeader: 4294967294 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    longHeader: { long: 4294967294 }
                }
                bytes: #hex """
                    00000050 00000040 2bed5132                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 6c6f6e67486561646572 05 00000000fffffffe       # longHeader = long(4294967294)
                    e76777f2                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "BlobHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { blobHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    blobHeader: { blob: #b "foo" }
                }
                bytes: #hex """
                    0000004d 0000003d 9d290f80                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 626c6f62486561646572 06 0003 666f6f            # blobHeader = blob "foo"
                    9b1b6c63                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "StringHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { stringHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    stringHeader: { string: "foo" }
                }
                bytes: #hex """
                    0000004f 0000003f 09e73dcc                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    c53fb630                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "TimestampHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { timestampHeader: "2024-10-31T14:15:14Z" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    timestampHeader: { timestamp: "2024-10-31T14:15:14Z" }
                }
                bytes: #hex """
                    00000055 00000045 93672acd                             # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74       # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273       # :event-type = "headers"
                    0f 74696d657374616d70486561646572 08 00000192e2ee3150  # timestampHeader = timestamp(1730384114000)
                    eae57712                                               # message CRC
                    """
            }
        ]
    }
    {
        id: "MultipleHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { booleanHeader: true, stringHeader: "foo", blobHeader: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                    stringHeader: { string: "foo" }
                    blobHeader: { blob: #b "bar" }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    0a 626c6f62486561646572 06 0003 626172            # blobHeader = blob "bar"
                    035dba3b                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "StringPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    stringPayload: { payload: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "stringPayload" }
                    ":content-type": { string: "text/plain" }
                }
                body: "foo"
                bodyMediaType: "text/plain"
                bytes: #hex """
                    00000060 0000004d f47d9509                                    # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74              # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000d 737472696e675061796c6f6164  # :event-type = "stringPayload"
                    0d 3a636f6e74656e742d74797065 07 000a 746578742f706c61696e    # :content-type = "text/plain"
                    666f6f                                                        # payload foo
                    46d442eb                                                      # message CRC
                    """
            }
        ]
    }
    {
        id: "BlobPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    blobPayload: { payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "blobPayload" }
                    ":content-type": { string: "application/octet-stream" }
                }
                body: "bar"
                bodyMediaType: "application/octet-stream"
                bytes: #hex """
                    0000006c 00000059 2b57ac75                                   # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74             # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000b 626c6f625061796c6f6164     # :event-type = "blobPayload"
                    0d 3a636f6e74656e742d74797065                                # :content-type
                       07 0018 6170706c69636174696f6e2f6f637465742d73747265616d  #   "application/octet-stream"
                    626172                                                       # payload bar
                    6fe67189                                                     # message CRC
                    """
            }
        ]
    }
    {
        id: "StructurePayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    structurePayload: {
                        payload: { structureMember: "foo" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "structurePayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"structureMember":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0b 3a6576656e742d74797065                           # :event-type
                       07 0010 7374727563747572655061796c6f6164         #   "structurePayload"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    7b227374727563747572654d656d626572223a22666f6f227d  # payload {"structureMember":"foo"}
                    adc21154                                            # message CRC
                    """
            }
        ]
    }
    {
        id: "UnionPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    unionPayload: {
                        payload: { unionMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "unionPayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"unionMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000077 00000052 abb5d36e                                  # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74            # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000c 756e696f6e5061796c6f6164  # :event-type = "unionPayload"
                    0d 3a636f6e74656e742d74797065                               # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                 #   "application/json"
                    7b22756e696f6e4d656d626572223a22626172227d                  # payload {"unionMember":"bar"}
                    c643303e                                                    # message CRC
                    """
            }
        ]
    }
    {
        id: "HeadersAndExplicitPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    369f297b                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "HeadersAndImplicitPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndImplicitPayload: { header: "foo", payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndImplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"payload":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000008d 0000006c 68508639                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e64496d706c696369745061796c6f6164  #   "headersAndImplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227061796c6f6164223a22626172227d                             # payload {"payload":"bar"}
                    79959b53                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "ServerErrorOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        appliesTo: "server"
    }
    {
        id: "ClientErrorOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        expectation: {
            failure: { errorId: ErrorEvent }
        }
        appliesTo: "client"
    }
    {
        id: "ClientUnexpectedErrorOutput"
        documentation: "Clients must be able to handle structured, but unmodeled errors."
        protocol: restJson1
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "error" }
                    ":error-code": { string: "internal-error" }
                    ":error-message": { string: "An unknown error occurred." }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                                       # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6572726f72                 # :message-type = "error"
                    0b 3a6572726f722d636f6465                                        # :error-code
                       07 000e 696e7465726e616c2d6572726f72                          #   "internal-error"
                    0e 3a6572726f722d6d657373616765                                  # :error-message
                       07 001a 416e20756e6b6e6f776e206572726f72206f636375727265642e  #   "An unknown error occurred."
                    24ba7d2d                                                         # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "MissingMessageTypeOutput"
        documentation: "Clients must reject events that don't contain a :message-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                                     # total length, headers length, prelude CRC
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    f0b7b126                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "MalformedMessageTypeOutput"
        documentation: "Client must reject events that contain a malformed :message-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { blob: #b "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 06 0005 6576656e74               # :message-type = blob "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    5c1d7f35                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "MissingEventTypeOutput"
        documentation: "Clients must reject message events that don't contain an :event-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000006d 00000044 7531e91c                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    06 686561646572 07 0003 666f6f                      # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d  # payload {"structureMember":"bar"}
                    ae2cb41a                                            # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "MalformedEventTypeOutput"
        documentation: "Clients must reject message events that contain a malformed :event-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { blob: #b "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       06 0019 68656164657273416e644578706c696369745061796c6f6164  #   blob "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    c3fa28b9                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "ModeledProtocolError"
        protocol: restJson1
        initialResponse: {
            code: 500
            headers: { "Content-Type": "application/json", "X-Amzn-Errortype": "ServiceUnavailableError" }
            body: """
                {"message": "foo"}"""
            bodyMediaType: "application/json"
        }
        initialResponseShape: InitialHttpResponse
        expectation: {
            failure: { errorId: ServiceUnavailableError }
        }
        appliesTo: "client"
    }
    {
        id: "UnmodeledProtocolError"
        protocol: restJson1
        initialResponse: {
            code: 500
            headers: { "Content-Type": "text/plain" }
            body: "service unavailable"
            bodyMediaType: "text/plain"
        }
        initialResponseShape: InitialHttpResponse
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
])
@http(method: "POST", uri: "/OutputStream")
operation OutputStream {
    output := {
        @httpPayload
        stream: EventStream
    }

    errors: [
        ServiceUnavailableError
    ]
}

@error("server")
@httpError(500)
structure ServiceUnavailableError {
    message: String
}

@eventStreamTests([
    {
        id: "DuplexBooleanHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { booleanHeader: true }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    b827d5ac                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexByteHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { byteHeader: 1 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    byteHeader: { byte: 1 }
                }
                bytes: #hex """
                    00000049 00000039 6fc46d59                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 62797465486561646572 02 01                     # byteHeader = byte(1)
                    2854e68e                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexShortHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { shortHeader: 2 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    shortHeader: { short: 2 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0b 73686f7274486561646572 03 0002                 # shortHeader = short(2)
                    f5113b0a                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexIntegerHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { intHeader: 3 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    intHeader: { integer: 3 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    09 696e74486561646572 04 00000003                 # intHeader = integer(3)
                    e5c94adb                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexLongHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { longHeader: 4294967294 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    longHeader: { long: 4294967294 }
                }
                bytes: #hex """
                    00000050 00000040 2bed5132                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 6c6f6e67486561646572 05 00000000fffffffe       # longHeader = long(4294967294)
                    e76777f2                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexBlobHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { blobHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    blobHeader: { blob: #b "foo" }
                }
                bytes: #hex """
                    0000004d 0000003d 9d290f80                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 626c6f62486561646572 06 0003 666f6f            # blobHeader = blob "foo"
                    9b1b6c63                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexStringHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { stringHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    stringHeader: { string: "foo" }
                }
                bytes: #hex """
                    0000004f 0000003f 09e73dcc                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    c53fb630                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexTimestampHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { timestampHeader: "2024-10-31T14:15:14Z" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    timestampHeader: { timestamp: "2024-10-31T14:15:14Z" }
                }
                bytes: #hex """
                    00000055 00000045 93672acd                             # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74       # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273       # :event-type = "headers"
                    0f 74696d657374616d70486561646572 08 00000192e2ee3150  # timestampHeader = timestamp(1730384114000)
                    eae57712                                               # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexMultipleHeaderInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { booleanHeader: true, stringHeader: "foo", blobHeader: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                    stringHeader: { string: "foo" }
                    blobHeader: { blob: #b "bar" }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    0a 626c6f62486561646572 06 0003 626172            # blobHeader = blob "bar"
                    035dba3b                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexStringPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    stringPayload: { payload: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "stringPayload" }
                    ":content-type": { string: "text/plain" }
                }
                body: "foo"
                bodyMediaType: "text/plain"
                bytes: #hex """
                    00000060 0000004d f47d9509                                    # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74              # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000d 737472696e675061796c6f6164  # :event-type = "stringPayload"
                    0d 3a636f6e74656e742d74797065 07 000a 746578742f706c61696e    # :content-type = "text/plain"
                    666f6f                                                        # payload foo
                    46d442eb                                                      # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexBlobPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    blobPayload: { payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "blobPayload" }
                    ":content-type": { string: "application/octet-stream" }
                }
                body: "bar"
                bodyMediaType: "application/octet-stream"
                bytes: #hex """
                    0000006c 00000059 2b57ac75                                   # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74             # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000b 626c6f625061796c6f6164     # :event-type = "blobPayload"
                    0d 3a636f6e74656e742d74797065                                # :content-type
                       07 0018 6170706c69636174696f6e2f6f637465742d73747265616d  #   "application/octet-stream"
                    626172                                                       # payload bar
                    6fe67189                                                     # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexStructurePayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    structurePayload: {
                        payload: { structureMember: "foo" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "structurePayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"structureMember":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0b 3a6576656e742d74797065                           # :event-type
                       07 0010 7374727563747572655061796c6f6164         #   "structurePayload"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    7b227374727563747572654d656d626572223a22666f6f227d  # payload {"structureMember":"foo"}
                    adc21154                                            # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexUnionPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    unionPayload: {
                        payload: { unionMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "unionPayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"unionMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000077 00000052 abb5d36e                                  # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74            # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000c 756e696f6e5061796c6f6164  # :event-type = "unionPayload"
                    0d 3a636f6e74656e742d74797065                               # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                 #   "application/json"
                    7b22756e696f6e4d656d626572223a22626172227d                  # payload {"unionMember":"bar"}
                    c643303e                                                    # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexHeadersAndExplicitPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    369f297b                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexHeadersAndImplicitPayloadInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndImplicitPayload: { header: "foo", payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndImplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"payload":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000008d 0000006c 68508639                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e64496d706c696369745061796c6f6164  #   "headersAndImplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227061796c6f6164223a22626172227d                             # payload {"payload":"bar"}
                    79959b53                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexServerErrorInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        expectation: {
            failure: { errorId: ErrorEvent }
        }
        appliesTo: "server"
    }
    {
        id: "DuplexClientErrorInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        appliesTo: "client"
    }
    {
        id: "DuplexServerUnexpectedErrorInput"
        documentation: "Servers must be able to handle structured, but unmodeled errors."
        protocol: restJson1
        events: [
            {
                type: "request"
                headers: {
                    ":message-type": { string: "error" }
                    ":error-code": { string: "internal-error" }
                    ":error-message": { string: "An unknown error occurred." }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                                       # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6572726f72                 # :message-type = "error"
                    0b 3a6572726f722d636f6465                                        # :error-code
                       07 000e 696e7465726e616c2d6572726f72                          #   "internal-error"
                    0e 3a6572726f722d6d657373616765                                  # :error-message
                       07 001a 416e20756e6b6e6f776e206572726f72206f636375727265642e  #   "An unknown error occurred."
                    24ba7d2d                                                         # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "DuplexMissingMessageTypeInput"
        documentation: "Servers must reject events that don't contain a :message-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                                     # total length, headers length, prelude CRC
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    f0b7b126                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "DuplexMalformedMessageTypeInput"
        documentation: "Servers must reject events that contain a malformed :message-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { blob: #b "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 06 0005 6576656e74               # :message-type = blob "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    5c1d7f35                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "DuplexMissingEventTypeInput"
        documentation: "Servers must reject message events that don't contain an :event-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000006d 00000044 7531e91c                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    06 686561646572 07 0003 666f6f                      # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d  # payload {"structureMember":"bar"}
                    ae2cb41a                                            # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "DuplexMalformedEventTypeInput"
        documentation: "Servers must reject message events that contain a malformed :event-type header."
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { blob: #b "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       06 0019 68656164657273416e644578706c696369745061796c6f6164  #   blob "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    c3fa28b9                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "DuplexBooleanHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { booleanHeader: true }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    b827d5ac                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexByteHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { byteHeader: 1 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    byteHeader: { byte: 1 }
                }
                bytes: #hex """
                    00000049 00000039 6fc46d59                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 62797465486561646572 02 01                     # byteHeader = byte(1)
                    2854e68e                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexShortHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { shortHeader: 2 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    shortHeader: { short: 2 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0b 73686f7274486561646572 03 0002                 # shortHeader = short(2)
                    f5113b0a                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexIntegerHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { intHeader: 3 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    intHeader: { integer: 3 }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    09 696e74486561646572 04 00000003                 # intHeader = integer(3)
                    e5c94adb                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexLongHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { longHeader: 4294967294 }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    longHeader: { long: 4294967294 }
                }
                bytes: #hex """
                    00000050 00000040 2bed5132                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 6c6f6e67486561646572 05 00000000fffffffe       # longHeader = long(4294967294)
                    e76777f2                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexBlobHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { blobHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    blobHeader: { blob: #b "foo" }
                }
                bytes: #hex """
                    0000004d 0000003d 9d290f80                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0a 626c6f62486561646572 06 0003 666f6f            # blobHeader = blob "foo"
                    9b1b6c63                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexStringHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { stringHeader: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    stringHeader: { string: "foo" }
                }
                bytes: #hex """
                    0000004f 0000003f 09e73dcc                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    c53fb630                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexTimestampHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { timestampHeader: "2024-10-31T14:15:14Z" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    timestampHeader: { timestamp: "2024-10-31T14:15:14Z" }
                }
                bytes: #hex """
                    00000055 00000045 93672acd                             # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74       # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273       # :event-type = "headers"
                    0f 74696d657374616d70486561646572 08 00000192e2ee3150  # timestampHeader = timestamp(1730384114000)
                    eae57712                                               # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexMultipleHeaderOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headers: { booleanHeader: true, stringHeader: "foo", blobHeader: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                    stringHeader: { string: "foo" }
                    blobHeader: { blob: #b "bar" }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    0c 737472696e67486561646572 07 0003 666f6f        # stringHeader = "foo"
                    0a 626c6f62486561646572 06 0003 626172            # blobHeader = blob "bar"
                    035dba3b                                          # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexStringPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    stringPayload: { payload: "foo" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "stringPayload" }
                    ":content-type": { string: "text/plain" }
                }
                body: "foo"
                bodyMediaType: "text/plain"
                bytes: #hex """
                    00000060 0000004d f47d9509                                    # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74              # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000d 737472696e675061796c6f6164  # :event-type = "stringPayload"
                    0d 3a636f6e74656e742d74797065 07 000a 746578742f706c61696e    # :content-type = "text/plain"
                    666f6f                                                        # payload foo
                    46d442eb                                                      # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexBlobPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    blobPayload: { payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "blobPayload" }
                    ":content-type": { string: "application/octet-stream" }
                }
                body: "bar"
                bodyMediaType: "application/octet-stream"
                bytes: #hex """
                    0000006c 00000059 2b57ac75                                   # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74             # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000b 626c6f625061796c6f6164     # :event-type = "blobPayload"
                    0d 3a636f6e74656e742d74797065                                # :content-type
                       07 0018 6170706c69636174696f6e2f6f637465742d73747265616d  #   "application/octet-stream"
                    626172                                                       # payload bar
                    6fe67189                                                     # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexStructurePayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    structurePayload: {
                        payload: { structureMember: "foo" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "structurePayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"structureMember":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0b 3a6576656e742d74797065                           # :event-type
                       07 0010 7374727563747572655061796c6f6164         #   "structurePayload"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    7b227374727563747572654d656d626572223a22666f6f227d  # payload {"structureMember":"foo"}
                    adc21154                                            # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexUnionPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    unionPayload: {
                        payload: { unionMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "unionPayload" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"unionMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000077 00000052 abb5d36e                                  # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74            # :message-type = "event"
                    0b 3a6576656e742d74797065 07 000c 756e696f6e5061796c6f6164  # :event-type = "unionPayload"
                    0d 3a636f6e74656e742d74797065                               # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                 #   "application/json"
                    7b22756e696f6e4d656d626572223a22626172227d                  # payload {"unionMember":"bar"}
                    c643303e                                                    # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexHeadersAndExplicitPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    369f297b                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexHeadersAndImplicitPayloadOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndImplicitPayload: { header: "foo", payload: "bar" }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headersAndImplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"payload":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000008d 0000006c 68508639                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e64496d706c696369745061796c6f6164  #   "headersAndImplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227061796c6f6164223a22626172227d                             # payload {"payload":"bar"}
                    79959b53                                                       # message CRC
                    """
            }
        ]
    }
    {
        id: "DuplexServerErrorOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        appliesTo: "server"
    }
    {
        id: "DuplexClientErrorOutput"
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    error: { message: "foo" }
                }
                headers: {
                    ":message-type": { string: "exception" }
                    ":exception-type": { string: "error" }
                    ":content-type": { string: "application/json" }
                }
                body: """
                    {"message":"foo"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000074 00000053 9b129928                                # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0009 657863657074696f6e  # :message-type = "exception"
                    0f 3a657863657074696f6e2d74797065 07 0005 6572726f72      # :exception-type = "error"
                    0d 3a636f6e74656e742d74797065                             # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e               #   "application/json"
                    7b226d657373616765223a22666f6f227d                        # payload {"message":"foo"}
                    3b9ad52f                                                  # message CRC
                    """
            }
        ]
        expectation: {
            failure: { errorId: ErrorEvent }
        }
        appliesTo: "client"
    }
    {
        id: "DuplexClientUnexpectedErrorOutput"
        documentation: "Clients must be able to handle structured, but unmodeled errors."
        protocol: restJson1
        events: [
            {
                type: "response"
                headers: {
                    ":message-type": { string: "error" }
                    ":error-code": { string: "internal-error" }
                    ":error-message": { string: "An unknown error occurred." }
                }
                bytes: #hex """
                    0000006f 0000005f 85947390                                       # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6572726f72                 # :message-type = "error"
                    0b 3a6572726f722d636f6465                                        # :error-code
                       07 000e 696e7465726e616c2d6572726f72                          #   "internal-error"
                    0e 3a6572726f722d6d657373616765                                  # :error-message
                       07 001a 416e20756e6b6e6f776e206572726f72206f636375727265642e  #   "An unknown error occurred."
                    24ba7d2d                                                         # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "DuplexMissingMessageTypeOutput"
        documentation: "Clients must reject events that don't contain a :message-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000007f 00000056 9ca85cb6                                     # total length, headers length, prelude CRC
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    f0b7b126                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "DuplexMalformedMessageTypeOutput"
        documentation: "Client must reject events that contain a malformed :message-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { blob: #b "event" }
                    ":event-type": { string: "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 06 0005 6576656e74               # :message-type = blob "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       07 0019 68656164657273416e644578706c696369745061796c6f6164  #   "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    5c1d7f35                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "DuplexMissingEventTypeOutput"
        documentation: "Clients must reject message events that don't contain an :event-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    0000006d 00000044 7531e91c                          # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74    # :message-type = "event"
                    0d 3a636f6e74656e742d74797065                       # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e         #   "application/json"
                    06 686561646572 07 0003 666f6f                      # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d  # payload {"structureMember":"bar"}
                    ae2cb41a                                            # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
    {
        id: "DuplexMalformedEventTypeOutput"
        documentation: "Clients must reject message events that contain a malformed :event-type header."
        protocol: restJson1
        events: [
            {
                type: "response"
                params: {
                    headersAndExplicitPayload: {
                        header: "foo"
                        payload: { structureMember: "bar" }
                    }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { blob: #b "headersAndExplicitPayload" }
                    ":content-type": { string: "application/json" }
                    header: { string: "foo" }
                }
                body: """
                    {"structureMember":"bar"}"""
                bodyMediaType: "application/json"
                bytes: #hex """
                    00000095 0000006c 38c05a7a                                     # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74               # :message-type = "event"
                    0b 3a6576656e742d74797065                                      # :event-type
                       06 0019 68656164657273416e644578706c696369745061796c6f6164  #   blob "headersAndExplicitPayload"
                    0d 3a636f6e74656e742d74797065                                  # :content-type
                       07 0010 6170706c69636174696f6e2f6a736f6e                    #   "application/json"
                    06 686561646572 07 0003 666f6f                                 # header = "foo"
                    7b227374727563747572654d656d626572223a22626172227d             # payload {"structureMember":"bar"}
                    c3fa28b9                                                       # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
])
@http(method: "POST", uri: "/DuplexStream")
operation DuplexStream {
    input := {
        @httpPayload
        stream: EventStream
    }

    output := {
        @httpPayload
        stream: EventStream
    }
}

@eventStreamTests([
    {
        id: "InitialRequestInput"
        protocol: restJson1
        initialRequestParams: { initialRequestMember: "foo" }
        initialRequest: {
            method: "POST"
            uri: "/InputStreamWithInitialRequest"
            headers: { "initial-request-member": "foo" }
        }
        initialRequestShape: InitialHttpRequest
    }
    {
        id: "MissingRequiredInitialRequestInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { booleanHeader: true }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    b827d5ac                                          # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
])
@http(method: "POST", uri: "/InputStreamWithInitialRequest")
operation InputStreamWithInitialRequest {
    input := {
        @httpHeader("initial-request-member")
        @required
        initialRequestMember: String

        @httpPayload
        stream: EventStream
    }
}

@eventStreamTests([
    {
        id: "InitialResponseOutput"
        protocol: restJson1
        initialResponseParams: { initialResponseMember: "foo" }
        initialResponse: {
            code: 200
            headers: { "initial-response-member": "foo" }
        }
        initialResponseShape: InitialHttpResponse
    }
])
@http(method: "POST", uri: "/OutputStreamWithInitialResponse")
operation OutputStreamWithInitialResponse {
    output := {
        @httpHeader("initial-response-member")
        @required
        initialResponseMember: String

        @httpPayload
        stream: EventStream
    }
}

@eventStreamTests([
    {
        id: "DuplexInitialRequestInput"
        protocol: restJson1
        initialRequestParams: { initialRequestMember: "foo" }
        initialRequest: {
            method: "POST"
            uri: "/DuplexStreamWithInitialMessages"
            headers: { "initial-request-member": "foo" }
        }
        initialRequestShape: InitialHttpRequest
    }
    {
        id: "DuplexMissingRequiredInitialRequestInput"
        protocol: restJson1
        events: [
            {
                type: "request"
                params: {
                    headers: { booleanHeader: true }
                }
                headers: {
                    ":message-type": { string: "event" }
                    ":event-type": { string: "headers" }
                    booleanHeader: { boolean: true }
                }
                bytes: #hex """
                    0000004b 0000003b fb0a5f15                        # total length, headers length, prelude CRC
                    0d 3a6d6573736167652d74797065 07 0005 6576656e74  # :message-type = "event"
                    0b 3a6576656e742d74797065 07 0007 68656164657273  # :event-type = "headers"
                    0d 626f6f6c65616e486561646572 00                  # booleanHeader = true
                    b827d5ac                                          # message CRC
                    """
            }
        ]
        expectation: {
            failure: {}
        }
        appliesTo: "server"
    }
    {
        id: "DuplexInitialResponseOutput"
        protocol: restJson1
        initialResponseParams: { initialResponseMember: "foo" }
        initialResponse: {
            code: 200
            headers: { "initial-response-member": "foo" }
        }
        initialResponseShape: InitialHttpResponse
    }
    {
        id: "DuplexModeledProtocolError"
        protocol: restJson1
        initialResponse: {
            code: 500
            headers: { "Content-Type": "application/json", "X-Amzn-Errortype": "ServiceUnavailableError" }
            body: """
                {"message": "foo"}"""
            bodyMediaType: "application/json"
        }
        initialResponseShape: InitialHttpResponse
        expectation: {
            failure: { errorId: ServiceUnavailableError }
        }
        appliesTo: "client"
    }
    {
        id: "DuplexUnmodeledProtocolError"
        protocol: restJson1
        initialResponse: {
            code: 500
            headers: { "Content-Type": "text/plain" }
            body: "service unavailable"
            bodyMediaType: "text/plain"
        }
        initialResponseShape: InitialHttpResponse
        expectation: {
            failure: {}
        }
        appliesTo: "client"
    }
])
@http(method: "POST", uri: "/DuplexStreamWithInitialMessages")
operation DuplexStreamWithInitialMessages {
    input := {
        @httpHeader("initial-request-member")
        @required
        initialRequestMember: String

        @httpPayload
        stream: EventStream
    }

    output := {
        @httpHeader("initial-response-member")
        @required
        initialResponseMember: String

        @httpPayload
        stream: EventStream
    }

    errors: [
        ServiceUnavailableError
    ]
}

@http(method: "POST", uri: "/DuplexStreamWithDistinctStreams")
operation DuplexStreamWithDistinctStreams {
    input := {
        @httpPayload
        stream: EventStream
    }

    output := {
        @httpPayload
        stream: SingletonEventStream
    }
}

union SingletonEventStream {
    singleton: SingletonEvent
}

structure SingletonEvent {
    value: String
}
