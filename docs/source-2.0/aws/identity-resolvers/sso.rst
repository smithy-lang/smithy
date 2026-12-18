.. _aws-identity-resolvers-sso:

===
SSO
===

This specification defines a credential provider that exchanges a resolved SSO
login token for temporary AWS credentials. For more information on retrieving
and caching an SSO login token see the related :doc:`SSO session files
specification </aws/identity-resolvers/sso>`. For more information on
token providers and bearer authentication see the related :doc:`token providers
specification </additional-specs/bearer-token-resolvers/token-identities>`.

The AWS SSO credential provider is a profile-based provider that clients SHOULD
support as part of the default credential chain.

.. _aws-identity-resolvers-sso-profile-format:

Profile format
==============

The SSO credential provider MUST support both the profile format defined for the
:doc:`SSO token
provider </additional-specs/bearer-token-resolvers/token-identities>`
and the legacy profile format defined here. If either the ``sso_account_id`` or
``sso_role_name`` configurations values are present the profile MUST be resolved
by the SSO credential provider.

.. _aws-identity-resolvers-sso-profile-using-ssotokenprovider-format:

Profile using SSOTokenProvider Format
-------------------------------------

Profiles configured for the SSO credential provider using the SSO Token Provider
MUST use the following format:

::

   [profile sso-profile]
   sso_session = dev
   sso_account_id = 012345678901
   sso_role_name = SampleRole

   [sso-session dev]
   sso_region = us-east-1
   sso_start_url = https://d-abc123.awsapps.com/start

For details on the profile format and the required fields, see the :doc:`SSO token
provider
specification </additional-specs/bearer-token-resolvers/token-identities>`.
For more information on parsing the sso-session configuration section see the
``SSO Session Definition`` section of the :doc:`configuration file
specification </aws/client-customizations/config-files>`. In addition
to the fields specified for the ``SSOTokenProvider``, the profile MUST also
include the ``sso_account_id`` and the ``sso_role_name``.

If the profile and the ``sso-session`` both contain ``sso_region`` or
``sso_start_url`` then clients MUST validate that the values in both the profile
and ``sso-session`` match. If either the ``sso_region`` or ``sso_start_url``
differ between the profile and ``sso-session``, then clients MUST raise a
validation error.

.. _aws-identity-resolvers-sso-legacy-profile-format:

Legacy Profile Format
---------------------

Legacy profiles configured to use the SSO credential provider MUST meet the
following format:

::

   [profile sample-profile]
   sso_account_id = 012345678901
   sso_region = us-east-1
   sso_role_name = SampleRole
   sso_start_url = https://d-abc123.awsapps.com/start-beta

- ``sso_account_id`` - The AWS account ID that temporary AWS credentials will be
  resolved for.
- ``sso_region`` - The AWS region where the SSO directory for the given
  ``sso_start_url`` is hosted. This is independent of the general ``region``
  configuration and MUST NOT be conflated.
- ``sso_role_name`` - The corresponding IAM role in the AWS account that
  temporary AWS credentials will be resolved for.
- ``sso_start_url`` - The start URL is provided by the SSO service via the
  console and is the main URL customers use to login to their SSO directory.
  This is also sometimes referred to as the "User Portal URL". This URL is
  currently used by customers to log in to the SSO web interface for AWS console
  access and copy-pasting SSO credentials.

In the case that one or more of these four configuration values is missing from
the legacy profile the SSO credential provider MUST raise an exception that the
profile is invalid. That is, in order to properly resolve temporary AWS
credentials through the legacy token flow all four configuration values are
required.

For example, the following legacy profile would be ignored by the SSO credential
provider as neither the ``sso_account_id`` nor ``sso_role_name`` are present:

::

   [profile ignored-profile]
   sso_region = us-east-1
   sso_start_url = https://d-abc123.awsapps.com/start-beta

The following are examples of legacy profiles that would be recognized by the
SSO credential provider but would result in an exception because required
configuration values are missing:

::

   [profile missing-role-name]
   sso_account_id = 012345678901
   sso_region = us-east-1
   sso_start_url = https://d-abc123.awsapps.com/start-beta

   [profile missing-account-id]
   sso_role_name = SampleRole
   sso_region = us-east-1
   sso_start_url = https://d-abc123.awsapps.com/start-beta

   [profile missing-region]
   sso_account_id = 012345678901
   sso_role_name = SampleRole
   sso_start_url = https://d-abc123.awsapps.com/start-beta

