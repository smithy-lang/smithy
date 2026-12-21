===================
Validating Patterns
===================

This guide describes the validators for :ref:`pattern traits <pattern-trait>`
in the ``smithy-pattern`` package, and the transforms that rewrite patterns.

Smithy accepts every pattern that Java's ``java.util.regex`` accepts. Servers
validate strings with the pattern (clients do not, so the owner of the service
can change it without breaking them), and each server uses the regular
expression engine of its language:

* Java servers use ``java.util.regex``.
* Rust servers use the `regex crate`_, which does not backtrack.
* TypeScript servers use `RE2`_, which does not backtrack either.

A pattern can be slow to reject a string in Java, fail to compile in Rust or
TypeScript, or accept different strings in each of them. The validators in
``smithy-pattern`` report those patterns.


------------
Installation
------------

The validators run for every model when the ``smithy-pattern`` package is on
the classpath. The following example adds it to a Smithy project:

.. tab:: Smithy CLI

    .. code-block:: json
        :caption: smithy-build.json

        {
            "...": "...",
            "maven": {
                "dependencies": [
                    "software.amazon.smithy:smithy-pattern:__smithy_version__"
                ]
            },
            "...": "..."
        }

.. tab:: Gradle

    .. tab:: Kotlin

        .. code-block:: kotlin
            :caption: build.gradle.kts

            dependencies {
                ...
                implementation("software.amazon.smithy:smithy-pattern:__smithy_version__")
            }

    .. tab:: Groovy

        .. code-block:: groovy
            :caption: build.gradle

            dependencies {
                ...
                implementation 'software.amazon.smithy:smithy-pattern:__smithy_version__'
            }

Each kind of construct is reported once per pattern, at its first use, with an
event ID made of the name of the validator and of the construct, like
``PatternPortability.Lookahead``. Use a :ref:`suppression
<suppressions-metadata>` to ignore one kind of event, or the
``severityOverrides`` metadata to raise its severity.

.. code-block:: smithy

    $version: "2"

    metadata suppressions = [
        {
            id: "PatternPortability.Dot"
            namespace: "*"
            reason: "Line terminators are never in these strings."
        }
    ]


.. _PatternRedos:

------------
PatternRedos
------------

Reports patterns that can take more than linear time to reject a string in an
engine that backtracks, like Java's. This is known as a regular expression
denial of service (ReDoS): models are public, so the pattern tells an attacker
which strings are slow, and a short string can keep a thread busy.

This only matters for Java servers. The `regex crate`_ of Rust servers and
`RE2`_ of TypeScript servers do not backtrack, so these patterns are not slow
there.

.. list-table::
    :header-rows: 1
    :widths: 25 15 60

    * - Event ID
      - Severity
      - Description
    * - ``PatternRedos.Exponential``
      - WARNING
      - The time can grow exponentially with the length of the string, like
        for ``^(a+)+$``. A few dozen characters can be enough.
    * - ``PatternRedos.Polynomial``
      - WARNING
      - The time can grow as the square or more of the length of the string,
        like for ``^a*a*$``, or for ``a+$``, which is tried from every
        position. The message gives the number of paths that an engine
        follows at once for strings of 100 and 1,000 characters.
    * - ``PatternRedos.ManyPaths``
      - WARNING
      - The number of ways to match does not grow with the length, but it is
        so big, like for ``^(?:[a-z]{1,10}){1,10}$``, that a string can take
        seconds to reject.
    * - ``PatternRedos.NotAnalyzed``
      - NOTE
      - The pattern has a construct that cannot be analyzed, is too big, is
        nested too deeply, or uses syntax newer than Java 8.

An exponential or polynomial pattern is a NOTE when the maximum of the
:ref:`length trait <length-trait>` keeps the work of the engine small (below
ten million steps, a few tens of milliseconds in Java 8), since it is only a
risk if the limit grows. The length trait of a member replaces the
one of its target, and a pattern on a shape that members target is checked
with the longest limit of the shape and of those members. The engine runs the
body of a lookahead again at each position where it reaches it, so
``(?=.*[0-9])`` in a pattern that is not anchored at the start is polynomial. The analysis is exact for
the patterns it can represent, and uses heuristics for backreferences, atomic
groups, large counts, lookaheads in loops and the length limit. A message that depends on a
heuristic says so. For example, counts above 32 are analyzed as loops, so
``^[a-z]{1,64}[a-z0-9]{1,64}$`` is reported as polynomial although the counts
bound its cost.

Rewriting the pattern so that each part has one way to match removes the risk,
for example ``[^/]+/.+`` instead of ``.+/.+`` when the first part cannot have a
``/``. The :ref:`removePatternAmbiguity` transform can do it for polynomial
and exponential patterns, but its patterns are often longer and harder to
read.


.. _PatternPortability:

------------------
PatternPortability
------------------

Reports constructs that the engines of Rust servers (the ``regex`` crate) and
TypeScript servers (RE2) reject, or read differently than Java. A pattern that
an engine rejects fails when the server validates a string, and a pattern that
an engine reads differently accepts other strings than the Java server. Both
are a WARNING. Differences that only affect line terminators, non-ASCII
characters, or case folding are a NOTE.

