# Smithy specification

This package is the Smithy website, specification, and project documentation.


## Building

The Smithy docs are built using [Sphinx](https://www.sphinx-doc.org/en/master),
which requires python3.

Once you have python3 installed, you need to install the dependencies and local
modules:

```
make install
```

Then to build static output, run:

```
make html
```

To view the output, run:

```
make serve
```

## Lean reference models

The reference models share the Lake project in `docs/lean`. Run `lake build`
there with Elan installed. CI uses the same build and the toolchain pinned in
`docs/lean/lean-toolchain`. See the
[Lean installation guide](https://lean-lang.org/install/).

Add new modules under `docs/lean/Smithy/` with a matching `Smithy` namespace.
Lake discovers and checks those modules automatically. A guide can render a
model's source with Sphinx's `literalinclude` directive.