.. _aws-identity-resolvers-sso-acquiring-aws-credentials:

Acquiring AWS Credentials
=========================

First, the ``SSOCredentialProvider`` should acquire a token, either using the
SSOTokenProvider or the legacy flow described in Legacy Token Acquisition. The
token MUST NOT be cached in memory and every attempt to resolve credentials MUST
result in reloading the token to ensure the latest token is being used.

Concrete AWS credentials are retrieved using the ``SSO`` data plane service. The
client for this service MUST be constructed with the client region as specified
in the ``sso_region`` profile configuration. The client MAY explicitly specify
anonymous credentials or configure the client to be unsigned though this SHOULD
NOT be required by the client for the client to function. The
``GetRoleCredentials`` operation MUST be called with the following parameters:

- ``AccountId`` - The AWS account ID that contains the designated role. This
  corresponds to the ``sso_account_id`` in the profile configuration.
- ``RoleName`` - The name of the IAM role to be used. This corresponds to the
  ``sso_role_name`` in the profile configuration.
- ``AccessToken`` - The access token previously acquired.

Upon success the operation returns the following for concrete AWS credentials:

- ``AccessKeyId`` - The access key id for the temporary credentials.
- ``SecretAccessKey`` - The secret access key for the temporary credentials.
- ``SessionToken`` - The session token for the temporary credentials.
- ``Expiration`` - The expiration of the temporary credentials as a ``long`` in
  epoch milliseconds. This is not modeled as a ``timestamp`` like the STS
  ``AssumeRole`` response and any conversions to a ``timestamp`` must be done
  manually.

These credentials SHOULD be cached, though this specification provides no
particular guidance on where or how.

.. _aws-identity-resolvers-sso-acquiring-a-token:

Acquiring a Token
=================

If the profile contains ``sso_session``, clients MUST use the
``SSOTokenProvider`` to obtain a token. The ``SSOCredentialProvider`` MUST get a
token from the ``SSOTokenProvider`` each time the ``GetRoleCredentials``
operation is called to acquire or refresh AWS Credentials. If the profile does
not contain ``sso_session`` and meets the requirements for the legacy profile
format, clients MUST follow the Legacy Token Acquisition behavior defined in the
Legacy Token Acquisition section.

.. _aws-identity-resolvers-sso-legacy-token-acquisition:

Legacy Token Acquisition
========================

The ``SSOCredentialProvider`` MUST read a cached token from disk only when
``sso_session`` is not set on the profile and the profile is a valid legacy
profile.

For the given ``sso_start_url`` profile configuration generate the cached token
location as described in Token location. If the cached token does not exist or
is improperly formatted the SSO credential provider MUST raise an exception
stating that the cached token was invalid and the SSO login flow must be ran to
generate a new SSO login token. If a client implements the SSO login flow the
exception SHOULD include guidance on how to perform the login flow. If a client
relies on the AWS CLI's implementation of the login flow the following exception
message MAY be used:

::

   The SSO session associated with this profile has expired or is
   otherwise invalid. To refresh this SSO session run aws sso login
   with the corresponding profile.

The loaded token from disk MUST NOT be cached in memory and every attempt to
resolve credentials from the SSO login token MUST result in reloading the token
from disk to ensure the latest token is being used.

Clients MUST use the cached token until its ``expiredAt`` time. However, it's
important to note that even if the token is still valid according to the
expiration time the token may have been invalidated on the server side and the
``GetRoleCredentials`` API flow may still fail.

The SSO credential provider MUST NOT implicitly initiate the SSO Login flow in
the case of a missing or otherwise invalid cached token. However, the credential
provider MAY optionally accept a callback that is invoked when the token enters
the expiration window.

.. _aws-identity-resolvers-sso-token-format:

Token format
------------

The SSO credential provider legacy flow assumes that an SSO login token has
already been resolved and cached to disk. For more information on retrieving an
SSO login token see the :doc:`SSO session files
specification </aws/identity-resolvers/sso>`.

The cached token is a JSON file in the following format:

.. code:: json

   {
       "accessToken": "base64string",
       "expiresAt": "2019-11-14T04:05:45Z",
       "region": "us-west-2",
       "startUrl": "https://d-abc123.awsapps.com/start"
   }

