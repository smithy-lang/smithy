.. _aws-identity-resolvers-credential-refresh:

==================
Credential refresh
==================

This specification defines a common credential refresh framework for all
in-scope refreshable credential providers in clients. It defines four behaviors:
(1) clients cache credentials for all in-scope providers, (2) clients rate limit
calls to the credential source using jittered backoff when refresh fails, (3)
clients use cached credentials to sign requests when refresh fails, allowing the
service to decide whether to accept or reject the request, and (4) refresh
timing is consistent across clients.

.. _aws-identity-resolvers-credential-refresh-terms-and-definitions:

Terms and Definitions
=====================

+------------------------------+------------------------------------------------+
| Term                         | Definition                                     |
+==============================+================================================+
| **Credentials**              | AWS credentials (``AWSCredentialIdentity``):   |
|                              | an access key, secret key, and optional        |
|                              | session token. Credentials are a specialized   |
|                              | form of identity as defined by the Smithy      |
|                              | Reference Architecture (SRA), where identity   |
|                              | broadly represents who the customer is (e.g.,  |
|                              | tokens, API keys, AWS credentials).            |
+------------------------------+------------------------------------------------+
| **Credential Provider**      | A component that resolves AWS credentials from |
|                              | a source. In SRA terms, a credential provider  |
|                              | is an identity resolver                        |
|                              | (``IdentityResolver<AwsCredentialIdentity>``). |
|                              | It is a specialization of the broader identity |
|                              | resolver concept, which can resolve any        |
|                              | identity type.                                 |
+------------------------------+------------------------------------------------+
| **Credential Source**        | The service or endpoint that vends credentials |
|                              | to the client. Examples include IMDS, STS,     |
|                              | SSO, and HTTP/Container endpoints.             |
+------------------------------+------------------------------------------------+
| **Refreshable Credentials**  | Temporary credentials with an expiration time  |
|                              | that must be periodically refreshed from a     |
|                              | credential source.                             |
+------------------------------+------------------------------------------------+
| **Refresh Attempt**          | A single attempt by the client to obtain newer |
|                              | credentials from a credential source,          |
|                              | replacing the currently cached credentials.    |
+------------------------------+------------------------------------------------+
| **Advisory Refresh Window**  | The period before credential expiration during |
|                              | which the client attempts to refresh           |
|                              | credentials proactively. If refresh fails      |
|                              | during this window, the client continues using |
|                              | existing credentials without raising an error. |
+------------------------------+------------------------------------------------+
| **Mandatory Refresh Window** | The period immediately before credential       |
|                              | expiration during which the client blocks the  |
|                              | caller to attempt a synchronous refresh. If    |
|                              | refresh fails, the client continues using      |
|                              | cached credentials.                            |
+------------------------------+------------------------------------------------+
| **Cached Credentials**       | The most recently obtained credentials held by |
|                              | the client, which may be valid, expired, or    |
|                              | absent (if no credentials have been            |
|                              | successfully obtained yet).                    |
+------------------------------+------------------------------------------------+
| **Refresh Backoff**          | The duration the client waits before           |
|                              | attempting another credential refresh after a  |
|                              | failure.                                       |
+------------------------------+------------------------------------------------+
| **Static Stability**         | In this specification, the client-side         |
|                              | behavior of continuing to use cached           |
|                              | credentials when credential refresh fails,     |
|                              | keeping applications running during credential |
|                              | source outages.                                |
+------------------------------+------------------------------------------------+
| **Large Scale Event (LSE)**  | A widespread AWS event that affects multiple   |
|                              | services or regions, often leading to degraded |
|                              | performance or service interruptions. LSEs can |
|                              | last from several minutes to multiple hours.   |
+------------------------------+------------------------------------------------+

.. _aws-identity-resolvers-credential-refresh-scope:

Scope
=====

This specification applies to credential providers (SRA identity resolvers that
resolve ``AwsCredentialIdentity``) that vend refreshable credentials, as listed
below. Clients **MUST** cache credentials for all in-scope providers. Static
credential sources (environment variables, profile credentials, JVM system
properties, inline code) are not in scope.

The following credential providers are in scope for the full behavior defined in
this specification (caching and static stability):

========================= =======================
Provider                  Credential Source
========================= =======================
IMDS (EC2)                IMDS endpoint
Container/HTTP            HTTP endpoint
AssumeRole                STS
AssumeRoleWithWebIdentity STS + OIDC token
SSO                       SSO service
Login                     Sign-In service
Credential daemon         Local credential daemon
Cognito                   Cognito service
========================= =======================

The requirements of this specification apply only to in-scope credential
providers supported by a client. Clients are not required to implement
additional credential providers to comply with this specification.

In clients that allow a credential provider to be configured for a single
operation, that provider instance is typically short-lived and only performs the
initial fetch. It therefore does not reach a refresh where the static stability
behavior defined by this specification would apply.

The following providers are out of scope for this specification. This
specification does not require clients to change their existing caching, refresh
timing, or refresh failure behavior for these providers:

- Process
- Customer-provided

The client has no visibility into the credential source or the target service
for these providers. They may resolve credentials from non-AWS services that
reject expired credentials outright, so continuing to use expired credentials
could silently cause failures in systems outside the client's control. For this
reason they do not receive the static stability behavior defined in this
specification and continue to use their existing client-specific behavior.
Customers who want static stability for a custom or process provider can
implement it within their own provider, since they already control that
implementation.

The following provider is also out of scope because it manages its own caching
and refresh behavior independently, as defined in the :doc:`S3 Express One Zone
specification </aws/customizations/s3-customizations>`:

- S3 Express One Zone

This specification does not cover:

- Backend credential validation behavior. Some credential sources are backed by
  services that can validate previously issued credentials beyond their stated
  expiration. The backend contract that enables this is not part of this
  specification, which defines only the behavior of the client. Whether a
  credential source backend accepts expired credentials is outside the client's
  control. Clients **MUST NOT** refuse to sign requests solely because
  credentials are locally considered expired. If credentials are no longer
  valid, the target service will reject the request and return the failure. The
  :doc:`identity chains
  specification </guides/client-guidance/identity-chains>` defines a
  request-pipeline mechanism that routes such rejections back into the
  credential layer. See the `Invalidation on Authentication
  Failure <#invalidation-on-authentication-failure>`__ section for how this
  specification handles those rejections.
- How individual credential providers fetch credentials (covered by their
  respective specifications). This specification covers the refresh lifecycle
  that wraps those fetches.

.. _aws-identity-resolvers-credential-refresh-credential-refresh-lifecycle:

Credential Refresh Lifecycle
============================

This section defines the credential refresh lifecycle that all in-scope
refreshable credential providers **MUST** implement. The lifecycle governs when
credentials are refreshed, what happens when refresh fails, and how the client
transitions between credential states. The design rests on one central
principle: the client **MUST** always cache credentials and never discard them
due to a refresh failure. Once credentials have been successfully obtained, they
remain available until replaced by newer credentials from a successful refresh.
All resilience behavior in this specification depends on this guarantee.

The refresh lifecycle can be driven in two ways:

- **On-demand refresh.** The lifecycle runs only when a caller requests
  credentials, for example when signing a service call. This is the model the
  pseudocode below describes. If no caller needs credentials, no refresh is
  attempted.
- **Proactive refresh.** A background fetcher runs the lifecycle on its own
  schedule, independently of service calls, so that newer credentials are
  obtained as soon as they become available.

Both drivers move through the same credential states and both **MUST** follow
the shared requirements defined in the sections that follow, including refresh
behavior on failure, refresh timing, concurrency, and caching. The `Proactive
Refresh <#proactive-refresh>`__ section describes the background driver in more
detail.

At any point in time, the client is in one of five local credential cache
states. These states describe how the client decides whether to return cached
credentials, attempt a non-blocking refresh, or require a mandatory refresh.

1. **No credentials.** No credentials have been successfully obtained. This is
   the initial state before the first successful fetch. If a service call
   requires credentials while in this state, the client **MUST** attempt to
   fetch credentials from the credential source. All other callers **MUST**
   block until the fetch completes, since there are no cached credentials to
   return in the meantime. If the fetch fails, the client **MUST** raise an
   error.
2. **Valid credentials.** Cached credentials exist and are not within any
   refresh window. The client uses these credentials for service calls without
   attempting a refresh.
3. **Advisory refresh.** Cached credentials exist and are within the advisory
   refresh window but have not entered the mandatory refresh window. The client
   attempts to refresh proactively (without blocking the caller where possible).
   If refresh fails, the client **MUST** continue using the existing credentials
   and **MUST NOT** attempt another refresh until the refresh backoff has
   elapsed.
4. **Mandatory refresh.** Cached credentials exist and are within the mandatory
   refresh window, or have otherwise been marked as requiring refresh before the
   next use. The client **MUST** attempt to refresh and **MUST** block the
   caller until the attempt completes. If refresh fails, the client **MUST**
   continue using the cached credentials and **MUST NOT** attempt another
   refresh until the refresh backoff has elapsed.
5. **Expired credentials.** Cached credentials exist but have passed their
   expiration time. Behavior is the same as mandatory refresh: the client
   attempts to refresh if the refresh backoff has elapsed, and if refresh fails,
   continues using the cached credentials.

.. _aws-identity-resolvers-credential-refresh-resolution-flow:

Resolution Flow
---------------

The following pseudocode defines ``GetCredentials()``, the entry point of the
on-demand refresh path, ordered by credential state. ``GetCredentials()``
delegates to the helper methods defined in the subsections that follow. The
comments note where a refresh runs without blocking the caller and where
concurrent callers wait for and reuse an in-flight refresh. The
`Concurrency <#concurrency>`__ section defines these requirements in full.

.. code:: java

   GetCredentials() {
     // State 1: No credentials yet. Perform the initial fetch.
     // If it fails, raise an error.
     if cached_credentials is empty
       return FetchInitialCredentials()

     // State 2: Valid credentials. No refresh needed.
     if not RefreshNeeded()
       return cached_credentials

     // Backoff gate. A previous refresh failed and the refresh backoff has
     // not yet elapsed. Return cached credentials without calling the source.
     if RefreshRateLimited()
       return cached_credentials

     // State 3: Advisory refresh. Refresh without blocking the caller. If a
     // refresh is already in flight, return the cached credentials instead of
     // starting another. See the Concurrency section.
     if not MandatoryRefreshNeeded()
       return AttemptAdvisoryRefresh()

     // States 4 and 5: Mandatory refresh or expired credentials. Block the
     // caller. If a refresh is already in flight, wait for it and reuse its
     // result rather than starting another. See the Concurrency section.
     return AttemptMandatoryRefresh()
   }

Each step is explained in more detail below.

.. _aws-identity-resolvers-credential-refresh-fetchinitialcredentials:

FetchInitialCredentials
-----------------------

Called when no credentials have been obtained yet (State 1). The client fetches
from the credential source, caches the result, and returns it. All other callers
block until this completes. If the fetch fails because the source cannot be
reached or returns an error, the client raises the source error when it is
non-recoverable, or ``NoCredentialsError`` otherwise, since there are no cached
credentials to fall back on. ``NoCredentialsError`` is the error the client
raises when it cannot obtain credentials. It may be the source error itself or
wrap it. This specification does not define an error type, so clients keep the
errors they raise when they fail to obtain credentials.

.. code:: java

   FetchInitialCredentials() {
     // Blocking: the first caller performs the initial fetch; others wait on
     // the lock and reuse its result, so the source is contacted only once.
     acquire(refresh_lock)
     try {
       // Another caller may have completed the initial fetch while this caller
       // was blocked on the lock. Reuse their result if so.
       if cached_credentials is not empty
         return cached_credentials
       // A previous attempt returned a non-recoverable error that is still
       // cached. Raise it without calling the source.
       if NonRecoverableErrorCached()
         raise cached_error

       new_credentials, error = CallCredentialSource()
       // Credentials obtained without an expiration keep the client's existing
       // behavior except as defined in CallCredentialSource.
       if new_credentials is not empty
         // Success. Cache the credentials and clear any cached non-recoverable error.
         cached_credentials = new_credentials
         obtained_without_expiration = new_credentials.Expiration is null
         cached_error = null
         cached_error_expires_at = null
         return cached_credentials

       if IsNonRecoverableError(error)
         // Non-recoverable. Cache the error briefly so repeat calls re-raise it
         // without contacting the source, then raise to the caller.
         cached_error = error
         cached_error_expires_at = time.now() + uniform_random(1s, 5s)
         raise error

       raise NoCredentialsError
     } finally {
       release(refresh_lock)
     }
   }

.. _aws-identity-resolvers-credential-refresh-refreshneeded:

RefreshNeeded
-------------

Returns true once credentials reach the advisory refresh window, the outermost
of the three windows. The mandatory refresh window and expiration both fall
inside it, so this returns true in all three of the following states (see
`Refresh Timing <#refresh-timing>`__ for the window values):

- Cached credentials are within the advisory refresh window.
- Cached credentials are within the mandatory refresh window.
- Cached credentials have expired.

If none of these are true, the cached credentials are valid and the client
returns them without attempting a refresh. If ``Expiration`` is null, the client
follows its existing refresh behavior. See
`CallCredentialSource <#callcredentialsource>`__.

When this returns true, the client attempts a refresh unless it is rate-limited.
If ``MandatoryRefreshNeeded`` is false, the refresh is non-blocking and the
client calls ``AttemptAdvisoryRefresh``. If ``MandatoryRefreshNeeded`` is true,
the credentials are in the mandatory window or expired, so the refresh blocks
the caller and the client calls ``AttemptMandatoryRefresh``. On success, the
cached credentials are replaced and ``next_refresh_allowed_at`` is cleared. On
failure, the client **MUST** apply the refresh backoff and return the existing
cached credentials. Ensuring that only one refresh attempt runs at a time is
handled by the lock in those two methods, not by this check. See the
`Concurrency <#concurrency>`__ section.

.. _aws-identity-resolvers-credential-refresh-refreshratelimited:

RefreshRateLimited
------------------

