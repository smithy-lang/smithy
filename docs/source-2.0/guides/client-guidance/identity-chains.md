(guides-client-guidance-identity-chains)=
# Identity chains

This specification defines identity chains, the mechanism a client uses to
resolve an identity from an ordered list of providers that ship as independent
packages and register at runtime. A custom identity source participates in the
chain without changes to the client, and the chain reports an actionable error
when a provider is missing.

Clients separate identity detection from identity resolution, so that
identifying what to do (cheap string matching) requires no heavy dependencies,
while doing it lives in optional modules. A customer adds only the modules for
the identity sources it uses, and still sees actionable error messages when
unable to resolve an identity.

## Interfaces

This section defines the interfaces used throughout the specification using
Java-like interfaces. The specifics of these interfaces are illustrative. They
define the required behavioral contracts, not mandatory source-compatible APIs.
Clients MAY adapt names, types, and language-specific idioms while preserving the
specified behavior.

### `IdentityChain`

The top-level credential chain, parameterized by identity type (e.g., generic
over the type of credentials to resolve). `IdentityChain` implements the Smithy
Reference Architecture's `IdentityResolver<I>`.

```java
/**
 * The top-level credential resolution chain. Parameterized by identity type and implements
 * the Smithy Reference Architecture's {@link IdentityResolver} contract. The chain is
 * assembled once at client construction time by discovering all registered
 * {@link ChainIdentityProvider} implementations, ordering them by their
 * {@link OrderingConstraint}, and calling {@code setup()} on each with a shared
 * {@link ChainSetup} to accumulate resolvers.
 *
 * <p>Instances are long-lived and shared across requests. Thread-safety is required.
 *
 * <p>Implements {@link AutoCloseable} so callers can release resources held for the lifetime of the
 * chain, such as the background executor used for credential refresh.
 *
 * @param <I> the type of identity resolved by this chain.
 */
public final class IdentityChain<I extends Identity> implements IdentityResolver<I>, AutoCloseable {
    /**
     * Discovers all registered {@link ChainIdentityProvider} implementations, orders them
     * by their {@link OrderingConstraint}, calls {@code setup()}, and assembles the chain.
     *
     * @param <I>          the identity type
     * @param identityType the class of identity to resolve
     * @return the assembled credential chain
     */
    public static <I extends Identity> IdentityChain<I> create(Class<I> identityType)

    /**
     * Creates a chain using an explicitly selected profile.
     *
     * <p>An explicit profile suppresses top-level environment credential resolution.
     * Environment remains available to profile providers through
     * {@code credential_source=Environment}.
     *
     * @param <I>                 the identity type
     * @param identityType        the class of identity to resolve
     * @param profileNameOverride the explicitly selected profile
     * @return the assembled credential chain
     */
    public static <I extends Identity> IdentityChain<I> create(
            Class<I> identityType,
            String profileNameOverride)

    /**
     * Resolves an identity using the assembled provider chain. Iterates providers in
     * order and returns the first successful result.
     *
     * @param context the SRA request context
     * @return the resolved {@link IdentityResult}
     */
    public IdentityResult<I> resolveIdentity(Context context)

    /**
     * Returns the identity type resolved by this chain.
     *
     * @return the identity class (e.g., {@code AwsCredentialsIdentity.class})
     */
    public Class<I> identityType()

    /**
     * Propagates an invalidation signal for the rejected identity to every child resolver whose
     * declared identity type accepts the rejected identity.
     * Child resolvers determine how to react to the signal.
     *
     * @param rejectedIdentity the identity used to sign the rejected request
     */
    public void invalidate(I rejectedIdentity)

    /**
     * Returns whether invalidating this chain can make a later resolution return a different
     * identity.
     *
     * @return {@code true} if any child resolver supports invalidation
     */
    public boolean isInvalidationSupported()

    /**
     * Releases resources held for the lifetime of the chain, such as the background executor used
     * for credential refresh.
     */
    public void close()
}
```

### `ChainIdentityProvider`

A discoverable provider that participates in the chain. Registered via the
language's plugin mechanism (e.g., `ServiceLoader` in Java, entry points in
Python). Profile-based providers are normal providers that read from
`setup.profile()` in their `setup()` method.

