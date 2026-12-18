.. _aws-identity-resolvers-default-chain:

========================
Default credential chain
========================

The default credential chain of an AWS SDK is an identity chain, as the
:doc:`identity chains
specification </guides/client-guidance/identity-chains>` defines,
assembled from the standard provider slots below. Credential detection (cheap
string matching) requires no heavy dependencies, while resolution (STS, SSO,
IMDS) lives in optional modules. For example, a customer running on EC2 adds the
IMDS module; a customer using SSO for local development adds the SSO module.
Neither pays for the other's dependencies, and the customer still sees
actionable error messages when unable to resolve an identity.

.. _aws-identity-resolvers-default-chain-standard-provider-slots:

Standard provider slots
=======================

An ordered enum of AWS SDK-defined slots. Each slot carries a cheap detection
signal and a dependency suggestion for error messages. Profile-based source
slots have their own positions in the enum; their priority is encoded in the
enum order.

.. code:: java

   /**
    * An ordered enum of AWS SDK-defined credential source slots. The order of constants in this
    * enum is normative and defines the default credential resolution precedence. The set of
    * constants is frozen; adding a new slot requires a revision of this specification.
    */
   public enum StandardProvider {
       /**
        * Credentials from language-level system properties (e.g., {@code aws.accessKeyId}
        * on JVM). Skipped on platforms without this concept.
        */
       JAVA_SYSTEM_PROPERTIES,

       /**
        * Credentials from environment variables ({@code AWS_ACCESS_KEY_ID},
        * {@code AWS_SECRET_ACCESS_KEY}).
        */
       ENVIRONMENT,

       /**
        * Web identity token from environment variables ({@code AWS_WEB_IDENTITY_TOKEN_FILE}
        * + {@code AWS_ROLE_ARN}). Requires an STS module to resolve.
        */
       WEB_IDENTITY_TOKEN_ENV,

       /**
        * Parses the AWS shared config/credentials files and stores the profile on the setup.
        *
        * <p>To allow for the creation of a credential chain that uses already loaded
        * config/credentials files, SHARED_CONFIG MUST NOT reload and overwrite an already
        * present config file in the profile setup.
        */
       SHARED_CONFIG,

       /**
        * Assume role from profile ({@code role_arn} + {@code source_profile} /
        * {@code credential_source}, without {@code web_identity_token_file}). Requires an
        * STS module.
        *
        * <p>Assume role precedes keys because role configuration is authoritative in the
        * selected profile. Keys take priority only when that profile is recursively resolved
        * as another role's source.
        */
       PROFILE_ASSUME_ROLE,

       /**
        * Session keys from profile ({@code aws_access_key_id} +
        * {@code aws_secret_access_key} + {@code aws_session_token}).
        *
        * <p>Ordered before {@link #PROFILE_STATIC_KEYS} because it is the more specific
        * match: a profile carrying a session token is session keys, so the token-bearing
        * form is tried first and, being terminal, claims the profile before the static-keys
        * slot is consulted.
        */
       PROFILE_SESSION_KEYS,

       /**
        * Static keys from profile ({@code aws_access_key_id} + {@code aws_secret_access_key}).
        *
        * <p>Both key slots defer when the selected profile declares role configuration,
        * including web identity, so a profile's keys never replace its configured role.
        */
       PROFILE_STATIC_KEYS,

       /**
        * Web identity token from profile ({@code web_identity_token_file} + {@code role_arn}).
        * Requires an STS module.
        */
       PROFILE_WEB_IDENTITY,

       /**
        * SSO session from profile ({@code sso_session} + {@code sso_account_id} +
        * {@code sso_role_name}). Requires an SSO module.
        */
       PROFILE_SSO_SESSION,

       /**
        * Legacy SSO from profile ({@code sso_start_url} + related properties).
        * Requires an SSO module.
        */
       PROFILE_LEGACY_SSO,

       /**
        * Login session from profile ({@code login_session}).
        * Requires a login module.
        */
       PROFILE_LOGIN,

       /**
        * External credential process from profile ({@code credential_process}).
        * Command is captured at assembly time and executed when the credential cache
        * needs to be populated or refreshed.
        */
       PROFILE_CREDENTIAL_PROCESS,

       /**
        * Credentials from an HTTP endpoint (ECS container credentials, EKS pod identity).
        * Detected via {@code AWS_CONTAINER_CREDENTIALS_FULL_URI} or
        * {@code AWS_CONTAINER_CREDENTIALS_RELATIVE_URI}.
        */
       ECS_CONTAINER,

       /**
        * Credentials from the EC2 Instance Metadata Service (IMDSv2).
        * No cheap detection signal; requires a network call. Always tried last.
        */
       EC2_INSTANCE_METADATA;

       /**
        * Returns whether this credential source appears to be configured, resolving environment
        * variables through the supplied lookup. Implementations MUST NOT perform network calls or
        * expensive I/O. Profile-based slots always return {@code false}; detection is done by
        * SHARED_CONFIG. The lookup is threaded from the chain's {@link ChainSetup} so detection is
        * consistent with the environment the chain was assembled against (production uses the process
        * environment; tests can inject a deterministic one).
        *
        * @param env environment variable lookup, returning {@code null} for unset variables
        * @return {@code true} if this source is likely configured, {@code false} otherwise
        */
       public abstract boolean isDetected(Function<String, String> env)

       /**
        * Returns whether this credential source appears to be configured in the current process
        * environment. This is a convenience for callers outside the chain; chain assembly MUST use
        * {@link #isDetected(Function)} with the {@link ChainSetup} lookup.
        *
        * @return {@code true} if this source is likely configured, {@code false} otherwise
        */
       public boolean isDetected()

       /**
        * Returns the dependency coordinate to suggest in error messages when this slot is
        * detected but no provider has claimed it, or {@code null} if no suggestion is available.
        *
        * @return the module to add (e.g., {@code "aws-credentials-imds"})
        */
       public String moduleSuggestion()
   }