- ``accessToken`` (REQUIRED) - A base64 encoded string returned by the
  ``sso-oidc`` service. This token MUST be treated as an opaque UTF-8 string and
  MUST not be decoded.
- ``expiresAt`` (REQUIRED) - The expiration time of the ``accessToken`` as an
  RFC 3339 (smithy subset) formatted timestamp.
- ``region`` (OPTIONAL) - The configured ``sso_region`` for the profile that
  credentials are being resolved for. This field is set as a convenience and is
  not directly used by the credential provider but is useful in other contexts.
- ``startUrl`` (OPTIONAL) - The configured ``sso_start_url`` for the profile
  that credentials are being resolved for. This field is set as a convenience
  and is not directly used by the credential provider but is useful in other
  contexts.

.. _aws-identity-resolvers-sso-token-location:

Token location
--------------

A token as specified in Token format is cached to disk under the
``~/.aws/sso/cache/`` directory. The filename for a given token is the SHA1 hash
of the bytes of the UTF-8 encoded ``startUrl`` value with ``.json`` appended to
the end.

The pseudo code to generate the cached filename is as follows:

::

   # Get the UTF-8 encoded bytes of the startUrl
   start_url_bytes = utf8_encode(start_url)
   # Generate the SHA1 Hex Digest of the start url bytes
   start_url_sha1 = sha1_hexdigest(start_url_bytes)
   # Generate the final path for the cached SSO login token on disk
   cache_token_location = '~/.aws/sso/cache/' + start_url_sha1 + '.json'

As a concrete example the token location for the ``startUrl``:
``https://d-92671207e4.awsapps.com/start`` would be cached as
``~/.aws/sso/cache/13f9d35043871d073ab260e020f0ffde092cb14b.json`` on disk.

.. _aws-identity-resolvers-sso-putting-it-together-high-level-pseudocode:

Putting it together - high level pseudocode
===========================================

At a high level, the pseudocode for the SSO credential provider is as follows:

::

   # Validate the profile, raising an exception if the profile is incomplete or invalid
   # Or do nothing if the profile is not configured as an SSO profile moving on
   # to the next provider
   def sso_credentials(profile)
       if not valid_sso_profile(profile):
           return None
       # Step 1: Determine if the SSOTokenProvider or the legacy flow should be used
       # Obtain a token from the correct flow
       if !is_legacy_profile(profile) # profile contains sso-session
           token = token_from_token_provider(profile)
       else
           token = token_from_legacy_flow(profile)
       end
       
       # Step 3: Perform a GetRoleCredentials API all
       # Construct an SSO client using the specified sso_region
       sso_client = create_sso_client(region=sso_region)
       api_arguments = {
           "AccountId": sso_account_id,
           "RoleName": sso_role_name,
           "AccessToken": token
       }
       sso_response = sso_client.get_role_credentials(api_arguments)
       # Format the response into an appropriate Refreshable Credentials object
       # Upon refresh steps 2 & 3 should be performed again.
       return format_sso_credentials(sso_response)

   def token_from_token_provider(profile):
       # Token Provider Flow Step 1: Create an SSOTokenProvider
       token_provider = SSOTokenProvider(profile)

       # Token Provider Flow Step 2: Acquire and return token
       return token_provider.token
       
   def token_from_legacy_flow(profile)
       # Legacy Flow Step 1: Load all the needed configuration values for the SSO credential
       # provider
       sso_start_url, sso_region, sso_account_id, sso_role_name = load_config(profile)
       
       # Legacy Flow Step 2: Load the cached token for the sso_start_url as described above
       cached_token_path = generate_cached_token_path(sso_start_url)
       cached_token = load_json_file(cached_token_path)
       # Optionally validate the cached_token's expiration
       if is_expired(cached_token):
           raise ExpiredTokenException(cached_token)
           
       # Legacy Flow Step 3: Return the cached token from disk
       return cached_token['AccessToken']

.. _aws-identity-resolvers-sso-credential-chain-integration:

Credential Chain Integration
============================

If the SSO credential provider is added to a default chain it MUST be added
immediately after the ``WebIdentityProvider`` and before all other providers.

If support for the SSO credential provider is added, a profile using the
provider MUST be supported as a ``source_profile`` in an assume role chain using
the provider described in the :doc:`assume role
specification </aws/identity-resolvers/assume-role>`.

