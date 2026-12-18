.. _aws-identity-resolvers-s3-access-grants:

================
S3 Access Grants
================

`S3 Access Grants <https://aws.amazon.com/s3/features/access-grants/>`__ is an
S3 feature that offers a scalable and auditable way to define permissions to S3
data sets using identities from corporate directories. S3 Access Grants is a
credential vendor for S3 that allows an administrator to grant access to S3
datasets (and/or prefixes) to directory users/groups and applications.

S3 Access Grants requires specifying the bucket, permissions level, and an
object key prefix when credentials are retrieved. S3 Access Grants credentials
should also be cached based on these three S3-specific parameters and the source
credentials. At a high level, an active directory user retrieves an object using
S3 Access Grants in a client through the following interactions:

1. **Retrieve SSO AWS credentials** using the AWS CLI, via `aws sso
   login <https://docs.aws.amazon.com/cli/latest/userguide/sso-using-profile.html#sso-using-profile-sign-in>`__.
2. **Create an STS client**, configured to use the AWS SSO credentials from Step
   1.
3. **Use this STS client to retrieve credentials** (via the AssumeRole
   operation) for a role that can call S3 Access Grants.
4. **Create an S3 Control client**, configured to use the assume role
   credentials from Step 3.
5. **Use this S3 Control client to retrieve S3 Access Grants credentials**, via
   S3’s GetDataAccess operation.
6. **Create an S3 client**, configured to use the S3 Access Grants credentials
   from Step 5.
7. **Use this S3 client** to read the object.

The client performs most of these interactions on the customer’s behalf, with
some extra steps to support caching and cross region bucket access.

.. _aws-identity-resolvers-s3-access-grants-plugin:

Plugin
======

S3 Access Grants **MUST** be supported as a plugin that can be applied to an S3
client. Clients that do not implement S3 Access Grants as a plugin, auth scheme
provider and identity provider **MUST** translate this specification to their
own extension points. The plugin **MUST** be opt-in for customers by adding the
plugin to the client. The plugin **MUST** be called ``S3AccessGrantsPlugin`` (or
equivalent language convention) and perform the following steps:

1. Configure the S3 client’s auth scheme provider to be an S3 Access Grants auth
   scheme provider. This auth scheme provider must decorate the auth scheme
   provider that was configured on the S3 client.
2. Set the S3 client’s identity provider to be an S3 Access Grants identity
   provider. The identity provider must be passed the configured credentials,
   region, fips, and dualstack options of the S3 client, and the configurable
   options of the plugin. This identity provider must decorate the SigV4
   identity provider that was configured on the S3 client.

.. _aws-identity-resolvers-s3-access-grants-configurable-options:

Configurable Options
--------------------

The plugin **MUST** support the following configurable options:

- **Caching** - Enable or disable caching of credentials that are fetched by the
  identity provider. Defaults to true. Clients **MAY** support caching options
  for entry expiration and max entries size.
- **Fallback** - Enable or disable fallback for cases where Access Grants cannot
  vend credentials. Defaults to false.
- **Privilege** - The S3 Control Privilege enum member that is sent to the
  GetDataAccess operation. Defaults to ``Default`` on the service and can be
  optionally configured to ``Minimal``.
- **Cross Region Bucket Access** - Enable or disable cross region bucket access
  for the S3 client. This option can be ignored if the client’s S3 client does
  not support a cross region bucket access configuration option.

.. _aws-identity-resolvers-s3-access-grants-auth-scheme-provider:

Auth Scheme Provider
====================

The S3 Access Grants plugin **MUST** configure an auth scheme provider onto the
S3 client. This auth scheme provider composes the default or configured S3 auth
scheme provider. The auth scheme provider **MUST** perform the following steps:

1. Call the originally configured S3 auth scheme provider to get a list of
   available auth options.
2. Check if ``bucket`` is provided on the auth scheme parameters. If it is not,
   return the resolved auth options and do not continue with other steps.