```java
/**
 * A discoverable credential provider that participates in the {@link IdentityChain}.
 * Each implementation encapsulates a single credential source (e.g., environment variables,
 * EC2 instance metadata, an SSO session) and declares its position in the chain via an
 * {@link OrderingConstraint}.
 *
 * <p>Providers register resolvers by calling {@link ChainSetup#addResolver} or
 * {@link ChainSetup#addTerminalResolver} from within {@code setup()}. A provider may
 * call {@code addResolver()} zero or more times at its position.
 */
public interface ChainIdentityProvider {
    /**
     * Returns the unique canonical name for this provider from the provider names specification.
     *
     * @return the provider name (e.g., {@code "Environment"})
     */
    String name()

    /**
     * Determines where this provider sits in the chain.
     *
     * @return the ordering constraint ({@link OrderingConstraint.Standard},
     *         {@link OrderingConstraint.Before}, or {@link OrderingConstraint.After})
     */
    OrderingConstraint ordering()

    /**
     * Returns the set of feature IDs emitted in the User-Agent when this provider
     * resolves an identity successfully.
     *
     * @return the set of feature IDs; defaults to empty
     */
    default Set<CredentialFeatureId> featureIds() { return Set.of(); }

    /**
     * Called once at chain assembly time in slot order. Providers inspect the identity
     * type and setup state, then call {@link ChainSetup#addResolver} zero or more times
     * to register resolvers at their position. If {@link ChainSetup#addTerminalResolver}
     * is called, assembly stops immediately (remaining providers are never called).
     *
     * @param identityType the class of identity to resolve
     * @param setup        the mutable chain setup context
     */
    void setup(Class<? extends Identity> identityType, ChainSetup setup)
}
```

### `SourceIdentityProvider`

A discoverable chain provider MAY also be usable as another provider's named
credential source.

```java
/**
 * A chain provider that can create a resolver when referenced by canonical name.
 *
 * <p>Named-source resolution is independent of top-level chain participation.
 * Implementations create the resolver during assembly and MUST NOT retain the mutable
 * {@link ChainSetup}.
 */
public interface SourceIdentityProvider extends ChainIdentityProvider {
    IdentityResolver<?> createResolver(
            Class<? extends Identity> identityType,
            ChainSetup setup)
}
```

The chain MUST register every discovered `SourceIdentityProvider` by its
canonical provider name before traversal. Lookup and duplicate-name detection
MUST be case-insensitive. A named provider does not need to have registered a
top-level resolver to be requested as a source.

### `StandardProvider`

`StandardProvider` is an ordered enum of client-defined slots. Each slot carries
a cheap detection signal and a dependency suggestion for error messages. The
default credential chain of an AWS client defines its slots in the
[default credential chain specification](project:../../aws/identity-resolvers/default-chain.rst).

Each `StandardProvider` slot MUST have:

- `isDetected()`: a cheap check (minimal I/O, no network) returning whether the
  source appears configured.
- `moduleSuggestion()`: the dependency coordinate that provides the
  implementation, used in error messages
- A slot is terminal when its source is an explicit opt-in (e.g., an environment
  variable opt-in is terminal). If present, the source is authoritative, so a
  failure stops the chain rather than falling through to the next.

`isDetected(env)` MUST NOT perform network calls or expensive I/O. It resolves
environment variables through the supplied lookup, so detection is consistent
with the environment the chain was assembled against: production uses the
process environment, and tests can inject a deterministic one. Chain assembly
MUST use `isDetected(env)` with the `ChainSetup` lookup.

### `OrderingConstraint`

Declares where a `ChainIdentityProvider` sits in the chain relative to
`StandardProvider` slots.