.. region-begin: aws-identity-resolvers-sso-sso-token-provider

.. _aws-identity-resolvers-sso-sso-token-provider:

SSO token provider
==================

The ``SSOTokenProvider`` loads a cached access token from disk derived from the
AWS SSO device grant authorization flow. The token provider implementations are
not responsible for performing this authorization flow and **MUST NOT**
implement support for it as part of the token provider. However, cached tokens
**MAY** support being refreshed and AWS SDK implementations **MUST**
additionally implement sufficient logic to refresh the cached token. The
``SSOTokenProvider`` leverages AWS specific APIs and is specific to use cases
within AWS.

The ``SSOTokenProvider`` is the first token provider in the default token
provider chain.

.. _aws-identity-resolvers-sso-sso-token-provider-shared-config-format:

Shared Config Format
--------------------

Profiles configured to use the ``SSOTokenProvider`` **MUST** use the following
format:

::

   [profile sso-profile]
   sso_session = dev

   [sso-session dev]
   sso_region = us-east-1
   sso_start_url = https://d-abc123.awsapps.com/start

This configuration requires two sections: a ``profile`` and an ``sso-session``
section.

First, the profile is configured to point to a particular ``sso_session``
configuration. This corresponds to the ``sso-session`` configuration section
type. If the ``sso_session`` configuration value is present, the profile
**MUST** be resolved by the SSO token provider. If the specified ``sso-session``
section is not present in the shared config the SSO Token provider **MUST**
raise an exception that the specified section does not exist.

Next, the ``sso-session`` section contains the following configuration values:

- ``sso_region`` - The AWS region where the SSO directory for the given
  ``sso_start_url`` is hosted. This is independent of the general ``region``
  configuration and **MUST NOT** be conflated with the general client region.
- ``sso_start_url`` - The start URL is provided by the SSO service via the
  console and is the main URL customers use to login to their SSO directory.
  This is also sometimes referred to as the "User Portal URL". This URL is
  currently used by customers to log in to the SSO web interface for AWS console
  access and copy-pasting SSO credentials.

Both of these configuration values **MUST** be set in the ``sso-session``
configuration section for the ``sso-session`` configuration to be treated as
valid by the SSO token provider. In the case that ``sso_region`` or
``sso_start_url`` are not set on the ``sso-session`` configuration the SSO token
provider **MUST** raise an exception that the ``sso-session`` configuration is
invalid. The SSO token provider **MUST NOT** resolve if these configuration
values are present directly on the profile instead of an ``sso-session``
section. The SSO token provider **MUST** ignore these configuration values if
these values are present directly on the profile instead of an ``sso-session``
section.

For more information on parsing the ``sso-session`` configuration section see
the :doc:`configuration file
specification </aws/client-customizations/config-files>`.

.. _aws-identity-resolvers-sso-sso-token-provider-token-format:

Token Format
------------

The SSO token provider assumes that an SSO access token has already been
resolved and cached to disk. For more information on retrieving an access token
and performing the device grant authorization flow see the :doc:`SSO session files
specification </aws/identity-resolvers/sso>`.

The cached token is a JSON file in the following format:

.. code:: json

   {
       "accessToken": "string",
       "expiresAt": "2019-11-14T04:05:45Z",
       "refreshToken": "string",
       "clientId": "ABCDEFG323242423121312312312312312",
       "clientSecret": "ABCDE123",
       "registrationExpiresAt": "2022-03-06T19:53:17Z",
       "region": "us-west-2",
       "startUrl": "https://d-abc123.awsapps.com/start"
   }

- ``accessToken`` (REQUIRED) - An opaque string returned by the ``sso-oidc``
  service. This token **MUST** be treated as an opaque UTF-8 string.

- ``expiresAt`` (REQUIRED) - The expiration time of the ``accessToken`` as an
  `RFC 3339 <https://datatracker.ietf.org/doc/html/rfc3339>`__ formatted
  timestamp.

- ``refreshToken`` (OPTIONAL) - An opaque string returned by the ``sso-oidc``
  service. This token **MUST** be treated as an opaque UTF-8 string.

- ``clientId`` (OPTIONAL) - The client ID generated when performing the
  registration portion of the OIDC authorization flow. The ``clientId`` is used
  alongside the ``refreshToken`` to refresh the ``accessToken``.