3. Check if ``operation`` is a supported operation ( see `Supported Access Grant
   Operations <#supported-access-grant-operations>`__). If it is not, return the
   resolved auth options and do not continue with other steps. If it is, store
   the default permission for the operation.
4. If the supported operation is ``CopyObject`` then get the source bucket from
   ``CopySource`` by splitting on ``/`` and getting the first element, and the
   destination bucket as the ``bucket`` on the auth scheme parameters. Check if
   the source bucket and destination bucket are same.

   1. If yes, then the auth scheme provider should return the `least common
      ancestor <#least-common-ancestor>`__ of the source key and destination key
      as the ``key``.
   2. If not, then raise an error with the message:
      ``Source bucket and destination bucket must be same``.

5. If the supported operation is ``DeleteObjects``, the key should be the `least
   common ancestor <#least-common-ancestor>`__ of all the keys in the
   ``Delete.Objects`` member list.
6. Create an S3 prefix string with the pattern ``s3://<bucket>/<key>`` where:

   1. ``<bucket>`` is the ``bucket`` on the auth scheme parameters.
   2. ``<key>`` is the ``key`` on the auth scheme parameters if present and
      non-empty, the ``prefix`` on the auth scheme parameters if present and
      non-empty, or ``*`` if neither.

7. Modify all of the available auth options to have two identity properties: the
   ``permission`` for the operation, and the ``prefix`` created in Step 4, 5, or
   6.

.. _aws-identity-resolvers-s3-access-grants-supported-access-grant-operations:

Supported Access Grant Operations
---------------------------------

The auth scheme provider **MUST** reference the following mapping of operation
to permissions:

========================= ==========
Operation                 Permission
========================= ==========
head_object               READ
get_object                READ
get_object_acl            READ
list_multipart_uploads    READ
list_objects_v2           READ
list_object_versions      READ
list_parts                READ
head_bucket               READ
get_object_attributes     READ
put_object                WRITE
put_object_acl            WRITE
delete_object             WRITE
abort_multipart_upload    WRITE
create_multipart_upload   WRITE
upload_part               WRITE
complete_multipart_upload WRITE
delete_objects            WRITE
copy_object               READWRITE
========================= ==========

.. _aws-identity-resolvers-s3-access-grants-least-common-ancestor:

Least Common Ancestor
=====================

1.  Pass the object keys as the input to this function.
2.  If no keys are passed return ``/``.
3.  Set the first key as the ``commonPrefix``.
4.  Compare every other key to the ``commonPrefix``.
5.  If the key does not begin with the commonPrefix, split the common prefix on
    the last ``/``.
6.  Set the ``commonPrefix`` as the first part of the split. Store the second
    part as the ``lastPrefix``.
7.  Compare the key with the ``commonPrefix`` again and repeat steps 5 and 6
    till the key begins with the ``commonPrefix``.
8.  If you there are no more ``/`` to split on return ``/``.
9.  Now append ``commonPrefix``, ``/`` and ``lastPrefix`` and set this as the
    new ``commonPrefix``.
10. Compare each key with this new ``commonPrefix``.
11. If the key does not begin with the ``commonPrefix``, remove last character
    and compare again.
12. For each key, repeat step 11 till the key begins with the ``commonPrefix``.
13. If the ``commonPrefix`` is the same as the first key with a ``/`` at the
    end, append a ``/`` and the beginning of the first key and return.
14. If not, append a ``/`` and the beginning of the ``commonPrefix`` and return.

.. _aws-identity-resolvers-s3-access-grants-identity-provider:

Identity Provider
=================

The S3 Access Grants plugin **MUST** configure an identity provider onto the S3
client. This identity provider resolves an AWS identity using an S3, STS, and S3
Control client. The identity provider **MUST** wrap the AWS SigV4 identity
provider for the S3 client.

The identity provider **MUST** accept:

- The originally configured identity provider on the S3 client.
- The plugin’s configurable values for caching, privilege, and fallback
  behavior.