Returns true when a previous refresh attempt failed and the refresh backoff has
not yet elapsed. While rate-limited, the client returns cached credentials
without contacting the credential source. ``next_refresh_allowed_at`` is the
timestamp set after a failed refresh (see `RefreshBackoff <#refreshbackoff>`__)
and is null otherwise.

.. code:: java

   RefreshRateLimited() {
     return next_refresh_allowed_at != null and time.now() < next_refresh_allowed_at
   }

.. _aws-identity-resolvers-credential-refresh-mandatoryrefreshneeded:

MandatoryRefreshNeeded
----------------------

Returns true when the time remaining until expiration is less than the mandatory
refresh window. Specifically, any of the following (see `Refresh
Timing <#refresh-timing>`__ for the window values):

- Cached credentials are within the mandatory refresh window.
- Cached credentials have expired.

If ``Expiration`` is null, the client follows its existing refresh behavior. See
`CallCredentialSource <#callcredentialsource>`__.

When this returns true, the client calls ``AttemptMandatoryRefresh`` unless the
refresh is rate-limited. On success the cached credentials are replaced and
``next_refresh_allowed_at`` is cleared. On failure, the client **MUST** apply
the refresh backoff and return the cached credentials.

.. _aws-identity-resolvers-credential-refresh-attemptadvisoryrefresh:

AttemptAdvisoryRefresh
----------------------

Performs an advisory refresh without blocking the caller. Only the caller that
acquires the lock contacts the credential source. If another caller is already
refreshing, this returns the cached credentials immediately rather than waiting.
After acquiring the lock, it re-checks ``RefreshNeeded`` and
``RefreshRateLimited``, since another caller may have refreshed or set the
backoff before this caller acquired the lock. On a successful refresh it
replaces the cached credentials and clears ``next_refresh_allowed_at``. On a
non-recoverable error it raises immediately, even though the cached credentials
are still valid, because further refresh attempts will not succeed without
customer action. On any other failure it applies the refresh backoff and returns
the existing cached credentials.

This method does not re-check ``MandatoryRefreshNeeded`` after acquiring the
lock. Once the lock is held, advisory and mandatory refresh do the identical
thing: call the source, then update the cached credentials on success or apply
the backoff on failure. A ``MandatoryRefreshNeeded`` check would therefore be a
no-op here. The only advisory-versus-mandatory difference is how the lock is
acquired, which has already happened at this point. If another caller or
``Invalidate()`` moves the credentials into the mandatory window, those
concurrent callers observe the mandatory state in ``GetCredentials`` and block
on this same lock, so no separate handling is required here.

.. code:: java

   AttemptAdvisoryRefresh() {
     // Non-blocking: if another caller is already refreshing, use the cached
     // credentials instead of starting a second refresh.
     lock_acquired = try_acquire(refresh_lock)
     if not lock_acquired
       return cached_credentials
     try {
       // Another caller may have refreshed while this caller was checking.
       // Re-check before contacting the credential source.
       if not RefreshNeeded()
         return cached_credentials
       // A previous attempt returned a non-recoverable error that is still
       // cached. Raise it without calling the source.
       if NonRecoverableErrorCached()
         raise cached_error
       if RefreshRateLimited()
         return cached_credentials

       new_credentials, error = CallCredentialSource()
       // A missing expiration is allowed only when the cached credentials
       // were obtained without an expiration. See CallCredentialSource.
       if new_credentials is not empty
           and (new_credentials.Expiration is not null
                or obtained_without_expiration)
           and (new_credentials.Expiration is null
                or new_credentials.Expiration > time.now())
           and new_credentials.AccessKeyId not in invalidated_access_key_ids
         // Success. Replace the cached credentials and clear any failure state
         // (refresh backoff, cached non-recoverable error and rejected keys).
         cached_credentials = new_credentials
         obtained_without_expiration = new_credentials.Expiration is null
         next_refresh_allowed_at = null
         cached_error = null
         cached_error_expires_at = null
         invalidated_access_key_ids.clear()
         return cached_credentials

       if IsNonRecoverableError(error)
         // Non-recoverable. Cache the error briefly so repeat calls re-raise it
         // without contacting the source, then raise to the caller.
         cached_error = error
         cached_error_expires_at = time.now() + uniform_random(1s, 5s)
         raise error

       // A rejection recorded while this refresh held the lock could not move
       // Expiration. Apply it now, so RefreshBackoff() sees no remaining
       // lifetime and returns 60-90 seconds.
       if cached_credentials.AccessKeyId in invalidated_access_key_ids
           and (cached_credentials.Expiration is null
                or cached_credentials.Expiration > time.now())
         cached_credentials.Expiration = time.now()

       // Refresh failed, or returned credentials that are expired, rejected or
       // missing an expiration when the cached credentials were obtained with
       // one. Apply the backoff and keep the cached credentials.
       next_refresh_allowed_at = time.now() + RefreshBackoff()
       return cached_credentials
     } finally {
       release(refresh_lock)
     }
   }

.. _aws-identity-resolvers-credential-refresh-attemptmandatoryrefresh:

AttemptMandatoryRefresh
-----------------------

Performs a mandatory refresh, blocking the caller until the attempt completes.
The first caller to acquire the lock contacts the credential source. All other
callers wait on the lock and reuse its result. After acquiring the lock, it
re-checks ``MandatoryRefreshNeeded`` and ``RefreshRateLimited``, since the
caller that held the lock may have already refreshed or set the backoff. Success
and failure handling are identical to ``AttemptAdvisoryRefresh``. On success it
replaces the cached credentials and clears ``next_refresh_allowed_at``. On a
non-recoverable error it raises immediately. On any other failure it applies the
refresh backoff and returns the cached credentials.

.. code:: java

   AttemptMandatoryRefresh() {
     // Blocking: the first caller performs the refresh; others wait on the
     // lock and reuse its result.
     acquire(refresh_lock)
     try {
       // The caller that held the lock may have already refreshed. Re-check
       // before contacting the credential source.
       if not MandatoryRefreshNeeded()
         return cached_credentials
       // A previous attempt returned a non-recoverable error that is still
       // cached. Raise it without calling the source.
       if NonRecoverableErrorCached()
         raise cached_error
       if RefreshRateLimited()
         return cached_credentials

       new_credentials, error = CallCredentialSource()
       // A missing expiration is allowed only when the cached credentials
       // were obtained without an expiration. See CallCredentialSource.
       if new_credentials is not empty
           and (new_credentials.Expiration is not null
                or obtained_without_expiration)
           and (new_credentials.Expiration is null
                or new_credentials.Expiration > time.now())
           and new_credentials.AccessKeyId not in invalidated_access_key_ids
         // Success. Replace the cached credentials and clear any failure state
         // (refresh backoff, cached non-recoverable error and rejected keys).
         cached_credentials = new_credentials
         obtained_without_expiration = new_credentials.Expiration is null
         next_refresh_allowed_at = null
         cached_error = null
         cached_error_expires_at = null
         invalidated_access_key_ids.clear()
         return cached_credentials

       if IsNonRecoverableError(error)
         // Non-recoverable. Cache the error briefly so repeat calls re-raise it
         // without contacting the source, then raise to the caller.
         cached_error = error
         cached_error_expires_at = time.now() + uniform_random(1s, 5s)
         raise error

       // A rejection recorded while this refresh held the lock could not move
       // Expiration. Apply it now, so RefreshBackoff() sees no remaining
       // lifetime and returns 60-90 seconds.
       if cached_credentials.AccessKeyId in invalidated_access_key_ids
           and (cached_credentials.Expiration is null
                or cached_credentials.Expiration > time.now())
         cached_credentials.Expiration = time.now()

       // Refresh failed, or returned credentials that are expired, rejected or
       // missing an expiration when the cached credentials were obtained with
       // one. Apply the backoff and keep the cached credentials.
       next_refresh_allowed_at = time.now() + RefreshBackoff()
       return cached_credentials
     } finally {
       release(refresh_lock)
     }
   }