AWS SDKs MUST define the following ``StandardProvider`` slots as an ordered
enum. This order follows the mixed-profile rules in the :doc:`assume role
specification </aws/identity-resolvers/assume-role>`:

+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| Priority | Slot                           | ``isDetected()`` signal                | Canonical name           | Feature ID  | Terminal? |
+==========+================================+========================================+==========================+=============+===========+
| 1        | ``JAVA_SYSTEM_PROPERTIES``     | Language-specific credential property  | JavaSystemProperties     | f           | Yes       |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 2        | ``ENVIRONMENT``                | ``AWS_ACCESS_KEY_ID`` set              | Environment              | g           | Yes       |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 3        | ``WEB_IDENTITY_TOKEN_ENV``     | ``AWS_WEB_IDENTITY_TOKEN_FILE`` +      | WebIdentityTokenEnv      | h, k        | Yes       |
|          |                                | ``AWS_ROLE_ARN`` set                   |                          |             |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 4        | ``SHARED_CONFIG``              | ``~/.aws/config`` or                   | SharedConfig             | (handlers   | No        |
|          |                                | ``~/.aws/credentials`` exists          |                          | emit)       |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 5        | ``PROFILE_ASSUME_ROLE``        | None (detection by SHARED_CONFIG)      | ProfileAssumeRole        | o or p, i   | Yes       |
|          |                                |                                        |                          | (on STS     |           |
|          |                                |                                        |                          | success)    |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 6        | ``PROFILE_SESSION_KEYS``       | None (detection by SHARED_CONFIG)      | ProfileSessionKeys       | n           | Yes       |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 7        | ``PROFILE_STATIC_KEYS``        | None (detection by SHARED_CONFIG)      | ProfileStaticKeys        | n           | Yes       |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 8        | ``PROFILE_WEB_IDENTITY``       | None (detection by SHARED_CONFIG)      | ProfileWebIdentity       | q, k (on    | Yes       |
|          |                                |                                        |                          | STS         |           |
|          |                                |                                        |                          | success)    |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 9        | ``PROFILE_SSO_SESSION``        | None (detection by SHARED_CONFIG)      | ProfileSsoSession        | r, s (on    | Yes       |
|          |                                |                                        |                          | SSO         |           |
|          |                                |                                        |                          | success)    |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 10       | ``PROFILE_LEGACY_SSO``         | None (detection by SHARED_CONFIG)      | ProfileLegacySso         | t, u (on    | Yes       |
|          |                                |                                        |                          | SSO         |           |
|          |                                |                                        |                          | success)    |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 11       | ``PROFILE_LOGIN``              | None (detection by SHARED_CONFIG)      | Login                    | AC, AD      | Yes       |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 12       | ``PROFILE_CREDENTIAL_PROCESS`` | None (detection by SHARED_CONFIG)      | ProfileCredentialProcess | v, w        | Yes       |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 13       | ``ECS_CONTAINER``              | ``AWS_CONTAINER_CREDENTIALS_FULL_URI`` | EcsContainer             | z           | Yes       |
|          |                                | or ``_RELATIVE_URI`` set               |                          |             |           |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+
| 14       | ``EC2_INSTANCE_METADATA``      | None (requires network call)           | Ec2InstanceMetadata      | 0           | No        |
+----------+--------------------------------+----------------------------------------+--------------------------+-------------+-----------+