```java
/**
 * Declares where a {@link ChainIdentityProvider} sits in the {@link IdentityChain}
 * relative to the {@link StandardProvider} slots. There are three variants:
 *
 * <ul>
 *   <li>{@link Standard} — claims a specific standard slot exclusively</li>
 *   <li>{@link Before} — inserts immediately before a standard slot's position</li>
 *   <li>{@link After} — inserts immediately after a standard slot's position</li>
 * </ul>
 *
 * <p>All three variants reference {@link StandardProvider} enum values, making ordering
 * cycles structurally impossible. If the referenced slot has no registered provider,
 * relative providers ({@code Before}/{@code After}) are placed at the position that
 * slot would occupy in enum order.
 */
public sealed interface OrderingConstraint {
    /**
     * Claims a standard slot. At most one provider may claim each slot; duplicate
     * claims for the same slot are a hard error at chain assembly time.
     *
     * @param slot the standard slot to claim
     */
    record Standard(StandardProvider slot) implements OrderingConstraint {}

    /**
     * Positions this provider immediately before the given standard slot. If the
     * referenced slot has no registered provider, this provider is placed where
     * that slot would appear in enum order.
     *
     * @param slot the standard slot to position before
     */
    record Before(StandardProvider slot) implements OrderingConstraint {}

    /**
     * Positions this provider immediately after the given standard slot. If the
     * referenced slot has no registered provider, this provider is placed where
     * that slot would appear in enum order.
     *
     * @param slot the standard slot to position after
     */
    record After(StandardProvider slot) implements OrderingConstraint {}
}
```

**Invariants:**

1. `Before` and `After` MUST reference `StandardProvider` enum values only.
2. Cyclic dependency ordering is structurally impossible.
3. If the referenced slot has no registered provider, the relative provider MUST
   be positioned where that slot would be in enum order.

### `ChainSetup`

Mutable context passed to each provider's `setup()`. The chain sets the current
provider before calling `setup()`, so `addResolver()` automatically associates
the resolver with the provider's `name()` and `featureIds()`. A provider that
parses shared configuration calls `setProfileFile()`/`setProfile()` so
downstream providers can read from `profile()`. Resolvers MUST NOT close over
`ChainSetup`; they capture any needed values at assembly time.

```java
/**
 * Mutable context passed to each {@link ChainIdentityProvider} at chain assembly time.
 * Provides both shared state (profile, executor) and assembly actions (addResolver).
 *
 * <p>The chain sets the current provider before calling {@code setup()}, so
 * {@link #addResolver} and {@link #addTerminalResolver} automatically associate the
 * resolver with the provider's {@link ChainIdentityProvider#name()} and
 * {@link ChainIdentityProvider#featureIds()}.
 */
public final class ChainSetup {
    /**
     * Returns the shared executor for background credential refresh tasks.
     *
     * @return the shared scheduled executor
     */
    public ScheduledExecutorService executor()

    /**
     * Returns the value of the given environment variable, or {@code null} if not set. In
     * production this delegates to the process environment; tests can inject a deterministic
     * lookup. Providers read the environment through this method rather than the process directly
     * so detection and resolution see the same environment the chain was assembled against.
     *
     * @param name the environment variable name
     * @return the value, or {@code null}
     */
    public String getenv(String name)

    /**
     * Returns the parsed AWS config/credentials file, or {@code null} if not yet set.
     *
     * @return the parsed profile file
     */
    public AwsProfileFile profileFile()

    /**
     * Returns the active AWS profile.
     *
     * Resolved from {@code AWS_PROFILE}, {@code AWS_DEFAULT_PROFILE} where supported,
     * {@code aws.profile}, or defaulting to {@code "default"}, or {@code null} if not
     * yet set.
     *
     * @return the active profile
     */
    public AwsProfile profile()

    /**
     * Sets the parsed AWS config/credentials file.
     *
     * @param profileFile the parsed profile file
     */
    public void setProfileFile(AwsProfileFile profileFile)

    /**
     * Sets the active profile.
     *
     * @param profile the active profile
     */
    public void setProfile(AwsProfile profile)

    /**
     * Returns the client-specified profile name override, or {@code null} to use the
     * default resolution order ({@code AWS_PROFILE}, {@code AWS_DEFAULT_PROFILE} where
     * supported, {@code aws.profile}, then {@code "default"}).
     *
     * @return the profile name override
     */
    public String profileNameOverride()

    /**
     * Creates a resolver from a discovered source-capable provider using its canonical name.
     * This lookup is independent of whether the provider participates in the top-level chain.
     *
     * @param providerName canonical provider name
     * @param identityType required identity type
     * @return a resolver created during assembly
     */
    public <I extends Identity> IdentityResolver<I> sourceResolver(
            String providerName,
            Class<I> identityType)

    /**
     * Records that configuration for a standard provider slot was detected during assembly.
     *
     * @param slot detected standard provider slot
     */
    public void markDetected(StandardProvider slot)

    /**
     * Returns whether configuration for a standard provider slot was detected.
     *
     * @param slot standard provider slot
     * @return whether configuration for the slot was detected
     */
    public boolean isDetected(StandardProvider slot)

    /**
     * Returns the client-specified region override used by providers that resolve credentials via
     * a service call (e.g., STS, SSO), or {@code null} to fall back to the environment and profile.
     * This affects only which regional endpoint those providers call; it does not parameterize the
     * chain itself.
     *
     * @return the region override, or {@code null}
     */
    public String regionOverride()

    /**
     * Mutable property bag for sharing additional state between providers.
     *
     * @return the context properties
     */
    public Context properties()

    /**
     * Registers a resolver at the current provider's position. May be called multiple
     * times to register multiple resolvers that stack at this position. The resolver is
     * automatically associated with the current provider's name and feature IDs.
     *
     * @param resolver the identity resolver to add to the chain
     */
    public void addResolver(IdentityResolver<?> resolver)

    /**
     * Registers a terminal resolver at the current provider's position and stops
     * assembly immediately; remaining providers' {@code setup()} methods are never
     * called. A provider MUST call this only after confirming, during {@code setup()},
     * that its source is actually present (e.g., the credential environment variables
     * are set, or the active profile declares the source). Once a source is confirmed
     * present it is authoritative: if its resolver later fails at request time, the
     * chain returns that failure rather than falling back to a lower-priority source.
     * A provider whose source is absent MUST NOT go terminal; it registers nothing and
     * lets assembly fall through.
     *
     * @param resolver the identity resolver to add to the chain
     */
    public void addTerminalResolver(IdentityResolver<?> resolver)
}
```

