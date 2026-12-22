$version: "2.1"

namespace smithy.example

structure Foo {
    noComments: [String]

    list: [
        // a
        // b
        String
        // c
        // d
    ] // e

    map: {
        // f
        // g
        // h
        // i
        // j
        String: Integer
        // k
        // l
    }

    @required
    nestedList: {
        String: [
            // m
            Integer
        ]
    } = {}

    // n
    nestedMap: [
        // o
        {String: Integer}
    ]
}

operation GetFoo {
    input := {
        ids: [
            // p
            String
        ]
    }
}
