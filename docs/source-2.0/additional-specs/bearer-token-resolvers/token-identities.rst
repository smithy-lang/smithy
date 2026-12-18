.. _bearer-token-resolvers-token-identities:

================
Token identities
================

This specification defines the API modeling updates and client features required
to support bearer token authorization.

.. _bearer-token-resolvers-token-identities-modeling-updates:

Modeling Updates
================

This section defines support for the ``bearer`` signature method in the Smithy
modeling format.

.. _bearer-token-resolvers-token-identities-smithy:

Smithy
------

Smithy supports bearer token authorization as defined `in the Smithy
documentation <https://smithy.io/2.0/spec/authentication-traits.html#httpbearerauth-trait>`__.

An example of applying this trait to the service looks like the following:

::

   @httpBearerAuth
   service WeatherService {
       version: "2017-02-11",
   }

As defined in the Smithy documentation, the ``httpBearerAuth`` trait can also be
applied to specific operations as shown `in this
example <https://smithy.io/2.0/spec/authentication-traits.html#auth-trait>`__.

Smithy based clients **MUST** support this trait by implementing and/or code
generating the appropriate signing classes or methods for bearer authorization
as defined in the `bearer authorization section <#bearer-authorization>`__.
Support for this trait **MUST** be implemented as part of the generic client
generation as the trait is not AWS specific.

.. _bearer-token-resolvers-token-identities-client-generation-and-behavior:

Client Generation and Behavior
------------------------------

Clients that support explicit configuration of the signature version **MUST**
also support the ``bearer`` signature version.

Clients **MUST** support being configured for multiple types of credentials
(e.g. token and AWS credentials). Clients **MUST** support services with a mix
of operations specifying different signature versions (e.g. ``v4`` and
``bearer``). Additionally, clients **MUST** support initialization with a subset
of supported credentials. The modeling frameworks allow for services to be
comprised of a mix of operations supporting varied authorization schemes. While
there are no known use cases, services **MAY** have a mix of both SigV4 and
bearer authorization based operations. However, a service with such
configuration pushes complexity onto customers and should be carefully
considered.

.. _bearer-token-resolvers-token-identities-token-objects:

Token Objects
=============

The token, token provider, and token provider interfaces are generic and are not
intended to be specific to AWS APIs or clients and be implemented in client code
generation frameworks as generically as possible.

To perform bearer authorization clients are required to populate a header based
on the value of a token string. To support this, clients **MUST** add support
for token credentials and a default token provider chain to resolve a token to
be used by a client. These interfaces **SHOULD** be similar to the client's
existing credential objects and credential chain interfaces.

Generically, a token object in code may look like the following:

.. code:: python

   class Token:
       token: str
       expiration: Optional[int]

- ``token`` -- A string field representing the literal token string. This is
  typically a base64 encoded string, however this specification does not define
  a general format for token strings and clients **MUST** treat this value as an
  opaque string. Clients **MUST NOT** attempt to introspect, decode the token
  string, nor validate it against some schema.

- ``expiration`` -- An optional field representing the time at which the token
  expires. This example uses an integer to represent the expiration, but
  individual clients are free to use a type natural to their language. Clients
  **SHOULD** use the same type for this expiration field as they do for their
  standard credential objects.

Clients **MAY** support more sophisticated representations of a token that
include additional metadata, but all implementations **MUST** at least meet the
minimum definition of a token by including the ``token`` and ``expiration``
field. Additional metadata may include things such as client specific fields for
managing refresh timers or provider specific fields like a refresh token.

.. _bearer-token-resolvers-token-identities-token-providers:

Token Providers
===============

To produce a token object clients **MUST** implement support for token providers
and token provider chains.

Generically, a token provider may look like the following:

.. code:: python

   class TokenProvider:
       def get_token(self) -> Optional[Token]:
           return Token()

The token provider and provider chain interfaces **SHOULD** mirror the client's
existing credential provider interfaces, but instead return a ``Token`` object.
This specification defines the ``StaticTokenProvider`` as a concrete
implementation of this token provider interface.

Additionally, clients **MUST** add support for token provider chains. A token
provider chain resolves a list of token providers in order of precedence,
returning the token provided by the first token provider to resolve one. A token
provider chain might be a specialized implementation of the generic
``TokenProvider`` interface, a discrete interface, a method, etc. Again, the
token provider chain interfaces **SHOULD** mirror the credential chain
interfaces that are available in the client.

Generically, a token provider may look like the following:

.. code:: python

   class TokenProviderChain(TokenProvider):
       _providers: List[TokenProvider]

       def get_token(self) -> Optional[Token]:
           for provider in self._providers:
               token = provider.get_token()
               if token is not None:
                   return token
           return None

.. _bearer-token-resolvers-token-identities-statictokenprovider:

StaticTokenProvider
===================

The ``StaticTokenProvider`` represents the simplest possible token provider. It
simply returns a static token string and has an optional expiration.

.. code:: python

   class StaticTokenProvider:
       def __init__(self, token: str, expiration: Optional[int] = None):
           self.token = token
           self.expiration = expiration

       def get_token(self) -> Optional[Token]:
           return self.token

The ``StaticTokenProvider`` is not a part of the default token provider chain.
However, clients **MUST** allow for the client or the token provider chain to be
configured to allow customers to inject the usage of a static token. This
configuration **MAY** allow the injection of a ``StaticTokenProvider`` into a
configured credential chain.

.. _bearer-token-resolvers-token-identities-bearer-authorization:

Bearer Authorization
====================

When a client encounters a service or operation that is modeled or configured to
use the ``bearer`` signature version, the client **MUST** consult the token
provider chain to derive a token to be used in generating and attaching the
authorization to a request.

Clients implement the header variant of bearer authorization as defined in
Section 2.1 of `RFC 6750 <https://datatracker.ietf.org/doc/html/rfc6750>`__.

Clients **MUST** set the ``Authorization`` header by filling in the token to the
following format string: ``"Bearer {token}"``.

For example, given a token value of ``"mF_9.B5f-4.1JqM"`` the value of the
``Authorization`` header would be: ``"Bearer mF_9.B5f-4.1JqM"``. A full HTTP
request may look like the following:

::

   GET /resource HTTP/1.1
   Host: server.example.com
   Authorization: Bearer mF_9.B5f-4.1JqM

Additionally, as outlined in Section 5.2 (Threat Mitigation) of `RFC
6750 <https://datatracker.ietf.org/doc/html/rfc6750>`__ clients **MUST NOT**
perform bearer authorization for requests destined for an ``http://`` endpoint.
TLS is a requirement for clients to use bearer authorization. If bearer
authorization is to be used on a request bound for an ``http://`` endpoint the
client **MUST** raise an exception that the configured endpoint is invalid for
the bearer authorization scheme.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `bearer-token-signing-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/bearer-token-resolvers/tests/bearer-token-signing-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/additional-specs/bearer-token-resolvers/tests/bearer-token-signing-tests.schema.json>`__:
  The Authorization header that a client sets when it applies bearer token authorization to a request. 4 tests.