- Credentials, region, fips, and dualstack configuration options from the
  original S3 client.
- User provided S3 and STS clients.
- User provided S3 Control client options used to build an S3 Control client

The identity provider **MUST** perform the following steps to resolve an
identity:

1. Resolve the identity using the originally configured identity provider on the
   S3 client.
2. Retrieve the identity properties. If they do not contain ``permission`` and
   ``prefix``, return the identity that was resolved and do not continue with
   other steps.
3. If the client’s S3 client supports cross region bucket access and it is
   enabled, call S3’s ``HeadBucket`` to retrieve the bucket’s region. In
   successful cases, the region will be the ``BucketRegion`` member, and in
   error cases, the region will be in the ``x-amz-bucket-region`` header. When
   calling ``HeadBucket``, the fetching of Access Grants credentials MUST be
   skipped to avoid recursion. In order of preference, use the originally
   created S3 client if the client’s architecture allows for it, the user
   provided S3 client, or create (and memoize) an S3 client using the
   credentials, region, fips, and dualstack of the original S3 client. If the
   client’s S3 client does not support cross region bucket access, continue with
   the configured region of the original S3 client.
4. Create (and memoize per region) an S3 Control client using the configured
   credentials, S3 Control client options provided to the identity provider,
   region, fips, and dualstack configuration of the original S3 client. If the
   client’s S3 client supports cross region bucket access and the option is
   enabled, the region **MUST** instead be the bucket’s region.
5. Retrieve the Account ID from the identity. If the Account ID is present and
   not empty, store this value and proceed to step 6. Use the user provided STS
   client, or create (and memoize) an STS client using the configured
   credentials, region, fips, and dualstack configuration of the original S3
   client. If the client’s S3 client supports cross region bucket access and the
   option is enabled, the region **MUST** instead be the bucket’s region. Call
   the STS client ``GetCallerIdentity`` operation and store the Account ID from
   the response.
6. Call the S3 Control client ``GetAccessGrantsInstanceForPrefix`` operation
   with the Account ID from step 5, and the S3 prefix. Use an ARN parser to
   parse the ``AccessGrantsInstanceArn`` from the response to get the Account ID
   of the bucket’s owner.
7. Get the Access Grants credentials by calling the S3 Control ``GetDataAccess``
   operation using the Account ID of the bucket’s owner from step 6, the target
   (S3 prefix), the permission, and the configured privilege if provided. If the
   response is successful (status code 200), return a new AWS identity using the
   ``Credentials`` shape from the service response and do not continue with
   other steps.
8. If the response is an error (status code 403), access is denied. If
   configured to fallback, return the originally configured credentials of the
   S3 client. The client **SHOULD** log and/or warn the user that this has
   occurred. If not configured to fallback, raise this service error.

.. _aws-identity-resolvers-s3-access-grants-caching:

Caching
=======

Clients and tools **SHOULD** implement caching for S3 Access Grants. Caching is
not mandatory for the feature to function but **strongly recommended** as to
minimize latency and reduce traffic to S3, S3 Control, and STS. Clients and
tools that do not implement caching **MUST** have a valid technical reason to
not do so. Caching **SHOULD** be implemented as a detail of the identity
provider. There are four main caches, each responsible for caching responses
from ``HeadBucket``, ``GetDataAccess``, and
``GetAccessGrantsInstanceForPrefix``, as well as handling region-specific S3
Control clients.

.. _aws-identity-resolvers-s3-access-grants-bucket-region-cache:

Bucket Region Cache
-------------------

This cache should not be used if the client’s S3 client does not support cross
region bucket calls.

The Bucket Region cache will use the ``bucket`` (parsed from the S3 Prefix) as
the key, and the resolved region as the value. Before attempting a
``HeadBucket`` operation call, the Bucket Region cache should be checked using
the cache key. If a value is not present, continue with calling S3, and then
cache the key and value.

If the client already supports an existing Bucket Region cache for other
features, such as 301 or 307 redirection handling, that cache **SHOULD** be used
instead of creating a new cache specific to Access Grants.