## Workflow

The identity resolution workflow has three phases: assembly → resolution →
invalidation.

### Assembly

When a client is constructed, the `IdentityChain` is *assembled* once.

1. The chain discovers all registered `ChainIdentityProvider` implementations
   using the language's plugin mechanism. Each provider declares, via
   `ordering()`, the `StandardProvider` slot it claims or the slot it positions
   itself `Before`/`After`.
2. The chain validates the registrations: two providers MUST NOT share a
   `name()` when compared case-insensitively, and two providers MUST NOT claim
   the same `Standard` slot. Either condition is a hard error that fails client
   construction.
3. The chain sorts the providers by `ordering()`. `Standard` providers fall in
   `StandardProvider` enum order; `Before`/`After` providers are then inserted
   adjacent to the slot they reference (or at the position that slot *would*
   occupy, if no provider claimed it). Providers that declare `Before` or
   `After` the same slot are ordered by insertion order. Insertion order in some
   languages MAY be non-deterministic (e.g., Java SPI discovery).
4. A single `ChainSetup` is created, holding the shared executor (in languages
   where relevant), an environment-variable lookup (to aid in testing), a
   mutable property bag used to share state across providers, and a mutable
   "current provider" reference used to reuse the same `ChainSetup` across
   provider setup. This one instance is threaded through every provider because
   `ChainSetup` is meant to be mutably built-up while assembling providers.
5. Every discovered `SourceIdentityProvider` is registered by canonical name on
   the `ChainSetup`. This registry is available to providers during traversal
   even when a source provider does not participate in the top-level chain.
6. The chain assembly calls `setup(identityType, setup)` on each provider in
   sorted order. Immediately before each call it records that provider as the
   current provider on the `ChainSetup`, so that any resolver the provider
   registers is automatically tagged with that provider's `name()` and
   `featureIds()`.
