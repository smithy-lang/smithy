$version: "2.0"

namespace smithy.example

use aws.api#awsChunked
use aws.api#awsChunkedTrailer

// The trait requires the member to also be marked with the trailer trait.
structure MissingTrailer {
    @required
    body: ChunkedBlob

    @awsChunkedTrailer
    checksum: String
}

// The trait requires a sibling member that targets an aws-chunked blob.
structure NotAwsChunked {
    @required
    body: StreamingBlob

    @trailer
    @awsChunkedTrailer
    checksum: String
}

// The trailer field name must be a non-empty HTTP field name token.
structure InvalidNames {
    @required
    body: ChunkedBlob

    @trailer
    @awsChunkedTrailer(name: "")
    empty: String

    @trailer
    @awsChunkedTrailer(name: "x-amz checksum")
    space: String

    @trailer
    @awsChunkedTrailer(name: "a,b")
    comma: String

    @trailer
    @awsChunkedTrailer(name: "c:d")
    colon: String

    @trailer
    @awsChunkedTrailer(name: "e\r\nf")
    crlf: String
}

@streaming
@awsChunked
blob ChunkedBlob

@streaming
blob StreamingBlob