Each ``StandardProvider`` slot has the ``isDetected()``, ``moduleSuggestion()``
and terminal requirements that the :doc:`identity chains
specification </guides/client-guidance/identity-chains>` defines.
Profile-based slots always return ``false`` from ``isDetected()``, because the
``SHARED_CONFIG`` provider performs the detection.

.. _aws-identity-resolvers-default-chain-shared-configuration-during-assembly:

Shared configuration during assembly
====================================

``SharedConfigProvider`` is the canonical example of a provider that mutates
shared state without registering a resolver: when a profile is not explicitly
configured, it parses the config/credentials files and calls
``setup.setProfileFile()``/``setup.setProfile()``, then returns, so that
downstream profile-based providers can read ``setup.profile()`` rather than
reparsing. It also marks every credential source detected in the selected
profile. Later providers use this context to preserve source precedence even if
a higher-priority source's module is absent. A profile source whose module is
missing, such as assume role without STS, is reported as a detected slot that no
provider claimed.

Implementations SHOULD allow the creation of an AWS credential chain using a
caller-supplied, already loaded config and credentials file. ``SHARED_CONFIG``
MUST NOT override an already present config file.

An assume-role provider resolves ``source_profile`` references and named
``credential_source`` providers during assembly. Configuration errors such as
missing profiles, incomplete self-references, unsupported named providers, and
indirect cycles fail assembly.

.. _aws-identity-resolvers-default-chain-config-file-credential-sources:

Config file credential sources
==============================

Each config file credential source type has its own ``StandardProvider`` slot. A
profile MAY have multiple applicable sources (rare but permitted). The top-level
chain remains flat: each source has its own ordered slot, and the
highest-priority applicable source wins through normal chain traversal.

Assume-role configuration additionally composes other credential providers. When
``PROFILE_ASSUME_ROLE`` is reached during assembly, it MUST follow the :doc:`assume
role specification </aws/identity-resolvers/assume-role>` and the
rules below. A higher-priority terminal provider still stops assembly before
shared configuration or its source paths are evaluated.

1. In the selected profile, assume-role configuration (``role_arn`` with
   ``source_profile`` or ``credential_source``) and web identity configuration
   (``role_arn`` with ``web_identity_token_file``, see rule 3) are both
   authoritative over static or session keys. ``PROFILE_ASSUME_ROLE`` therefore
   precedes the profile key slots, and the key slots defer to
   ``PROFILE_WEB_IDENTITY`` (rule 2).

2. Profile key handlers MUST defer when the selected profile declares role
   configuration, including web identity configuration, even if the STS module
   is absent. This ensures that the chain reports the missing STS module instead
   of silently using keys as the final identity and signing as the wrong
   principal.

3. A ``role_arn`` with ``web_identity_token_file`` is web identity
   configuration, handled by ``PROFILE_WEB_IDENTITY``. ``PROFILE_ASSUME_ROLE``
   MUST NOT apply to that profile, whether it is the selected profile or a
   source profile. Any ``source_profile`` or ``credential_source`` in it is
   ignored. This matches the AWS CLI, so a profile signs as the same principal
   in every AWS SDK.

4. Within a recursively referenced source profile, complete session or static
   keys take priority over that source profile's own role configuration. Keys
   terminate source-profile traversal.