7. Each provider inspects the identity type and the current setup state, then
   does one of the following:

   - **Nothing.** A provider that resolves credentials but is asked for a
     different identity type, such as a bearer token, does nothing.
   - **Registers one or more resolvers and lets assembly continue.** Calls
     `setup.addResolver()` zero or more times; multiple calls stack resolvers at
     this provider's position. The next provider's `setup()` still runs.
   - **Registers a terminal resolver and stops assembly.** Calls
     `setup.addTerminalResolver()`, after which no later provider's `setup()` is
     invoked. This is an assembly-time decision: a provider MUST call
     `addTerminalResolver()` only after confirming during `setup()` that its
     source is actually present (e.g., the credential env vars are set, or the
     active profile contains static keys). Once a source is confirmed present it
     is authoritative, so consulting lower-priority sources would be incorrect,
     and short-circuiting avoids unnecessary downstream work such as parsing
     configuration files.
   - **Mutates shared state without registering a resolver.** The provider
     updates the shared state on `ChainSetup` (for example the profile file and
     the profile) and returns, so that downstream providers read that state
     rather than repeating the work.
   - **Builds a provider-owned source path.** A provider that composes other
     providers resolves the sources it refers to during assembly. It captures an
     immutable linear resolver path and MUST NOT retain `ChainSetup`.
     Configuration errors in the source path fail assembly. Network and service
     calls remain deferred to resolution.
8. The accumulated resolver list is the final chain, an `IdentityResolver`, in
   registration order. No post-sort is needed because `ordering()` already fixed
   both the call order and the resolver position.
9. Finally, the chain logs a warning for any `StandardProvider` slot that is
   detected but was claimed by no registered provider. Each warning names the
   module to add via `moduleSuggestion()`. A slot is detected when either:

   - the slot's `isDetected(env)` returns `true` using the `ChainSetup`
     environment lookup. Assembly MUST use this lookup, not the process
     environment; or
   - a provider recorded it with `ChainSetup.markDetected(slot)` during
     assembly.

![Credential chain assembly flow](assembly.png)

### Resolution

Per request, when the client needs an identity to sign a request:

1. The client calls its `IdentityResolver`, the `IdentityChain`, which iterates
   its list of ordered `IdentityResolver` objects.
2. Each resolver is called in turn. A resolver over a value snapshotted at
   assembly (system properties, environment variables, profile static/session
   keys) returns that snapshot. Other resolvers may maintain their own internal
   state, including caches, independently of the chain.
3. The first resolver that returns a successful `IdentityResult` wins. Its
   feature IDs are added to the request context for User-Agent emission (per the
   [user agent business metrics specification](project:../../aws/client-customizations/user-agent.rst)).
4. Resolvers have two failure modes: an expected identity-specific failure that
   allows the chain to continue to the next `IdentityResolver` (e.g., the identity source
   is not available), and exceptions (or the language equivalent) for unrecoverable
   runtime errors. Exceptions MUST cause the chain to stop immediately and be
   exposed to the caller. Invalid recursive profile configuration is rejected
   earlier, during assembly.
5. If all resolvers fail, or the chain is empty, the chain returns a single
   aggregated error listing each provider tried and its error message, plus
   dependency suggestions for any detected-but-unclaimed slots.

![Credential chain resolution flow](resolve.png)

### Invalidation

The chain plugin MUST install the request-pipeline invalidation integration
required by the [credential refresh specification](project:../../aws/identity-resolvers/credential-refresh.rst).
It MUST pass the identity used to sign the rejected request to the exact
`IdentityResolver` used by that request, including client- and operation-level
overrides.

`IdentityResolver<I>` MUST define `invalidate(I rejectedIdentity)` with a
default no-op implementation. `IdentityChain` MUST propagate the rejected
identity unchanged to every compatible child resolver, meaning each resolver
whose declared identity type accepts the rejected identity.

`IdentityResolver<I>` MUST also define `isInvalidationSupported()`, with a
default implementation that returns `false`. It returns `true` only when
calling `invalidate()` can cause a later resolution to return a different
identity. The answer describes the resolver, not its current identity. For
example, it does not depend on whether the cached credentials have an
expiration. Resolvers over a value snapshotted at assembly (system properties,
environment variables, and profile static or session keys) MUST return
`false`. A resolver that implements `invalidate()` to refresh its identity
SHOULD also override `isInvalidationSupported()` to return `true`.

