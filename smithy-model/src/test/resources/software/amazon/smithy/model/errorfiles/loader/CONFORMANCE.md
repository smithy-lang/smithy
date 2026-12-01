# Conformance tests

The test cases in this directory are shared by the Java and Rust implementations of Smithy. Both implementations run them, so a change here can break either one.

The Rust conformance runner finds shared directories by looking for this file. Keep this file when you move or rename the directory. Put cases that only apply to the Java implementation in a module-specific test directory instead.