5. A recursively referenced source profile resolves only these eligible source
   types, in this order: session keys, static keys, assume role (recursively),
   web identity, SSO session, legacy SSO, login, and credential process. A
   source profile with no eligible source MUST fail assembly. The other required
   behaviors are:

   - **Installed provider resolves a non-key source.** For an eligible source
     other than keys or assume role, the provider installed for that source's
     slot creates the resolver for the referenced profile. Its I/O is deferred
     to resolution.
   - **Missing module for an eligible source.** If no installed provider claims
     that slot, assembly MUST fail with an error identifying the source's
     canonical provider name. The error SHOULD identify the module to install.

6. A direct self-reference is valid when that profile contains complete session
   or static keys. Those keys are the source credentials for the profile's
   assume-role call. A direct self-reference without complete keys MUST fail
   assembly.

7. Any other repeated profile in a source path is a cycle and MUST fail
   assembly. The error SHOULD include the deterministic path, for example
   ``A -> B -> A``.

8. A role containing both ``source_profile`` and ``credential_source``, neither
   value, a missing source profile, or an unavailable named source provider MUST
   fail assembly.

.. code:: ini

   [default]
   aws_access_key_id = AKIA...            # StaticKeys source
   aws_secret_access_key = ...
   role_arn = arn:aws:iam::123:role/Foo   # AssumeRole source
   source_profile = default

Here the role is selected, and the keys from ``default`` are used only as the
source credentials for the STS call.

An assume-role provider MUST construct its source path during assembly. This
path is a finite, immutable sequence of source resolvers, not another top-level
credential chain. Service calls and credential refresh remain request-time
operations and retain their normal caching behavior.

.. _aws-identity-resolvers-default-chain-explicit-profile-selection:

Explicit profile selection
==========================

AWS SDKs MUST distinguish an explicit profile selection made through a direct
API/CLI configuration option from profile discovery through environment
variables:

1. An explicit profile selection MUST suppress top-level ``ENVIRONMENT``
   credential resolution before shared configuration is evaluated.
2. ``AWS_PROFILE``, ``AWS_DEFAULT_PROFILE`` where supported, and
   language-specific ambient profile selectors such as ``aws.profile`` select a
   profile but MUST NOT suppress normal environment-first credential precedence.
   Only a direct API or CLI profile override triggers suppression.
3. Suppressing top-level ``ENVIRONMENT`` MUST NOT make the provider unavailable
   as a named source. If the selected profile contains
   ``credential_source=Environment``, the environment credentials are used to
   call STS and the returned role credentials are the final identity.

This distinction allows a customer to select a profile for non-credential
settings such as region through ``AWS_PROFILE`` without unexpectedly disabling
process-wide environment credentials.

.. _aws-identity-resolvers-default-chain-named-credential-sources:

Named credential sources
========================

``credential_source`` is composition, not a second pass through the top-level
chain. The canonical providers accepted by ``credential_source`` are
``Environment``, ``EcsContainer``, and ``Ec2InstanceMetadata``, and a
``SourceIdentityProvider`` is required for each of them. The assume-role
provider requests exactly the named ``SourceIdentityProvider`` from the assembly
context:

- ``Environment``
- ``EcsContainer``
- ``Ec2InstanceMetadata``

The requested provider creates a resolver using the same ``ChainSetup``
environment, profile, endpoint configuration, and shared executor as the outer
assembly. Optional providers remain modular: the STS module MUST NOT directly
depend on the ECS or IMDS implementation modules. Because named-source
resolution is independent of top-level chain participation, an explicit profile
suppresses top-level ``Environment`` participation while still allowing
``credential_source=Environment``. If a requested source module is unavailable,
assembly MUST fail with an error identifying the canonical provider name and
SHOULD identify the module to install.

.. _aws-identity-resolvers-default-chain-recommended-packaging-for-new-aws-sdk-major-versions:

Recommended packaging for new AWS SDK major versions
====================================================

New AWS SDKs (and new major versions of existing AWS SDKs) SHOULD ship in the
core/default client artifact only those credential sources that resolve without
a service client or network call:

- JAVA_SYSTEM_PROPERTIES

