$version: "2.1"

namespace smithy.example

structure Foo {
    list: [
        /// a (change)
        String
    ]

    map: {
        String /// b (change)
        : [
            /// c (change)
            Integer
        ]
    }

    /// d (keep)
    string: String
}