.. _aws-identity-resolvers-credential-refresh-callcredentialsource:

CallCredentialSource
--------------------

Calls the credential source to obtain credentials. This includes whatever retry
behavior the provider's underlying client applies. Returns the credentials from
a successful response, or empty on failure.

A successful response can contain credentials whose ``Expiration`` is at or
before ``time.now()``, for example when IMDS continues to serve the last
credentials it received while the service that delivers credentials to it is
unreachable. How the client handles such a response depends on whether
credentials are already cached:

- **Initial fetch.** Nothing is cached, so the client **MUST** cache and return
  the expired credentials rather than raising. They are the only credentials
  available, and if the credential source's backend validates credentials it
  previously issued, the target service may accept the request. Because they are
  expired, the next ``GetCredentials()`` call attempts a mandatory refresh, and
  the refresh backoff applies if the source still cannot provide fresh
  credentials.
- **Refresh.** Credentials are already cached, so the client **MUST** treat the
  response as a failed refresh. It retains the cached credentials rather than
  replacing them with credentials that were already expired when received, and
  applies the refresh backoff.

A refresh that follows an ``Invalidate()`` and returns the rejected credentials
is also a failed refresh, as described in `Invalidate <#invalidate>`__.

Some in-scope credential sources do not guarantee an expiration. The IMDS,
container/HTTP, SSO and Cognito sources can return credentials whose expiration
is missing or null. A container endpoint, for example, can be any local process,
and the SSO and Cognito service models mark the field as optional. Clients that
apply the SSO service model's default see an expiration of 0 (1970-01-01)
instead, and **MUST** treat it as missing. Credentials without an expiration
cannot use the refresh windows, because those are computed from the expiration.

On the initial fetch, when one of these sources returns credentials without an
expiration, the client **SHOULD** keep its existing behavior for that provider.
If that existing behavior is an unhandled runtime error, the client **MUST**
raise an error that names the missing field instead.

Credentials obtained without an expiration keep the client's existing behavior
for their whole lifetime, including how a failed refresh is handled, except
after invalidation as described below. Until these credentials are invalidated,
the client **MAY** continue using the cached credentials after a failed refresh
and apply the refresh backoff, treating their remaining lifetime as unlimited.
The backoff is then a uniformly random duration between 60 and 600 seconds.

`Invalidate <#invalidate>`__ **MUST** also apply to credentials obtained without
an expiration. Once invalidated, these credentials follow the mandatory refresh
and failure handling behavior defined in this specification until they are
successfully replaced. This includes credentials whose access key ID
``Invalidate()`` recorded while the refresh lock was held. The in-flight
refresh's result is handled as described in `Invalidate <#invalidate>`__.

A refresh response without an expiration is treated as a failed refresh due to
the missing expiration only when the cached credentials were obtained with an
expiration. In that case, the client retains the cached credentials and applies
the refresh backoff. The client **MUST** make this determination based on
whether the credential source returned an expiration, as described above, rather
than whether invalidation set one. In the pseudocode,
``obtained_without_expiration`` reflects whether the currently cached
credentials were returned by the credential source without an expiration.
Invalidation doesn't modify it.

Sources whose responses require an expiration, such as STS, Sign-In and the
credential daemon, are not affected.

A failed refresh attempt **MUST NOT** discard existing cached credentials. The
client **MUST** retain whatever credentials it had before the failed attempt.

.. _aws-identity-resolvers-credential-refresh-isnonrecoverableerror:

IsNonRecoverableError
---------------------