- ENVIRONMENT

- SHARED_CONFIG

  - PROFILE_STATIC_KEYS
  - PROFILE_SESSION_KEYS
  - PROFILE_CREDENTIAL_PROCESS

Every source that requires a service client or a network round-trip SHOULD be a
separate, opt-in module:

- STS-backed sources (PROFILE_ASSUME_ROLE, PROFILE_WEB_IDENTITY,
  WEB_IDENTITY_TOKEN_ENV) → aws-credentials-sts
- SSO-backed sources (PROFILE_SSO_SESSION, PROFILE_LEGACY_SSO) →
  aws-credentials-sso
- IMDS (EC2_INSTANCE_METADATA) → aws-credentials-imds
- ECS/container HTTP (ECS_CONTAINER) → aws-credentials-ecs
- Login (PROFILE_LOGIN) → aws-credentials-login

Credential providers that are not part of the default chain and must be
configured explicitly SHOULD also ship as separate, opt-in modules. For example,
the :doc:`Cognito credentials
specification </aws/identity-resolvers/cognito-identity>` →
aws-credentials-cognito.

AWS SDKs MAY provide a meta-package that transitively depends on all standard
credential modules (STS, SSO, IMDS, ECS, Login, Cognito, etc.) for customers who
don't care about artifact size. Customers who want minimal dependencies use
individual modules.

.. _aws-identity-resolvers-default-chain-determining-where-to-add-a-new-chainidentityprovider:

Determining where to add a new ``ChainIdentityProvider``
========================================================

**When to add to the standard chain:**

1. The credential source is general-purpose (not tied to a single service).
2. The credential source has a cheap detection signal (env var, file existence)
   that can be checked without network calls.
3. The credential source is expected to be used by a significant portion of
   customers across services.
4. The credential source's priority relative to existing sources is
   well-defined.

**When not** **to add to the standard chain:**

1. The credential source fails the above criteria.
2. The credential source is service-specific. If it's commonly needed for that
   service, vend it as part of the service's client package. If it's niche, ship
   it as a standalone package. Either way, it uses ``Before``/``After``
   positioning (no new enum slot is needed).
3. The credential source is experimental or has unclear adoption. Ship it as a
   separate module with ``Before``/``After`` positioning first; promote to a
   standard slot once adoption is proven.

.. _aws-identity-resolvers-default-chain-adding-a-new-chainidentityprovider-to-the-standard-chain:

Adding a new ``ChainIdentityProvider`` to the standard chain
============================================================

1. Revise this specification. The revision defines the new slot's position,
   detection signal, and feature IDs.
2. Add a ``StandardProvider`` enum constant at the appropriate priority position
   with ``isDetected()`` and ``moduleSuggestion()``.
3. If config profile-based: add the corresponding credential source type to the
   loaded config (see the :doc:`configuration file
   specification </aws/client-customizations/config-files>`).
4. Implement a ``ChainIdentityProvider`` whose ``setup()`` reads from
   ``setup.profile()`` (profile-based) or environment variables
   (environment-based), declares ``featureIds()``, and calls
   ``setup.addResolver()`` or ``setup.addTerminalResolver()``.
5. Register via the language's plugin mechanism (e.g., ``META-INF/services`` in
   Java).
6. Users add the new module to their dependencies and register the provider if
   necessary.

.. _aws-identity-resolvers-default-chain-test-suites-for-aws-sdks:

Test suites for AWS SDKs
========================

AWS SDKs MUST pass, in addition to the identity chain conformance suite:

- Config file parser conformance suite (118 tests)
- Config file location conformance suite (10 tests)
- IMDS v2.1 conformance suite (13 tests)

.. _aws-identity-resolvers-default-chain-runner-contract-for-aws-sdks:

Runner contract for AWS SDKs
----------------------------

A conforming runner for an AWS SDK MUST implement the following mappings in
addition to those in the :doc:`identity chains
specification </guides/client-guidance/identity-chains>`. None of
these are expressible in the JSON; they are the fixed adapter every AWS SDK
writes once.