`IdentityChain` MUST return `true` from `isInvalidationSupported()` when any
child resolver returns `true`. The chain runs its children again for each
request and does not track which child produced a given identity, so it cannot
answer for the rejected identity alone. Answering for any child matches how
`invalidate()` propagates to every compatible child. The chain can over-report
but never under-reports. It over-reports only when an earlier non-terminal
resolver returns an identity that cannot be refreshed and a later child can be.

Invalidation triggers and resulting cache, refresh, concurrency, and backoff
behavior are owned by the credential refresh specification. That specification also
defines which providers support invalidation, and how the client uses
`isInvalidationSupported()` to decide whether to retry a rejected request.

## Overriding the identity chain's resolver

The assembled chain is the client's `IdentityResolver` for the lifetime of the
client. If the customer supplies an `IdentityResolver` directly on the client
builder, it takes precedence and the chain is not installed. Explicit
credentials bypass discovery entirely, so the chain has no "code" slot.
Bypassing chain discovery MUST NOT bypass the request-pipeline invalidation
component; it targets the customer-provided resolver instead.

## Sharing an identity chain across clients

A single credential chain can be shared across clients, including clients in
different regions of the same partition. Customers SHOULD reuse one chain rather
than create one per client. This works because the credentials a chain resolves
are partition-scoped, not region-scoped. Providers that call a service use a
region only to select the endpoint that mints the credentials; the resulting
temporary credentials are valid across every region in that partition.
Each provider resolver determines whether and how to cache its identities. Every
client sharing a chain reuses the same resolver instances and therefore any state
those resolvers maintain.

Sharing does not work across partitions. Credentials minted in one partition are
not valid in another, and provider resolver state is scoped to the partition for
which the chain was assembled. Customers operating in more than one partition
MUST assemble a separate chain per partition. The chain SHOULD NOT detect cross-partition
misuse, because it has no per-request region or partition input; the symptom is
a normal authentication failure from the service rather than a dedicated error.

## Multiple identity types

The `IdentityChain` is parameterized by identity type. A client that supports
multiple auth schemes (e.g., SigV4 and httpBearerAuth) creates separate chain
instances:

```java
var credentialChain = IdentityChain.create(AwsCredentialsIdentity.class);
var tokenChain = IdentityChain.create(TokenIdentity.class);
```

Both chains discover the same set of `ChainIdentityProvider` implementations via
the client's provider discovery mechanism. Each provider's `setup()` receives the
requested identity type and only registers resolvers for types it supports.
Providers that don't support the type simply return without calling
`addResolver()`.

A single provider MAY support multiple identity types. For example, a provider
might register a credential resolver when asked for `AwsCredentialsIdentity` and
a token resolver when asked for `TokenIdentity`. Providers that don't match the
type produce no resolvers and are skipped.

The client's auth scheme resolution (per the [multi-auth specification](project:../../aws/aws-auth.rst))
selects which auth scheme to use for a given operation, then delegates to the
corresponding chain's `resolveIdentity()`. The credential chain is unaware of
auth scheme selection. It only resolves identities of its parameterized type.

## Provider discovery mechanisms

Automatic `ChainIdentityProvider` discovery and registration is a
language-specific implementation detail. The normative requirement is that
providers are independently shippable artifacts conforming to the
`ChainIdentityProvider` contract and that adding a dependency is sufficient for
participation in the chain.

Clients SHOULD support at least one automatic discovery mechanism from the
following table. If these recommendations prove impossible, then clients MAY rely
on customers adding a dependency and manually registering the credential
provider, a language-specific environment variable defining their chain, or
similar mechanism.

| Language | Potential discovery mechanisms |
| --- | --- |
| Java/Kotlin | `ServiceLoader` |
| Python | `importlib.metadata.entry_points()` |
| JavaScript | `package.json` exports convention or explicit plugin registration |
| .NET | Source generator performing build-time assembly scan (AOT-safe) |
| Go | Build-time code generation scanning imported modules, or explicit registration |
| Rust | Linker-section registration (e.g., `linkme` or `inventory` crates), or explicit registration |
| C/C++ | Linker sections or build-script code generation, or explicit registration |
| Swift | Swift Package Manager build plugin or explicit registration |
| PHP | Composer plugin scanning `composer.json` metadata at install time (similar to Laravel auto-discovery) |
| Ruby | `Gem.find_files` scanning a conventional path, or explicit registration |