- ``clientSecret`` (OPTIONAL) - The client secret generated when performing the
  registration portion of the OIDC authorization flow. The ``clientSecret`` is
  used alongside the ``refreshToken`` to refresh the ``accessToken``.

- ``registrationExpiresAt`` (OPTIONAL) - The expiration time of the client
  registration (``clientId`` and ``clientSecret``) as an `RFC
  3339 <https://datatracker.ietf.org/doc/html/rfc3339>`__ formatted timestamp.

- ``region`` (OPTIONAL) - The configured ``sso_region`` for the profile that
  credentials are being resolved for. This field is set as a convenience and is
  not directly used by the token provider but is useful in other contexts. Logic
  that requires the SSO region as part of the SSO token provider **MUST** use
  the SSO region configured on the profile and **MUST NOT** use the region in
  the cached token.

- ``startUrl`` (OPTIONAL) - The configured ``sso_start_url`` for the profile
  that credentials are being resolved for. This field is set as a convenience
  and is not directly used by the token provider but is useful in other
  contexts. Logic that requires the SSO start URL as part of the SSO token
  provider **MUST** use the SSO start URL configured on the profile and **MUST
  NOT** use the SSO start URL in the cached token.

If a loaded token is missing required fields the SSO token provider **MUST**
raise an exception that the cached token is invalid. If a loaded token has
expired and has insufficient metadata to perform a refresh the SSO token
provider **MUST** raise an exception that the token has expired and cannot be
refreshed.

.. _aws-identity-resolvers-sso-sso-token-provider-token-location:

Token Location
--------------

A token as specified in Token Format is cached to disk under the
``~/.aws/sso/cache/`` directory. The filename for a given token is the SHA1 hash
of the bytes of the UTF-8 encoded ``sso-session`` name value with ``.json``
appended to the end. No other aspects of the token or specifics the
configuration are used to generate the caching key.

The pseudo code to generate the cached filename is as follows:

::

   # Get the UTF-8 encoded bytes of the sso-session name
   session_name_bytes = utf8_encode(session_name)
   # Generate the SHA1 Hex Digest of the start url bytes
   session_name_sha1 = sha1_hexdigest(session_name_bytes)
   # Generate the final path for the cached SSO login token on disk
   cache_token_location = '~/.aws/sso/cache/' + session_name_sha1 + '.json'

As a concrete example the token location for the ``sso-session`` name: ``admin``
would be cached as
``~/.aws/sso/cache/d033e22ae348aeb5660fc2140aec35850c4da997.json`` on disk.

.. _aws-identity-resolvers-sso-sso-token-provider-token-refresh:

Token Refresh
-------------

The ``SSOTokenProvider`` **MUST NOT** return expired tokens and AWS SDK clients
**MUST** attempt to refresh the access token. AWS SDK clients **SHOULD** have a
refresh window and attempt to refresh the token at least 5 minutes before the
specified expiry time returned by the service.

To refresh the token the ``SSOTokenProvider`` **MUST** first reload the token
from disk to ensure the token hasn't already been refreshed externally. If the
token is still within the refresh window and sufficient metadata is present to
create a new token using the refresh token the AWS SDK **MUST** call the
``CreateToken`` operation of the ``sso-oidc`` service. If the ``clientId``,
``clientSecret``, or ``refreshToken`` are not present in the information loaded
from the cache the AWS SDK **MUST NOT** attempt to call ``CreateToken``. The
``CreateToken`` API **MUST** be called with the following parameters to perform
a token refresh:

- ``clientId`` - The value of the client ID as sourced from the information
  cached on disk when the token was initially loaded.
- ``clientSecret`` - The value of the client secret as sourced from the
  information cached on disk when the token was initially loaded.
- ``refreshToken`` - The value of the refresh token as sourced from the
  information cached on disk when the token was initially loaded.
- ``grantType`` - The type of grant the token is being issued under. For a
  refresh this should be ``refresh_token``.

The ``CreateToken`` call **SHOULD** be made using an ``sso-oidc`` client that is
configured for the default retry configuration for the service and AWS SDK. This
client **MUST** use the region as specified by the configured ``sso_region``. If
the ``CreateToken`` request fails after the AWS SDK standard retries the
operation **MUST NOT** be retried further.