.. list-table::
    :header-rows: 1
    :widths: 35 15 50

    * - Event ID
      - Severity
      - Description
    * - ``Lookahead``, ``NegativeLookahead``, ``Lookbehind``,
        ``NegativeLookbehind``, ``Backreference``, ``AtomicGroup``
      - WARNING
      - Rejected by both, since they do not backtrack. The
        :ref:`removePatternLookarounds` transform can rewrite most patterns
        without lookarounds.
    * - ``LineBreak``, ``InputEndBeforeTerminatorAnchor``,
        ``LastMatchAnchor``, ``EscapeEscape``, ``JavaSpaceClass``,
        ``UnixLinesFlag``, ``SurrogateCodePoint``
      - WARNING
      - ``\R``, ``\Z``, ``\G``, ``\e``, ``\h``, ``\H``, ``\V``, the flag
        ``d`` (also as ``(?-d)``), and code points between U+D800 and U+DFFF are rejected by both,
        or never match in RE2.
    * - ``NonAsciiEscape``
      - WARNING
      - Both reject an escape of a character that is not ASCII, like ``\é``,
        which Java reads as the character.
    * - ``NamedCharacter``, ``GraphemeCluster``, ``GraphemeBoundary``
      - WARNING
      - ``\N{...}`` and ``\X`` are rejected by both and by Java 8, and
        ``\b{g}`` by the ``regex`` crate and Java 8, while RE2 reads it as
        ``\b`` and the text ``{g}``. The validators only read the syntax of
        Java 8, so such a pattern is not checked further.
    * - ``LargeCount``, ``LargeNestedCount``
      - WARNING
      - RE2 rejects counts above 1000, like ``{1,1024}``, and nested counts
        whose product is above 1000, like ``(?:a{500}){3}``. Use the length
        trait for the length, and a loop like ``*`` in the pattern.
    * - ``TooBigForRust``
      - WARNING
      - The ``regex`` crate compiles each copy of a counted part, and rejects
        patterns bigger than 10 MB, like ``^[\w-]{1,2048}$``, whose ``\w`` is
        Unicode in Rust. This is an estimate.
    * - ``Quoting``, ``ControlEscape``, ``OctalEscape``, ``DashAfterClass``,
        ``SurrogateEscape``
      - WARNING
      - ``\Q...\E``, ``\cJ``, octal escapes, ``[\w-.]`` (read as a range),
        and escapes like ``\uD83D`` are rejected by the ``regex`` crate. RE2
        also reads ``\0101`` as another escape.
    * - ``CommentsFlag``, ``UnicodeCaseFlag``, ``PropertyName``
      - WARNING
      - RE2 rejects the flags ``x`` and ``u``, also when they are turned off
        like ``(?-u)``, and property names other than
        the general categories like ``L`` or ``Nd`` (and ``Cn``). The
        ``regex`` crate rejects the Java names and ``Cs``, or reads some, like
        ``Alpha``, as other Unicode properties.
    * - ``PossessiveQuantifier``
      - WARNING
      - RE2 rejects it, and the ``regex`` crate reads ``a++`` as ``(a+)+``,
        so ``^a++a$`` matches ``aa`` in Rust and never in Java.
    * - ``ClassIntersection``, ``NestedClass``, ``PosixClass``,
        ``ClassSymmetricDifference``, ``ClassDifference``,
        ``AngleBracketEscape``
      - WARNING
      - RE2 reads ``&&`` and nested classes as other syntax, without failing.
        The ``regex`` crate reads ``[a&&]`` as a class that matches nothing,
        and Java as ``[a]``. Both read ``[[:alpha:]]`` as a POSIX class, which Java reads as the
        characters ``:alph``. The ``regex`` crate reads ``~~`` and ``--`` in a
        class as set operations, so ``[a-z--c]`` does not match ``c`` in Rust
        and matches digits in Java (the range ``--c``), and it reads ``\<``
        and ``\>`` as word boundaries.
    * - ``VerticalSpaceClass``, ``UnicodeCharacterClassFlag``
      - WARNING
      - ``\v`` is a class of line terminators in Java and the vertical tab in
        the others. The flag ``U`` makes Java's classes Unicode and is the
        flag for lazy quantifiers in the others.
    * - ``QuantifiedEmpty``
      - WARNING
      - A quantifier with nothing to repeat, like ``a{2}{3}``, is rejected by
        RE2 or read as text.
    * - ``UnicodeClass``
      - NOTE
      - ``\d``, ``\D``, ``\w`` and ``\W`` are ASCII in Java and RE2 and
        Unicode in the ``regex`` crate. Use ``[0-9]`` or ``[A-Za-z0-9_]`` if
        the pattern is meant to only allow ASCII.
    * - ``Dot``, ``WhitespaceClass``, ``WordBoundary``, ``CaseInsensitive``,
        ``MultilineFlag``, ``OtherCategory``
      - NOTE
      - ``.`` does not match ``\r``, ``\u0085``, ``\u2028`` or ``\u2029`` in
        Java but does in the others, ``\s`` and ``\b`` differ for non-ASCII
        characters, Java's flag ``i`` only folds ASCII letters without the
        flag ``u``, the flag ``m`` uses only ``\n`` in the others, and only
        Java 9 and later and the ``regex`` crate count unassigned code points
        as ``\p{C}``.
    * - ``NotAnalyzed``
      - NOTE
      - The pattern cannot be checked, for example because it is nested too
        deeply.

Each event ID starts with ``PatternPortability.``. The behaviors were measured
with the ``regex`` crate 1.12 and the ``re2-wasm`` package 1.0.2. RE2 can also
run out of memory for some big patterns, like ``^\p{L}{1,80}$``, which is not
reported.


----------------------------
Transforms that fix patterns
----------------------------

Two :ref:`smithy-build transforms <transforms>` in ``smithy-pattern`` rewrite
patterns into equivalent ones, which is meant for code generation:

* :ref:`removePatternLookarounds` removes lookarounds, and moves a lookahead
  that limits the length to the length trait, so Rust and TypeScript servers
  can compile the patterns.
* :ref:`removePatternAmbiguity` removes polynomial and exponential ambiguity, so
  Java servers are not slow.

.. _regex crate: https://docs.rs/regex
.. _RE2: https://github.com/google/re2
