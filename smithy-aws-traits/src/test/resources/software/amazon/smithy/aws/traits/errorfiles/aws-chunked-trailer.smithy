$version: "2.0"

namespace smithy.example

use aws.api#awsChunked
use aws.api#awsChunkedTrailer

// The trailer field name defaults to the member name, or can be set explicitly.
operation DownloadFile {
    output := {
        @required
        body: ChunkedBlob

        @trailer
        @awsChunkedTrailer
        checksum: String

        @trailer
        @awsChunkedTrailer(name: "x-amz-checksum-crc32")
        checksumCrc32: String
    }
}

// The trait is allowed in structures that aren't used by an operation.
structure Standalone {
    @required
    body: ChunkedBlob

    @trailer
    @awsChunkedTrailer
    checksum: String
}

@streaming
@awsChunked
blob ChunkedBlob
