# Smithy Pattern

This module parses and analyzes the regular expressions of the `@pattern` trait.
It contains:

* A parser that accepts every pattern accepted by `java.util.regex.Pattern` on
  Java 8, an immutable AST, and a writer.
* Automata (`PatternDfa`), ReDoS analysis (`PatternAmbiguity`), and a rewriter
  that removes lookarounds and polynomial ambiguity (`PatternRewriter`).
* Validators that run when the module is on the classpath: `PatternRedos`, for
  patterns that can be slow in engines that backtrack, and `PatternPortability`,
  for constructs that the engines of Rust servers (the `regex` crate) and
  TypeScript servers (RE2) reject or read differently than Java.
* The `removePatternLookarounds` and `removePatternAmbiguity` transforms for
  smithy-build, also available as `PatternTransforms`.