Non-recoverable errors are reserved for cases where the provider has positive
knowledge that retrying the refresh is not expected to succeed without external
action. A credential provider **MAY** signal that a refresh failure is
non-recoverable. When the caching ``IdentityResolver`` receives a
non-recoverable error on the on-demand path, it **MUST NOT** apply the refresh
backoff and **MUST** raise the error to the caller immediately. This allows
providers to surface actionable errors (e.g., "run ``aws sso login``" or "please
reauthenticate") without the delay from the refresh backoff. On a proactive
(background) refresh there is no caller to raise to. In that case the fetcher
**MUST NOT** apply the refresh backoff, so that the next on-demand resolution
re-attempts the refresh and surfaces the error to the caller. See `Proactive
Refresh <#proactive-refresh>`__.

A non-recoverable error may be detected by the client before it contacts the
credential source, or returned by the credential source during an initial fetch
or refresh attempt. These are distinct from authentication failures returned by
a target service when a request is signed with cached credentials, which route
through the `Invalidate <#invalidate>`__ path described below and are not raised
by the refresh lifecycle.

The following errors are non-recoverable:

- **SSO:**

  - A cached SSO token that is missing or malformed, detected client-side before
    calling ``GetRoleCredentials``.
  - A cached SSO token that has expired and could not be refreshed, whether
    because it lacks the metadata needed to refresh it (no refresh token or
    client registration) or because the refresh attempt failed, is
    non-recoverable when there are no cached role credentials or they have
    expired. While the cached role credentials are still valid, the failure is
    recoverable, because they still authorize requests: the client keeps using
    them and applies the refresh backoff, and it **SHOULD** log that the SSO
    token could not be refreshed. A failure to refresh the SSO token while it
    has not yet expired is recoverable.
  - An ``UnauthorizedException`` returned by the SSO ``GetRoleCredentials``
    operation, indicating the SSO service rejected the token.

- **Login:**

  - A cached login token that is missing, malformed, or present but missing
    required fields, detected client-side before calling the Sign-In service.
  - An ``AccessDeniedException`` returned by the Sign-In ``CreateOAuth2Token``
    operation whose error member is ``TOKEN_EXPIRED``,
    ``USER_CREDENTIALS_CHANGED``, or ``INSUFFICIENT_PERMISSIONS``.
  - A ``ValidationException`` returned by the Sign-In ``CreateOAuth2Token``
    operation.

- **Credential daemon:**

  - A configuration error (``INVALID_CONFIG``) or an unsupported platform
    (``UNSUPPORTED_PLATFORM``), detected client-side before calling the daemon.
  - A ``credential/get`` error whose ``data.code`` is ``REAUTH_REQUIRED`` or
    ``CREDENTIAL_NOT_FOUND``.
  - A ``credential/get`` reply whose ``material.type`` the client doesn't
    support (``UNSUPPORTED_MATERIAL``).

- **STS:**

  - The following errors returned by STS, identified by error code rather than
    modeled exception type (since ``AccessDenied`` is not modeled as a distinct
    STS exception): ``AccessDenied``, ``IDPRejectedClaim``,
    ``InvalidIdentityToken``, ``MalformedPolicyDocument``,
    ``PackedPolicyTooLarge``, ``RegionDisabledException``.

The caching ``IdentityResolver`` holds the role credentials, so it decides
whether the failure to refresh an expired SSO token is recoverable. An SSO
provider that is separate from it reports an expired token it could not refresh
with an error the caching ``IdentityResolver`` can recognize, and the caching
``IdentityResolver`` classifies that error by the state of its cached role
credentials.

To protect the credential source from a caller that repeatedly requests
credentials after receiving a non-recoverable error, such as an application that
catches the error and retries in a loop, the client **MUST** cache the
non-recoverable error for a short, jittered period and re-raise the cached error
to subsequent callers without repeating the fetch or refresh attempt during that
period.

This applies to all non-recoverable errors, whether detected client-side before
contacting the credential source or returned by the credential source.

This short-lived error cache is separate from the refresh backoff described
above. When an attempt fails with a non-recoverable error, the client **MUST**
set ``cached_error`` to that error and ``cached_error_expires_at`` to
``time.now()`` plus a uniformly random duration between 1 and 5 seconds. The
error is still raised to the first caller immediately. Subsequent callers
receive the cached error until the cache duration elapses.

Once the cache duration elapses, the next request performs credential resolution
again. If the underlying issue has been resolved, for example when the customer
has re-run ``aws sso login`` or restored a deleted role, the attempt succeeds
and credentials recover automatically. The client does not need a separate
mechanism to detect that the issue has been resolved. A successful fetch or
refresh **MUST** clear the cached error.

The ``NonRecoverableErrorCached`` gate returns true while a cached
non-recoverable error is still within its cache duration. The client checks it
after acquiring the refresh lock, before contacting the credential source, and
re-raises the cached error when it returns true. ``cached_error_expires_at`` is
the timestamp set when a non-recoverable error is cached and is null otherwise.

.. code:: java

   NonRecoverableErrorCached() {
     return cached_error != null and time.now() < cached_error_expires_at
   }

.. _aws-identity-resolvers-credential-refresh-invalidate:

Invalidate
----------

``Invalidate()`` marks the credentials cached by the ``IdentityResolver`` for
refresh. It is called when a target service rejects credentials with an
authentication failure, as defined in the `Invalidation on Authentication
Failure <#invalidation-on-authentication-failure>`__ section.

When ``Invalidate()`` is called on the caching ``IdentityResolver`` covered by
this specification, it **MUST** set the cached credentials' ``Expiration`` to
``time.now()``, but only if it still holds the same identity that signed the
rejected request. The caller passes the rejected identity, and the resolver
compares it against its currently cached identity by a stable identifier. For
AWS credentials that identifier is the access key ID. This includes credentials
obtained without an expiration. See
`CallCredentialSource <#callcredentialsource>`__.

If they match, setting ``Expiration`` to ``time.now()`` routes the next call to
``GetCredentials()`` through the mandatory refresh path. If they do not match, a
concurrent refresh has already replaced the credentials and the rejection is
stale, so the resolver **MUST** leave the cached credentials unchanged.

``Invalidate()`` **MUST NOT** discard the cached credentials and **MUST NOT**
clear or bypass the refresh backoff. It can shorten an active backoff, as
described below.

If a previous refresh failed and the refresh backoff has not yet elapsed when
``Invalidate()`` is called, the next call to ``GetCredentials()`` returns the
cached credentials and does not contact the credential source. The client
attempts a fresh refresh only after the backoff elapses. This preserves the
static stability behavior during a credential source outage and ensures that
repeated service rejections do not result in repeated credential source calls.

If a refresh backoff is in effect when ``Invalidate()`` sets the cached
credentials' ``Expiration`` to ``time.now()``, and more than 90 seconds of it
remain, the client **MUST** shorten it to
``time.now() + uniform_random(60s, 90s)``, the backoff for credentials with no
remaining lifetime. The backoff still applies but ends sooner, to limit how long
the client keeps signing requests with credentials the service has rejected.

If the mandatory refresh succeeds, subsequent service calls are signed with
newly minted credentials. This is the common case when an underlying session has
been rotated or revoked but the credential source itself is healthy. If the
mandatory refresh fails, the client continues using cached credentials per the
rest of this specification.

If the refresh that ``Invalidate()`` triggers returns credentials with the same
stable identifier as the rejected credentials (for AWS credentials, the access
key ID), the client **MUST** treat it as a recoverable refresh failure: it keeps
the cached credentials and applies the refresh backoff. It **MUST NOT** treat
the response as a successful refresh. Some credential sources, such as IMDS,
container endpoints and the credential daemon, keep returning the same
credentials until they rotate. Treating that response as a success would clear
the refresh backoff, so every rejected request would trigger another call to the
source.

If the refresh lock is already held when ``Invalidate()`` is called, the client
**MUST NOT** wait for the lock. It **MUST** record the identifier of the
rejected credentials before returning, without replacing identifiers recorded by
other calls. When the refresh that holds the lock completes, the client checks
the result against the recorded identifiers. If the refresh returned credentials
with one of those identifiers, the refresh failed, as described above. If the
refresh returned credentials with a different identifier, the rejection no
longer applies and the client ignores it. The client **MAY** skip recording the
identifier if it can determine, without waiting for the lock, that the cached
credentials already have a different identifier.

If the refresh fails and the identifier of the cached credentials was recorded,
the client sets their ``Expiration`` to ``time.now()`` before it applies the
refresh backoff, so the backoff is the 60 to 90 seconds for credentials with no
remaining lifetime. The recorded identifiers are kept, and the next refresh is
checked against them. A rejection recorded after the refresh has checked the
recorded identifiers has no effect on that refresh. The next rejected request
invalidates the newly cached credentials.

In the pseudocode, ``invalidated_access_key_ids`` is the set of rejected access
key IDs that ``Invalidate()`` has recorded. A successful refresh clears it.
Clients **MAY** track rejected keys another way that has the same behavior.

.. code:: java

   Invalidate(rejected_identity) {
     // Non-blocking: if the lock is already held, a refresh or another
     // invalidate is in progress. Record the rejected key without waiting, so
     // that refresh treats a response with that key as a failure.
     if not try_acquire(refresh_lock)
       invalidated_access_key_ids.add(rejected_identity.AccessKeyId)
       return
     try {
       // Only invalidate if the cache still holds the identity that signed the
       // rejected request, compared by its stable identifier. A concurrent
       // refresh may have already replaced it, in which case the rejection is
       // stale and is ignored.
       if cached_credentials is not empty
           and cached_credentials.AccessKeyId == rejected_identity.AccessKeyId
         // Set Expiration to now so the next GetCredentials() routes through
         // the mandatory refresh path, subject to the refresh backoff.
         cached_credentials.Expiration = time.now()
         // Record the rejected key so a refresh that returns it again is
         // treated as a failure.
         invalidated_access_key_ids.add(rejected_identity.AccessKeyId)
         // A backoff armed while the credentials had lifetime left can last up
         // to 10 minutes. If more than 90 seconds remain, redraw it. With
         // Expiration now, RefreshBackoff() returns 60-90 seconds.
         if next_refresh_allowed_at is not null
             and next_refresh_allowed_at > time.now() + 90 seconds
           next_refresh_allowed_at = time.now() + RefreshBackoff()
     } finally {
       release(refresh_lock)
     }
   }

.. _aws-identity-resolvers-credential-refresh-token-backed-providers:

Token-Backed Providers
~~~~~~~~~~~~~~~~~~~~~~

A credential provider whose credentials come directly from a cached token, such
as Login, where the token's access token is the credentials, needs explicit
handling. Until that token reaches its own refresh window, the provider returns
it without contacting its source, so a refresh triggered by ``Invalidate()``
would return the rejected credentials and the caching ``IdentityResolver`` would
accept them as a successful refresh.

Such a provider **MUST** obtain new credentials from its source when the refresh
is due to an invalidation, even if the cached token has not reached its own
refresh window, unless the cached token already holds different credentials (for
example, because another process refreshed it). It **MUST NOT** return the
rejected credentials, including when the refresh fails: the provider **MUST**
report the failure to the caching ``IdentityResolver``, which handles it as any
other refresh failure. A recoverable failure keeps the cached credentials and
applies the refresh backoff, and a non-recoverable failure is raised to the
caller.

On any other refresh, when the provider calls its source and the call fails, the
provider **MUST** also report the failure to the caching ``IdentityResolver``
rather than return the credentials from the existing token. Otherwise the
caching ``IdentityResolver`` would treat the failure as a successful refresh, so
no refresh backoff would apply and every request would call the source again.

This takes precedence over a provider specification's requirement to keep using
the existing token after a failed refresh. The caching ``IdentityResolver``, not
the provider, continues using the cached credentials.

Clients **MAY** pass the rejected credentials' identifier (the access key ID) to
the provider so it can tell an invalidation from a routine refresh. The existing
matching on the access key ID means a stale rejection forces no refresh.

.. _aws-identity-resolvers-credential-refresh-refreshbackoff:

RefreshBackoff
--------------

Returns the duration the client waits before attempting another credential
refresh after a failure. The backoff scales with the remaining lifetime of the
cached credentials, so that credentials close to expiring are retried sooner,
giving the client more chances to refresh them before they expire. The client
**MUST** compute the backoff as shown in the pseudocode below. The client picks
a uniformly random delay of at least 60 seconds, with an upper bound of half the
remaining lifetime, kept between 90 and 600 seconds. The 90-second minimum for
the upper bound keeps the delay jittered near and after expiration, so that
clients do not all retry after exactly one minute.

==================================== ================
Remaining lifetime                   Backoff range
==================================== ================
20 minutes or more                   1 to 10 minutes
10 minutes                           1 to 5 minutes
5 minutes                            1 to 2.5 minutes
3 minutes or less, including expired 1 to 1.5 minutes
==================================== ================

After a failed refresh, the client **MUST** set ``next_refresh_allowed_at`` to
``time.now() + RefreshBackoff()``. Subsequent calls to ``GetCredentials()``
check this value through ``RefreshRateLimited()`` and skip calling the
credential source until ``next_refresh_allowed_at`` has been reached.

The client **MUST NOT** cap the number of refresh cycles. The client continues
attempting to refresh credentials until a refresh attempt succeeds.

The client measures the refresh backoff on the same wall-clock time as
credential expirations and refresh windows. Behavior when the system clock
changes, for example a backoff that lasts longer or ends early after a clock
step, is out of scope for this specification.

.. code:: java

   RefreshBackoff() {
     // Scales with the remaining lifetime of the cached credentials, between
     // 1 and 10 minutes. The caller adds this to time.now() to compute
     // next_refresh_allowed_at.
     // Credentials without an expiration have unlimited remaining lifetime.
     remaining = cached_credentials.Expiration is null
         ? unlimited
         : max(cached_credentials.Expiration - time.now(), 0)
     upper = max(90 seconds, min(remaining / 2, 600 seconds))
     return uniform_random(60 seconds, upper)
   }

.. _aws-identity-resolvers-credential-refresh-proactive-refresh:

Proactive Refresh
-----------------

A proactive fetcher runs the refresh lifecycle on a background schedule rather
than waiting for a ``GetCredentials()`` call. Some clients do this with a
background timer that periodically looks for new credentials, while service
calls continue to sign with whatever credentials are currently cached. Because
the fetcher runs in the background, it **MUST NOT** block a caller that can be
served cached credentials. A caller in the mandatory refresh window, or whose
credentials have expired, waits for the in-flight refresh, as
`Concurrency <#concurrency>`__ requires.

A client **SHOULD** consider a proactive fetcher when its language supports
background work and when holding the freshest possible credentials improves
durability.

A proactive fetcher **MAY** look for newer credentials at any time, including
before the advisory refresh window opens. This earlier timing is the only way a
proactive fetcher departs from the refresh timing this specification defines. In
every other respect it **MUST** follow the same requirements as the on-demand
path:

- **Caching.** Credentials are cached, and a failed refresh **MUST NOT** discard
  or invalidate the cached credentials.
- **Rate limiting.** After a recoverable refresh failure, the fetcher **MUST**
  apply the jittered refresh backoff before contacting the credential source
  again. A non-recoverable error **MUST NOT** set the refresh backoff, so the
  next on-demand refresh can surface the error to the caller.
- **Use of cached credentials on failure.** When a background refresh fails, the
  client **MUST** retain the cached credentials and continue using them for
  service calls. A non-recoverable error is surfaced on the next on-demand
  refresh, where a caller is available to receive it.

A client that implements a proactive fetcher while following these requirements
is fully compliant with this specification.

.. _aws-identity-resolvers-credential-refresh-refresh-behavior:

Refresh Behavior
================

When a credential refresh attempt fails, the client **MUST** continue using the
cached credentials to sign requests rather than raising an error or discarding
them, even when those credentials are past their ``Expiration``. The service
will determine whether to accept or reject the request. The client **MUST** also
rate-limit subsequent refresh attempts using the backoff duration defined in
`RefreshBackoff <#refreshbackoff>`__ to reduce load on the credential source
during outages.

SRA-compliant clients **MUST** implement this refresh behavior in the
``IdentityResolver`` responsible for caching resolved identities and managing
the refresh lifecycle. The behavior **MUST** be applied consistently across all
in-scope credential sources rather than reimplemented separately by each source
resolver.

Pre-SRA clients **SHOULD** implement the behavior in the shared credential
caching layer. Existing clients that cannot restructure their credential classes
without breaking backwards compatibility **MAY** implement this behavior at the
provider level, but **MUST** ensure consistent behavior across all in-scope
providers.

.. _aws-identity-resolvers-credential-refresh-static-stability-for-imds:

Static Stability for IMDS
-------------------------

Clients that implement static stability for IMDS **SHOULD** adopt the refresh
lifecycle defined in this specification, to ensure consistent behavior across
all in-scope providers. Clients that implement static stability by extending the
cached credentials' ``Expiration`` to defer the next refresh **SHOULD** migrate
to the refresh backoff, which tracks the retry interval separately instead of
extending ``Expiration`` beyond the credentials' actual expiry.

.. _aws-identity-resolvers-credential-refresh-failed-refresh-messaging:

Failed Refresh Messaging
------------------------

When the client applies the refresh backoff after a failed refresh, it **MUST**
log a message that includes the error from the credential source and informs the
customer when the next refresh will be attempted.

Recommended wording:

   "Credential refresh failed: ``<error from credential source>``. The SDK will
   continue using cached credentials. A refresh of these credentials will be
   attempted again after ``<n>`` seconds."

Where ``<n>`` is the number of seconds until ``next_refresh_allowed_at``.

.. _aws-identity-resolvers-credential-refresh-refresh-timing:

Refresh Timing
==============

This section defines the expiration-based refresh windows used by the on-demand
``GetCredentials()`` path. Clients **MUST** implement two refresh windows: an
advisory window and a mandatory window.

The advisory window defines when the client begins attempting to refresh
credentials based on expiration. It does not prevent a client from looking for
newer credentials earlier through a proactive fetcher or background refresh
mechanism. See the `Proactive Refresh <#proactive-refresh>`__ section. Clients
with an existing refresh schedule that is more appropriate for a specific
provider, such as IMDS, **SHOULD** retain that schedule when that schedule
refreshes credentials earlier than the advisory window.

This specification does not define customer configuration for the refresh
windows and does not prescribe a configuration mechanism. Where a client exposes
configuration for the advisory or mandatory refresh window and a customer has
set a value, the client **MUST** respect the configured value instead of
computing the window as defined in the sections below. Clients that do not
support configuring a window are not required to add configuration and **MUST**
compute the window as defined below. If a client supports configuring both
windows, it **MUST** reject as invalid any configuration in which the mandatory
refresh window exceeds the advisory refresh window.

.. _aws-identity-resolvers-credential-refresh-advisory-refresh-window:

Advisory Refresh Window
-----------------------

The advisory refresh window is the outer expiration-based window. When
credentials enter this window, the client attempts to refresh proactively,
without blocking the caller where possible. If the refresh attempt fails, the
client **MUST** continue using the existing credentials and **MUST NOT** attempt
another refresh until the refresh backoff has elapsed.

When no advisory refresh window has been explicitly configured, the client
**MUST** compute the effective advisory refresh window from the lifetime of the
credentials it receives from the credential source. After successfully obtaining
credentials, the client **MUST** compute the credential lifetime as
``Expiration`` minus the current time and select the effective advisory refresh
window from the following table:

============================= =======================
Credential lifetime           Advisory refresh window
============================= =======================
<= 20 minutes                 5 minutes
> 20 minutes and < 90 minutes 15 minutes
>= 90 minutes                 60 minutes
============================= =======================

The effective advisory refresh window is fixed for that set of credentials until
the client successfully refreshes and obtains a new set of credentials. If an
advisory refresh attempt fails, the client **MUST NOT** recompute the window for
the same credentials. Instead, the client **MUST** defer the next refresh
attempt according to the refresh backoff defined in
`RefreshBackoff <#refreshbackoff>`__. When a later refresh attempt succeeds and
returns a new set of credentials, the client **MUST** compute a new effective
advisory refresh window for those credentials.

.. _aws-identity-resolvers-credential-refresh-mandatory-refresh-window:

Mandatory Refresh Window
------------------------

The mandatory refresh window is the inner window, closer to expiration. When
credentials enter this window, the client **MUST** block the caller until the
refresh attempt completes. If refresh fails, the client **MUST** continue using
existing credentials and **MUST NOT** attempt another refresh until the refresh
backoff has elapsed.

The mandatory refresh window **SHOULD** be 1 minute before expiration. The
mandatory refresh window **MUST NOT** exceed the advisory refresh window.

If a credential's lifetime is shorter than the mandatory refresh window, the
client will resolve credentials on each call. Clients are not required to reduce
the mandatory refresh window for this case.

Credentials may also enter the mandatory refresh path before expiration when
they are invalidated after a target service rejects them. See the `Invalidation
on Authentication Failure <#invalidation-on-authentication-failure>`__ section.

.. _aws-identity-resolvers-credential-refresh-concurrency:

Concurrency
===========

A single lock coordinates all access to ``cached_credentials``, so that only one
caller contacts the credential source at a time and concurrent operations cannot
interfere with one another. A refresh that another caller is currently
performing is described as *in flight*.

When multiple service calls require credentials simultaneously, the client
**MUST** ensure that only one refresh attempt is in flight at a time. The client
**MUST NOT** allow multiple callers to each trigger their own refresh attempt.
This prevents a swarm of concurrent callers from overwhelming the credential
source when cached credentials need refreshing.

The behavior for waiting callers depends on the current credential state:

- **Advisory refresh:** One caller performs the refresh. Other callers
  **SHOULD** return immediately with the existing cached credentials rather than
  waiting for the refresh to complete. Clients that cannot return cached
  credentials to other callers during a refresh (for example, due to
  architectural constraints) **MAY** block all callers until the refresh
  completes, but **MUST** return the existing credentials if the refresh fails.
- **Mandatory refresh or expired credentials:** One caller performs the refresh.
  All other callers **MUST** wait for the in-flight refresh to complete and
  reuse the same result.

The ``AttemptAdvisoryRefresh`` and ``AttemptMandatoryRefresh`` pseudocode in the
`Credential Refresh Lifecycle <#credential-refresh-lifecycle>`__ section shows
the locking pattern clients **SHOULD** use to enforce these requirements. That
pseudocode uses two lock operations: ``try_acquire``, which returns immediately
with a boolean indicating whether the lock was obtained, and ``acquire``, which
blocks until the lock is obtained. Advisory refresh uses ``try_acquire`` so a
caller never waits. Mandatory refresh uses ``acquire`` so callers block and
reuse the in-flight result. In both cases the caller re-checks the credential
state after acquiring the lock so it does not refresh credentials that another
caller just replaced. Implementations **MAY** use any equivalent mechanism that
achieves the same behavior.

Beyond the refresh methods, ``Invalidate()`` also mutates ``cached_credentials``
and **MUST** use the same lock. It compares the rejected identity's stable
identifier against the cached credentials and conditionally sets ``Expiration``.
This compare-and-set **MUST** be atomic so that a concurrent refresh cannot
replace the credentials between the comparison and the mutation. Clients
**SHOULD** use the refresh lock that already guards ``cached_credentials``. The
one exception is when the lock is already held. ``Invalidate()`` then records
the rejected identifier without waiting, as described in
`Invalidate <#invalidate>`__, and that write **MUST** be safe for concurrent
access. The trigger for ``Invalidate()`` is defined in the `Invalidation on
Authentication Failure <#invalidation-on-authentication-failure>`__ section.

.. _aws-identity-resolvers-credential-refresh-invalidation-on-authentication-failure:

Invalidation on Authentication Failure
======================================

The refresh lifecycle is normally driven by credential expiration. However,
credentials can also become invalid before they expire. An external action, such
as a session being revoked or an IAM role being deleted, can cause a target
service to reject credentials the client still considers valid. In this case the
client has no expiration-based signal that a refresh is needed, and without
intervention it would continue signing requests with the same rejected
credentials until they expire on their own.

To handle this, the client invalidates its cached credentials when a target
service reports that they are no longer valid. Invalidation marks the cached
credentials for refresh so that the next call obtains new credentials, while
preserving the static stability and rate-limiting behavior defined elsewhere in
this specification.

The :doc:`identity chains
specification </guides/client-guidance/identity-chains>` defines the
generic ``invalidate(I rejectedIdentity)`` method of the ``IdentityResolver<I>``
interface, and requires the credential chain to register a request-pipeline
component that calls it when a target service rejects a request. This
specification defines when invalidation is triggered and how the caching
``IdentityResolver`` reacts to it.

.. _aws-identity-resolvers-credential-refresh-trigger:

Trigger
-------

When a target service rejects a request with an authentication error indicating
the credentials are no longer valid, the client **MUST** call ``Invalidate()``
on the ``IdentityResolver`` that produced those credentials. The following error
codes are authentication failures for the purposes of this specification, unless
the operation that was called models the error:

- ``ExpiredToken``
- ``ExpiredTokenException``

A few operations model ``ExpiredTokenException`` for failures unrelated to the
signing credentials, such as an expired token in the request input. Refreshing
credentials cannot resolve those failures, so the client **MUST NOT** call
``Invalidate()`` for a modeled error. An operation models an error when the
returned error code matches the code of one of the error shapes that operation
declares. An error shape's code is the one the model specifies for it, or the
shape's name when the model specifies none. Errors declared at the service level
apply to every operation. Clients that cannot determine whether an error is
modeled for the operation that was called **MUST** treat it as modeled if the
service models it for any operation.

The client **MUST NOT** treat generic authorization errors such as
``AccessDenied`` as a trigger for invalidation. An authorization error means the
credentials are valid but lack permission for the operation. Refreshing them
would produce credentials with the same permissions and cannot resolve the
failure.

.. _aws-identity-resolvers-credential-refresh-behavior:

Behavior
--------

``Invalidate()`` routes the next ``GetCredentials()`` call through the mandatory
refresh path. The full behavior of ``Invalidate()``, including its interaction
with the refresh backoff, is defined in the `Invalidate <#invalidate>`__
section. Invalidation does not discard the cached credentials and does not
bypass the refresh backoff. This means a credential source outage cannot turn a
flood of service rejections into a flood of refresh attempts.

The request that received the rejection is retried according to the :doc:`retry
strategies specification </additional-specs/retry-strategies/index>`,
which classifies unmodeled ``ExpiredToken`` and ``ExpiredTokenException`` errors
as retryable invalid credential errors. Because invalidation routes the next
credential resolution through the mandatory refresh path, a retry attempt that
resolves identity again obtains refreshed credentials if the refresh succeeds.
If the refresh backoff is active when the rejection arrives, the request is
still retried, but the retry attempt receives the same cached credentials.

.. _aws-identity-resolvers-credential-refresh-matching-the-failed-credentials:

Matching the Failed Credentials
-------------------------------

A concurrent refresh may replace the cached credentials between the time a
request is signed and the time its rejection arrives. Invalidating in that case
would mark valid, freshly obtained credentials for an unnecessary refresh.

To prevent this, the caching ``IdentityResolver`` **MUST** invalidate only when
the credentials that signed the rejected request are still the credentials it
currently holds, compared by a stable identifier. The rejected identity is
passed to ``Invalidate()``, and the resolver compares its stable identifier
against that of its currently cached identity, invalidating only on a match. For
AWS credentials this identifier is the access key ID.

.. _scope-1:

Scope
-----

Clients **MUST** detect target-service authentication failures and call
``Invalidate()`` in response. Clients that have aligned to the SRA **SHOULD**
perform this detection with an interceptor that inspects the service response
after a failed attempt and calls ``Invalidate()``. Clients that have not
implemented the SRA **MAY** use an equivalent request-pipeline mechanism of
their choosing.

.. _aws-identity-resolvers-credential-refresh-retry-behavior-within-a-refresh-attempt:

Retry Behavior Within a Refresh Attempt
=======================================

This specification defines the behavior between refresh attempts (the refresh
cycle). It does not define the retry behavior within a single refresh attempt.

This specification treats the entire refresh attempt, including any retries the
underlying client or provider performs, as a single unit. When that unit
completes:

- If it succeeded, the refresh attempt succeeded.
- If it failed (all retries exhausted or a non-retryable error), the refresh
  attempt failed and the refresh backoff applies.

Provider-specific specifications **MAY** define additional retry behavior within
a refresh attempt. For example, the :doc:`web identity
specification </aws/identity-resolvers/web-identity>` specifies
retrying with a reloaded OIDC token on ``ExpiredToken`` errors. Such
provider-specific retry behavior is outside the scope of this specification and
**MUST** be completed before the refresh attempt is considered failed.

.. _aws-identity-resolvers-credential-refresh-credential-caching:

Credential Caching
==================

Clients **MUST** cache credentials in memory for all in-scope providers to
reduce calls to credential sources and improve performance. Once credentials
have been successfully obtained, they remain available until replaced by newer
credentials from a successful refresh. A failed refresh **MUST NOT** discard or
invalidate cached credentials. This applies to all in-scope refreshable
credential provider instances, including those created directly rather than
through the default credential chain, since caching is a property of the
provider rather than of the chain it belongs to.

The refresh lifecycle defined in this specification (advisory refresh, mandatory
refresh, backoff on failure) governs when cached credentials are refreshed. This
lifecycle is owned by the caching ``IdentityResolver``, not by the credentials
themselves. The underlying credential provider resolves credentials from its
source and **SHOULD NOT** implement its own refresh timing or rate-limiting
logic. The behavior defined in this specification provides a consistent
mechanism across all in-scope providers.

.. _aws-identity-resolvers-credential-refresh-sharing-the-default-credential-provider:

Sharing the Default Credential Provider
---------------------------------------

Clients **SHOULD** allow a single default credential provider instance to be
shared across all clients within a process that use the default credential chain
(see the :doc:`default credential chain
specification </guides/client-guidance/identity-chains>`, for
example, by sharing through a session object or by injecting the same provider
instance into each client). When the provider is shared, the refresh lifecycle
applies once to the shared instance rather than independently per client. The
concurrency requirements in this specification already account for multiple
callers accessing the same provider simultaneously. Clients **SHOULD NOT**
implement this sharing through a process-wide global singleton.

Clients whose clients can be created from a shared object, such as a session or
a loaded configuration, **SHOULD** cache credentials in that object rather than
per client, so every client created from it shares the same credentials. A
process-wide global does not count as such an object. A client without one is
not expected to share credentials automatically, and customers can still share
them by passing the same credential provider to each client.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `credential-refresh-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/credential-refresh-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/credential-refresh-tests.schema.json>`__:
  Test cases for the credential refresh lifecycle of the caching identity resolver: cached credential states, refresh windows, refresh backoff, non-recoverable errors, and invalidation. 26 tests.