Upon successfully refreshing the token via the ``CreateToken`` API the AWS SDK
**MUST** write the updated token to the on disk cache as described in the `token
format section <#token-format>`__.

If the refresh flow fails to generate a new token for any reason the AWS SDK
**MUST** continue to use the existing token until it expires. The AWS SDK
**MUST** continue refresh attempts while the token remains in the refresh
window. The AWS SDK **MUST NOT** attempt to refresh more than once every 30
seconds. If the token passes its expiration and the token cannot be refreshed
the AWS SDK **MUST** raise an exception that the token has expired. When the
token is used for SSO credentials, the :doc:`credential refresh
specification </aws/identity-resolvers/credential-refresh>` defines
when this exception reaches the caller. While the cached role credentials are
still valid, the AWS SDK keeps using them and applies the refresh backoff. Once
they have expired, or if none are cached, the AWS SDK raises the exception.

The following pseudo code demonstrates the refresh logic in a simplified,
synchronous manner:

.. code:: python

   # The following logic must be debounced and ran at most once every 30 seconds
   def attemp_refresh(token_json):
       if not needs_refresh(token_json):
           # Token still has plenty of time to be used
           return token_json

       # Token is in the refresh window, attempt refresh from disk first
       try:
           token_json = load_cached_token(sso_session_name)
       except FileSystemError:
           # If we fail to load the token, continue using the current one
           return token_json

       if not needs_refresh(token_json):
           # Token still has plenty of time to be used
           return token_json

       if can_refresh_token(token_json):
           try:
               grant_type = 'refresh_token'
               response = self._client.create_token(
                   grantType=grant_type,
                   clientId=token_json['clientId'],
                   clientSecret=token_json['clientSecret'],
                   refreshToken=token_json['refreshToken'],
               )
               token_json = convert_token_response(response)
               cache_token_to_disk(token_json)
               return token_json
           except FileSystemError:
               # If we get an error when attempting to cache we can just return
               # the token freshly created by the service
               return token_json
           except ServiceError:
               # If we get a service error check continue on to the hard
               # expiration check
               pass

       if is_expired(token_json):
           # Token has hard expired, we can't keep using it
           raise Exception("Token is expired and failed to refresh")

       # Token was not refreshed, continue to use until it expires
       return token_json

AWS SDKs that support asynchronous refreshes **SHOULD** implement more
sophisticated refresh and retry strategies to ensure the token is refreshed
without blocking customer operation calls. For example, an AWS SDK may eagerly
refresh the token in the background.

.. _aws-identity-resolvers-sso-sso-token-provider-default-token-provider-chain:

Default Token Provider Chain
----------------------------

The default token provider chain resolves token providers in the following
order:

1) ``SSOTokenProvider``

This list **MAY** be expanded or modified to support new use cases or token
sources.

.. region-end: aws-identity-resolvers-sso-sso-token-provider

.. region-begin: aws-identity-resolvers-sso-sso-session-files

.. _aws-identity-resolvers-sso-sso-session-files:

SSO session files
=================

An AWS SSO login stores its result in files under ``~/.aws/sso/cache``, which
clients read to resolve SSO credentials and tokens. A tool is an application,
plugin, or utility that is built on top of a client and performs the login, such
as the AWS CLI, a PowerShell cmdlet or an IDE plugin.

.. _aws-identity-resolvers-sso-sso-session-files-client-behavior:

Client behavior
---------------

Clients that consume cached tokens MUST NOT perform start URL resolution, the
resolution of a customer-owned vanity ``sso_start_url`` to an AWS-owned
endpoint. The tool that performs the login MUST write the region used for login
into the cached token's ``region`` field (see `Caching the Access
Token <#caching-the-access-token>`__), and Clients MUST treat that cached
``region`` as authoritative for token refresh and credential exchange.

.. _aws-identity-resolvers-sso-sso-session-files-caching-the-access-token:

Caching the Access Token
------------------------

The tool MUST cache the ``AccessToken`` returned by ``CreateToken`` to disk. If
the ``AccessToken`` is not cached to disk it cannot be used by the SSO
credential provider or SSO token provider. The cached token is a JSON file in
the following format. It MAY be minified.

.. code:: json

   {
       "accessToken": "aoat:token",
       "expiresAt": "2019-11-14T04:05:45Z",
       "region": "us-west-2",
       "startUrl": "https://d-abc123.awsapps.com/start",
       "clientId": "clientid",
       "clientSecret": "clientsecret",
       "registrationExpiresAt": "2022-05-16T06:46:59Z",
       "refreshToken": "aort:token"
   }

