$version: "2.1"

namespace smithy.example

structure Foo {
    list: [
        // a (change)
        String
    ]

    map: {
        // b (change)
        String: [
            // c (change)
            Integer
        ]
    }

    /// d (keep)
    string: String
}