.. _aws-identity-resolvers-s3-access-grants-regional-s3-control-cache:

Regional S3 Control Cache
-------------------------

This cache should not be used if the client’s S3 client does not support cross
region bucket calls.

The Regional S3 Control cache ``region`` retrieved from the Bucket Region cache
as the key, and a constructed S3 Control client with the resolved region as the
value. Before attempting S3 Control calls, the Regional S3 Control cache should
be checked using the cache key. If a value is not present, build a new S3
Control client with the bucket’s region (or store the user provided S3 Control
client), and then cache the key and value.

.. _aws-identity-resolvers-s3-access-grants-account-id-cache:

Account ID Cache
----------------

The Account ID cache will use ``bucket`` (parsed from the S3 Prefix) as the key,
and the resolved Account ID as the value. Before attempting a
``GetAccessGrantsInstanceForPrefix`` operation call, the Account ID cache should
be checked using the cache key. If a value is not present, continue with calling
the S3 Control service, and then cache the key and value.

Clients **MAY** choose whether to support configurable values for this cache.
Clients that do support configurable options **SHOULD** support (not limited
to): maximum size (default 1,000) and expiration (default: 10 minutes).

.. _aws-identity-resolvers-s3-access-grants-access-grants-cache:

Access Grants Cache
-------------------

The Access Grants cache will use a combination of AWS identity (``AccessKeyId``
and ``SecretAccessKey``), the S3 Control Permission (``READ``, ``WRITE``,
``READWRITE``), and the S3 prefix as the cache key, and the resolved identity as
the value. Before attempting a ``GetDataAccess`` operation call, the Access
Grants cache should be checked using the cache key broadly in various ways:

1. Check the cache using a cache key with an S3 prefix that is most specific to
   least specific based on folder structure. Looping until the prefix is
   ``s3:``, check the cache for a value using the prefix. If a value is present,
   return it and do not continue with other steps. If a value is not present,
   split the prefix into two on the last forward slash ``/`` and repeat lookup
   using the first segment. If a value is found, return it and do not continue
   with other steps.
2. If a value was not found, and permission is ``READ`` or ``WRITE``, repeat
   step 1 with a permission of ``READWRITE``.
3. Check the cache using a cache key with an S3 prefix that is most specific to
   least specific based on characters. Looping until the prefix is ``s3://``,
   check the cache for a value using the prefix appended with ``*``. If a value
   is present, return it and do not continue with other steps. If a value is not
   present, repeat lookup using a prefix with the last character removed. If a
   value is found, return it and do not continue with other steps.
4. If a value was not found, and permission is ``READ`` or ``WRITE``, repeat
   step 3 with a permission of ``READWRITE``.

If a value is not present, continue with calling the S3 Control service.

- If credentials are found, the expiration should be used as a TTL value in the
  cache. If the ``MatchedGrantTarget`` in the response ends with a ``*``, cache
  the identity with the cache key and an S3 prefix that removes the trailing
  ``/*`` characters. The identity should then be returned.
- If an ``AccessDenied`` error is raised, do not cache any value and raise the
  error to the caller.

Clients **MAY** choose whether to support configurable values for this cache.
Clients that do support configurable options **SHOULD** support (not limited
to): maximum size (default: 30,000).

.. _aws-identity-resolvers-s3-access-grants-support-with-s3-express-buckets:

Support with S3 Express buckets
===============================

Access Grants does not support S3 Express buckets. If both S3 Express auth and
Access Grants is enabled, and an S3 Express bucket was used, clients **MUST**
skip S3 Express authentication and use Access Grants authentication instead.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `s3-access-grants-auth-scheme-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/s3-access-grants-auth-scheme-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/s3-access-grants-auth-scheme-tests.schema.json>`__:
  The identity properties that the S3 Access Grants auth scheme provider sets on the auth options of an S3 operation, or the error it raises. 6 tests.
