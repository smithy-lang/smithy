$version: "2.0"

namespace smithy.example

use aws.api#awsChunked
use aws.api#awsChunkedTrailer
use aws.protocols#restXml

// The awsChunkedTrailer trait does not bind trailer members to the HTTP
// message, so the HttpPayload.UnboundTrailer event is still emitted when the
// protocol doesn't list the trailer trait in its protocol definition.
@restXml
service FileService {
    version: "2006-03-01"
    operations: [
        DownloadFile
    ]
}

@http(method: "GET", uri: "/files")
@readonly
operation DownloadFile {
    output := {
        @required
        @httpPayload
        body: ChunkedBlob

        @trailer
        @awsChunkedTrailer(name: "x-amz-checksum-crc32")
        checksumCrc32: String
    }
}

@streaming
@awsChunked
blob ChunkedBlob
