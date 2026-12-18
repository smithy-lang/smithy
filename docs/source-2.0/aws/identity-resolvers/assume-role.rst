.. _aws-identity-resolvers-assume-role:

===========
Assume role
===========

This specification defines how a client assumes a role using credentials from
any source, including another role assumption profile.

.. _aws-identity-resolvers-assume-role-source-profile:

Source Profile
==============

If a customer wishes to assume a role, they must configure this via the shared
config file. This requires two things: the arn of a role to assume and a profile
to source credentials from. A customer might set up their config file like so:

.. code:: ini

   [profile assume-role]
   role_arn = arn:aws:iam::123456789:role/MyRole
   source_profile = assume-creds

   [profile assume-creds]
   aws_access_key_id = abc123
   aws_secret_access_key = def456

The client gets the credentials from ``assume-creds`` and uses them to create an
STS client. It then uses that client to make a call to ``AssumeRole``, which
returns a set of temporary credentials along with an expiration time. The client
then passes those credentials to the customer, updating them as necessary when
they get close to expiring.

.. _aws-identity-resolvers-assume-role-mfa:

MFA
---

Optionally a customer may provide an MFA device serial number to use for
verification by supplying ``mfa_serial``. If that is present the client must
prompt in some way for a token from the specified device. That token is then
passed along in the call to ``AssumeRole``.

.. _aws-identity-resolvers-assume-role-credential-source:

Credential Source
=================

In addition to ``role_arn``, ``source_profile``, and ``mfa_serial``, customers
can supply a ``credential_source`` option. This tells the client where to source
credentials for the call to ``AssumeRole``.

The valid values for ``credential_source`` map to the standardized provider
names, as described in the :doc:`canonical provider names
specification </aws/identity-resolvers/default-chain>`. Credentials
are sourced from the specified provider. These are then used as normal for the
call to ``AssumeRole``. Clients must support the following providers:

- ECS Container Provider
- EC2 Instance Metadata
- Environment Variables

Clients may support additional providers. In addition, clients may raise more
specific errors if a known provider is found that cannot be supported. A client
may, for instance, inform users that only the .NET SDK supports the .NET
encrypted store.

A full config might look like so:

.. code:: ini

   [profile assume-role]
   role_arn = arn:aws:iam::123456789:role/MyRole
   credential_source = Ec2InstanceMetadata

If a role arn is not provided along with ``credential_source`` then the client
must fail / return an error.

If a ``source_profile`` is provided along with ``credential_source`` then the
client should fail / return an error.

.. _aws-identity-resolvers-assume-role-assume-role-chaining:

Assume Role Chaining
====================

When a customer supplies a ``source_profile`` the credentials in that profile
must be fully resolved by the client. This means that if the target profile is
also an assume role profile its role must be assumed and the resultant
credentials must be used to assume the original role. As an example, take the
following config:

.. code:: ini

   [profile A]
   role_arn = arn:aws:iam::987654321:role/RoleA
   source_profile = B

   [profile B]
   role_arn = arn:aws:iam::123456789:role/RoleB
   source_profile = C

   [profile C]
   aws_access_key_id = abc123
   aws_secret_access_key = def456

A customer wants to create a client using profile A. The client does the
following:

1. Read profile A to get client credentials
2. Read profile B to get credentials for profile A
3. Read profile C to get credentials for profile B
4. Use credentials from profile C to call ``AssumeRole`` with B's role arn.
5. Use credentials from step 4 to call ``AssumeRole`` with A's role arn.
6. Use credentials from step 5 to create the customer's client.

.. _aws-identity-resolvers-assume-role-refreshing:

Refreshing
----------

Credentials should only refresh when the top level credentials have expired. The
top level credentials are those of the profile that the client is created with,
such as profile A when profile A names profile B as its ``source_profile`` and
profile B names profile C. When refreshing, each profile should be refreshed in
the same order they were initially acquired.

.. _aws-identity-resolvers-assume-role-circular-references:

Circular References
-------------------

There is a risk of encountering a circular reference when chaining assume role
calls. Clients must be able to detect such circular references and fail / return
an error when encountered.

.. _mixed-static--assume-role-configuration:

.. _aws-identity-resolvers-assume-role-mixed-static-assume-role-configuration:

Mixed Static / Assume Role Configuration
----------------------------------------

Clients may encounter profiles which contain both assume role configuration and
static credentials. Clients must use the assume role configuration on the
initial profile, and must pull the static credentials directly out of the
``source_profile`` without resolving any configuration in the target profile.
For example:

.. code:: ini

   [profile A]
   role_arn = arn:aws:iam::123456789:role/RoleA
   source_profile = B

   [profile B]
   aws_access_key_id = ghi890
   aws_secret_access_key = jkl123
   role_arn = arn:aws:iam::123456789:role/RoleB
   source_profile = C

   [profile C]
   aws_access_key_id = abc123
   aws_secret_access_key = def456

In this case if a customer creates a client with profile A, they end up using
the static credentials from profile B to assume Role A. When chaining assume
role profiles, clients must terminate the chain as soon as they hit a profile
with static credentials. For example:

.. code:: ini

   [profile A]
   role_arn = arn:aws:iam::123456789:role/RoleA
   source_profile = B

   [profile B]
   role_arn = arn:aws:iam::123456789:role/RoleB
   source_profile = C

   [profile C]
   aws_access_key_id = abc123
   aws_secret_access_key = def456
   role_arn = arn:aws:iam::123456789:role/RoleD
   source_profile = D

   [profile D]
   aws_access_key_id = abc123
   aws_secret_access_key = def456

Here the client does the following when a client is created for profile A:

1. Read profile A to get client credentials
2. Read profile B to get credentials for profile A
3. Read profile C to get credentials for profile B
4. Use the static credentials from profile C to assume RoleB
5. Use the credentials from profile B to assume RoleA

.. _mixed-other-providers--assume-role-configuration:

.. _aws-identity-resolvers-assume-role-mixed-other-providers-assume-role-configuration:

Mixed Other Providers / Assume Role Configuration
-------------------------------------------------

Clients may encounter profiles which contain both assume role configuration and
other providers instead of static credentials. In such cases the precedence for
obtaining credentials from these providers is defined in the :doc:`credentials
provider chain search precedence
specification </aws/identity-resolvers/default-chain>`.

.. _aws-identity-resolvers-assume-role-self-referencing-profiles:

Self-Referencing Profiles
=========================

A profile is allowed to use itself as a source profile for static credentials.
For example:

.. code:: ini

   [profile A]
   aws_access_key_id = ghi890
   aws_secret_access_key = jkl123
   role_arn = arn:aws:iam::123456789:role/RoleA
   source_profile = A

In this case the client must use the static credentials from the role to assume
the given role arn. If a profile references itself without having a full set of
static credentials, the client must return / raise an error.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `assume-role-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/assume-role-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/assume-role-tests.schema.json>`__:
  How an AWS SDK resolves credentials for a profile with assume role configuration: source profiles, credential sources, chains of profiles, and the errors for invalid configuration. 23 tests.