1. **Module tokens → artifacts.** ``installedModules`` and ``moduleSuggestions``
   use neutral tokens: ``core``, ``sts``, ``sso``, ``ecs``, ``imds``, ``login``.
   The runner maps each token to the AWS SDK's real module and to the
   ``StandardProvider`` slots that module claims (see the mapping in
   ``identity-chain-tests.schema.json``). ``core`` is always implicitly present.
   A slot has a registered provider only when its owning token is in
   ``installedModules``; this is how "pay for what you use" is exercised without
   a per-case classpath. Installed ``Environment``, ``EcsContainer``, and
   ``Ec2InstanceMetadata`` providers MUST also be available by canonical name as
   assume-role credential sources.

2. **Simulated sources.** The ``stsResponse``, ``ssoResponse``,
   ``httpResponse``, ``imdsResponse``, ``processResponse``, and ``loginToken``
   inputs stand in for network/subprocess calls. The runner registers, for each
   installed and applicable slot, a resolver that returns the corresponding
   pre-canned value (or error) instead of performing real I/O. The suite
   validates the chain *engine*, not the leaf source clients (those have their
   own suites, e.g. IMDS v2.1).

   When ``expected.assumeRoleCalls`` is present, the runner MUST also record the
   role ARN of each simulated ``AssumeRole`` call, in call order, and compare it
   to that list.

3. **Provider and slot names.** ``selectedProvider``, ``providersTried``, and
   ``assembledOrder`` use the canonical provider names from the :doc:`provider names
   specification </aws/identity-resolvers/default-chain>` (e.g.
   ``ProfileStaticKeys``, ``WebIdentityTokenEnv``, ``Ec2InstanceMetadata``). The
   runner MUST use these exact names for its providers, or map its internal
   names to them.

4. **Profile selection.** ``profileNameOverride`` represents explicit profile
   selection through a direct API or CLI option. The runner suppresses top-level
   ``Environment`` for this input, but leaves ``Environment`` available for
   ``credential_source=Environment``. ``AWS_PROFILE`` and, where supported,
   ``AWS_DEFAULT_PROFILE`` are ordinary environment inputs and do not suppress
   top-level environment credentials.

5. **Recursive profile assembly.** When ``PROFILE_ASSUME_ROLE`` is reached, the
   runner constructs and validates its source path during assembly. The runner
   MUST apply these rules:

   - The selected profile's role, including web identity, wins over its keys.
   - Nested source-profile keys terminate recursion.
   - Complete direct self-references are valid.
   - A ``role_arn`` with ``web_identity_token_file`` is web identity, never
     assume role, including in a source profile.
   - A nested web identity source resolves through the installed STS provider
     and returns ``stsResponse``. It is not an ``AssumeRole`` call, so the
     runner MUST NOT add it to ``assumeRoleCalls``.
   - A nested credential process source returns ``processResponse``.
   - These are assembly errors: incomplete self-references, missing profiles,
     source profiles with no eligible source, eligible sources whose module is
     not installed, unavailable named sources, and indirect cycles.

.. region-begin: aws-identity-resolvers-default-chain-credential-locations

.. _aws-identity-resolvers-default-chain-credential-locations:

Credential locations
====================

.. _aws-identity-resolvers-default-chain-credential-locations-definitions:

Definitions
-----------

Credentials Provider Chain – An ordered list of credentials providers and
locations used by clients and tools to search for credentials.

Credentials Location – A place where credentials can be accessed directly or
through one or more credentials providers or locations.

Credentials Provider – A standardized mechanism, defined in a specification, for
supplying credentials to a client or tool

.. _aws-identity-resolvers-default-chain-credential-locations-unsupported-locations:

Unsupported locations
---------------------

Some credential locations may not be supported by all clients. In such cases,
Clients that do not support specific locations MUST ignore them.

.. _aws-identity-resolvers-default-chain-credential-locations-locations-outside-the-standard-provider-slots:

Locations outside the standard provider slots
---------------------------------------------

The standard provider slots do not include the following locations. Clients that
support them SHOULD search them in this order, after the credential process
location and before the HTTP / ECS / container location:

+------------------+------------------+------------------+---------------------------------------------------------------------------------------------------------------------------+
| Location         | Clients and      | Description      | Documentation                                                                                                             |
|                  | tools support    |                  |                                                                                                                           |
+==================+==================+==================+===========================================================================================================================+
| Boto 2 config    | Boto / Python    | The credentials  | `Boto3                                                                                                                    |
| file             |                  | section of the   | docs <https://boto3.amazonaws.com/v1/documentation/api/latest/guide/credentials.html#boto2-configuration-file-support>`__ |
|                  |                  | boto2 config     |                                                                                                                           |
|                  |                  | file.            |                                                                                                                           |
+------------------+------------------+------------------+---------------------------------------------------------------------------------------------------------------------------+
| Windows AWS SDK  | .NET, Powershell | A profile in the | `AWS docs <https://docs.aws.amazon.com/sdk-for-net/v3/developer-guide/sdk-store.html>`__                                  |
| store            |                  | AWS SDK store    |                                                                                                                           |
+------------------+------------------+------------------+---------------------------------------------------------------------------------------------------------------------------+

.. _aws-identity-resolvers-default-chain-credential-locations-session-tokens:

Session tokens
--------------

Clients SHOULD take the session token if it is available when they resolve
credentials from JVM system properties, from environment variables, or from a
profile in the AWS shared config files.

.. _aws-identity-resolvers-default-chain-credential-locations-disabled-locations:

Disabled locations
------------------

If configuration is present that disables or makes a credential location
unavailable then the credential location MUST be ignored. An example of this
would be un-set environment variables required to get credentials using a web
identity token via environment variables or un-set environment variables
required to resolve static credentials.

.. _aws-identity-resolvers-default-chain-credential-locations-shared-config-and-credentials-files:

Shared config and credentials files
-----------------------------------

Clients that look at config files and credentials files separately SHOULD start
unifying profiles and properties from both files. There are edge cases that
might not be getting caught by these clients e.g. a profile duplicated several
times across different files should have their properties merged according to
the rules of the :doc:`configuration file
specification </aws/client-customizations/config-files>`.

Clients that have configuration to specify a file location to look for a profile
MUST only look at the specified location and MUST NOT merge properties and
profiles from other locations when a specific file is configured.

.. region-end: aws-identity-resolvers-default-chain-credential-locations

.. region-begin: aws-identity-resolvers-default-chain-provider-names

.. _aws-identity-resolvers-default-chain-provider-names:

Provider names
==============

Clients have a static set of canonical names for credential providers, and
customers can implement their own providers with their own names.

.. _aws-identity-resolvers-default-chain-provider-names-canonical-names:

Canonical Names
---------------

The following list includes every provider that any client supports, including
providers that have been deprecated. A client MUST NOT use any of these reserved
canonical names for a provider that is inconsistent with existing
implementations.

========================= ===========================
Credential Provider       Canonical Name
========================= ===========================
Boto2 Config File         ``Boto2Config``
Cognito Identity          ``CognitoIdentity``
Config File               ``SharedConfig``
Credentials File          ``SharedCredentials``
EC2 Config File           ``Ec2Config``
ECS Container             ``EcsContainer``
EC2 Instance Metadata     ``Ec2InstanceMetadata``
Environment Variables     ``Environment``
Java Classpath Properties ``JavaClasspathProperties``
Java System Properties    ``JavaSystemProperties``
.NET App Config           ``DotNetAppConfig``
.NET Encrypted Store      ``DotNetEncryptedStore``
STS Federated User        ``StsFederation``
Login                     ``Login``
========================= ===========================

.. _aws-identity-resolvers-default-chain-provider-names-customer-provider-names:

Customer Provider Names
-----------------------

Clients MUST allow customer implemented credential providers to register their
own canonical names. Clients MUST take steps to ensure that customer names are
backwards compatible. Clients MUST NOT allow customers to override built in
provider names.

To allow customers to provide named providers while maintaining backwards
compatibility, clients MUST document that the prefix ``custom`` SHOULD be used.
Clients MAY take steps to enforce this.

.. _aws-identity-resolvers-default-chain-provider-names-case-sensitivity:

Case Sensitivity
----------------

Clients MUST treat provider names case-insensitively. Clients SHOULD still
document and use the casing provided here. Clients MUST NOT accept other
transformations of these names, such as snake casing.

.. region-end: aws-identity-resolvers-default-chain-provider-names