- ``accessToken`` - A base64 encoded string returned by the ``sso-oidc``
  service. This token MUST be treated as an opaque UTF-8 string and MUST not be
  decoded.
- ``expiresAt`` - The expiration time of the ``accessToken`` as an RFC 3339
  formatted timestamp.
- ``region`` - The region used for login. For vanity URLs, which are
  customer-owned start URLs that redirect to an AWS-owned endpoint, this is the
  region resolved from that endpoint. For direct AWS-owned URLs and region-less
  URLs, which are AWS-owned URLs that do not carry a region, this is
  ``sso_region`` from configuration.
- ``startUrl`` - The original (unresolved) ``sso_start_url`` for the profile
  that credentials are being resolved for. For a vanity URL this is the value
  the user entered, not the resolved AWS-owned URL.
- ``refreshToken`` (OPTIONAL) - An opaque string returned by the ``sso-oidc``
  service. This token MUST be treated as an opaque UTF-8 string. This value
  SHOULD be cached if a ``refreshToken`` was present in the response
- ``clientId`` (OPTIONAL) - The client ID generated when performing the
  registration portion of the OIDC authorization flow. The ``clientId`` is used
  alongside the ``refreshToken`` to refresh the ``accessToken``. This value
  SHOULD be cached if a ``refreshToken`` was present in the response
- ``clientSecret`` (OPTIONAL) - The client secret generated when performing the
  registration portion of the OIDC authorization flow. The ``clientSecret`` is
  used alongside the ``refreshToken`` to refresh the ``accessToken``. This value
  SHOULD be cached if a ``refreshToken`` was present in the response
- ``registrationExpiresAt`` (OPTIONAL) - The expiration time of the client
  registration (``clientId`` and ``clientSecret``) as an `RFC
  3339 <https://datatracker.ietf.org/doc/html/rfc3339>`__ formatted timestamp.
  This value SHOULD be cached if a ``refreshToken`` was present in the response

.. _aws-identity-resolvers-sso-sso-session-files-cached-token-location:

Cached Token location
---------------------

The token and relevant metadata MUST be cached to disk under the
``~/.aws/sso/cache/`` directory. If possible, the file permissions for the
cached token MUST be ``0600``. The filename for a given token is the SHA1 hash
of the bytes of the UTF-8 encoded ``startUrl`` value with ``.json`` appended to
the end. For vanity URLs, the unresolved ``startUrl`` (the value the user
entered) MUST be used here, not the resolved AWS-owned URL.

The pseudo code to generate the cached filename is as follows:

::

   # Get the UTF-8 encoded bytes of the startUrl
   start_url_bytes = utf8_encode(start_url)
   # Generate the SHA1 Hex Digest of the start url bytes
   start_url_sha1 = sha1_hexdigest(start_url_bytes)
   # Generate the final path for the cached SSO login token on disk
   cache_token_location = '~/.aws/sso/cache/' + start_url_sha1 + '.json'

As a concrete example the token location for the ``startUrl``:
``"https://d-92671207e4.awsapps.com/start"`` would be cached as
``~/.aws/sso/cache/13f9d35043871d073ab260e020f0ffde092cb14b.json`` on disk.

.. region-end: aws-identity-resolvers-sso-sso-session-files

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `sso-provider-profile-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-provider-profile-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-provider-profile-tests.schema.json>`__:
  Which profiles the SSO credential provider resolves, ignores or rejects. 10 tests.
* `sso-provider-token-location-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-provider-token-location-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-provider-token-location-tests.schema.json>`__:
  The file name of the cached SSO login token of a legacy profile. 1 test.
* `sso-token-provider-cached-token-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-token-provider-cached-token-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-token-provider-cached-token-tests.schema.json>`__:
  How the SSO token provider loads, validates and refreshes a cached token. 8 tests.
* `sso-token-provider-config-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-token-provider-config-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-token-provider-config-tests.schema.json>`__:
  Which profiles the SSO token provider resolves, skips or rejects. 6 tests.
* `sso-token-provider-location-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-token-provider-location-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/sso-token-provider-location-tests.schema.json>`__:
  The file name of the cached token of an sso-session. 2 tests.