The core requirement is that providers are independently shippable artifacts
conforming to the `ChainIdentityProvider` contract. Even if customers have to
explicitly register providers to the chain in languages without a mechanism for
automatic registration, the modularity benefit still holds (separate artifacts,
pay-for-what-you-use, deterministic ordering).

## Test suites

Implementations MUST pass the identity chain conformance suite
(`identity-chain-tests.json`, described by `identity-chain-tests.schema.json`).

The identity chain conformance suite is a shared, language-neutral set of
scenarios for the behavior this specification defines: slot ordering, terminal
vs. non-terminal fall-through, assembly-time hard errors, detected-but-unclaimed
module suggestions, `Before`/`After` positioning, multiple identity types, and
invalidation propagation. Each case declares the environment, the installed
modules, and the simulated per-source responses, then asserts the resolved
identity, structured failure, or invalidation recipients. It is *data*, not
code: each client supplies its own runner.

### Runner contract

Because the suite is language-neutral, it names concepts abstractly and relies
on each client's runner to adapt them to that client's types. A conforming
runner MUST implement the following mappings. None of these are expressible in
the JSON; they are the fixed adapter every client writes once. The mappings for
AWS clients are in the [default credential chain specification](project:../../aws/identity-resolvers/default-chain.rst).

1. **Two resolution failure modes.** A resolver that declines (source absent /
   expected miss) returns an error result and the chain continues; a resolver
   that hits an *unrecoverable* runtime error raises an exception (or the
   language equivalent) and the chain stops. The suite encodes the latter as a
   `resolutionError` whose `providersTried` ends at the throwing provider; the
   runner MUST treat the language-level exception as stopping the chain rather
   than falling through.

2. **Assembly-time hard errors.** `expected.assemblyError` means client
   construction MUST fail during assembly. The `reason` is a category, not a
   message: the runner maps it to whatever error its implementation raises
   (e.g. asserting on exception type or message substring). This includes
   duplicate registrations and invalid recursive profile source paths.

3. **Structured failure output.** `expected.resolutionError` asserts
   `providersTried` (ordered names of providers attempted) and
   `moduleSuggestions` (neutral tokens for detected-but-unclaimed slots). Clients
   SHOULD expose this structurally (e.g. a diagnostics hook or typed exception)
   so the runner does not parse the human-readable message. `moduleSuggestions`
   are compared as neutral tokens, so the runner reduces its emitted coordinate
   to a token before comparing.

4. **Invalidation propagation.** When `invalidationIdentity` is present, the
   runner assembles recording child resolvers, calls
   `chain.invalidate(invalidationIdentity)`, and asserts that the identity was
   propagated unchanged to every compatible child resolver named by
   `invalidatedProviders`. A child resolver is compatible when its declared
   identity type accepts the rejected identity. When
   `expected.invalidationSupported` is present, the runner calls
   `chain.isInvalidationSupported()` after assembly and asserts the result.
   Custom providers declare their resolver's answer with
   `invalidationSupported`, which defaults to `false`.
   The runner MUST NOT apply or assert cache behavior; that belongs to the
   [credential refresh specification](project:../../aws/identity-resolvers/credential-refresh.rst). Runners for clients that do not yet implement a
   source in a case MAY skip that case, but MUST report the skip rather than
   silently passing.

## Test cases

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an `id` and a `documentation` sentence.

* [`identity-chain-tests.json`](https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/guides/client-guidance/tests/identity-chain-tests.json) and its [schema](https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/guides/client-guidance/tests/identity-chain-tests.schema.json): Slot ordering, terminal and non-terminal resolvers, assembly-time errors, module suggestions for detected but unclaimed sources, Before and After positioning, multiple identity types, invalidation propagation, and AWS profile source paths, for an identity chain assembled from installed modules and simulated source responses. 44 tests.
