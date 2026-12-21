$version: "2.0"

namespace smithy.example

use aws.api#awsChunked
use aws.api#awsChunkedTrailer

// Trailer field names must be case-insensitively unique, including names that
// default to the member name.
structure ConflictingNames {
    @required
    body: ChunkedBlob

    @trailer
    @awsChunkedTrailer
    checksum: String

    @trailer
    @awsChunkedTrailer(name: "Checksum")
    otherChecksum: String

    @trailer
    @awsChunkedTrailer(name: "x-amz-checksum-crc32")
    crc32: String

    @trailer
    @awsChunkedTrailer(name: "X-Amz-Checksum-CRC32")
    otherCrc32: String
}

@streaming
@awsChunked
blob ChunkedBlob
