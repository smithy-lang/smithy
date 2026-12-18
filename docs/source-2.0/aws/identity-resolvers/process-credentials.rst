.. _aws-identity-resolvers-process-credentials:

===================
Process credentials
===================

This specification defines a credential provider that retrieves credentials by
running a process and reading its stdout. The ``credential_process`` setting of
the shared config file specifies which process to run.

The shared config file supports a ``credential_process`` setting, which is the
name of the executable that is invoked:

::

   [profile devcreds]
   credential_process = /usr/local/bin/awscreds-saml

   [profile testcreds]
   credential_process = awscreds-keychain

The process can either be an absolute path or just a base filename. In the case
of a base filename, the PATH environment variable should be checked to see if
the filename is located in a directory listed in the PATH env var. Note that
invoking a shell to achieve the PATH behavior is not necessary. This is standard
behavior in ``execvpe(3)`` for posix.

Paths used to launch processes may contain spaces, escape sequences, and other
OS specific path conventions. Clients MUST support customer use of OS specific
path conventions to launch the process.

.. _aws-identity-resolvers-process-credentials-credential-provider-process-protocol:

Credential provider process protocol
====================================

When the ``credential_process`` config option is set for a given profile, the
client invokes the process. The client and the invoked process communicate over
a text based protocol.

The protocol is modeled after the `git credential helper
protocol <https://git-scm.com/docs/api-credentials>`__. The input/output format
is documented in the `git credential input/output
format <https://git-scm.com/docs/git-credential#IOFMT>`__.

When the client invokes the process, it waits for the process to write JSON data
to stdout.

The process then writes credentials to stdout using JSON:

::

   {
     "Version": 1,
     "AccessKeyId": "",
     "SecretAccessKey": "",
     "SessionToken": "",
     "Expiration": ""
   }

The ``Version`` key must be set to ``1`` (as an integer type). This value
specifies the version of the JSON payload. This allows the payload structure to
evolve over time. If a new version of the payload structure is needed, the
``Version`` key is bumped to ``2`` and clients support both versions of the
returned payload. Optional values may be added to the current version without
the need to increase the file version.

Note, this corresponds to the ``Credentials`` shape defined in the STS model
which is used as part of the output shape for the various API calls including:

- AssumeRole
- AssumeRoleWithSAML
- AssumeRoleWithWebIdentity
- GetFederationToken
- GetSessionToken

The process can also return credentials that do not expire:

::

   {
     "AccessKeyId": "",
     "SecretAccessKey": ""
   }

If the ``Expiration`` key is not returned in stdout, the credentials are long
term credentials that do not refresh. Otherwise the credentials are considered
refreshable credentials and use the behavior clients have for refreshable
credentials.

The ``Expiration`` is an ISO8601 formatted timestamp.

If credentials were successfully retrieved, the process MUST exit with a zero
RC.

In order to prevent leaking secrets, the clients MUST NOT log stdout returned
from the process for any logging mode other than trace.

.. _aws-identity-resolvers-process-credentials-versions:

Versions
========

.. _aws-identity-resolvers-process-credentials-version-1:

Version 1
---------

Format:

::

   {
     "Version": 1,
     "AccessKeyId": "",
     "SecretAccessKey": "",
     "SessionToken": "",
     "Expiration": "",
     "AccountId": ""
   }

Required values:

- ``Version``
- ``AccessKeyId``
- ``SecretAccessKey``

Optional values:

- ``SessionToken``
- ``Expiration`` - only relevant in context of ``SessionToken``
- ``AccountId``

.. _aws-identity-resolvers-process-credentials-errors:

Errors
------

The process can return a non-zero RC to indicate that an error occurred while
retrieving credentials. Clients SHOULD NOT move on to the next credential
provider (a user must explicitly opt in and set the credential provider process,
so any errors should stop the credential resolution process).

Whenever a non-zero RC is returned from the credential provider process, the
process SHOULD write an error message to its stderr. Clients SHOULD make this
error message accessible to the customer. The process credential provider MUST
NOT provide sensitive information within stderr to prevent such information from
being logged.

.. _aws-identity-resolvers-process-credentials-passing-options-to-the-process-provider:

Passing options to the process provider
=======================================

Some process providers may need additional information in order to retrieve the
appropriate credentials. The recommended way to do this is to use command line
arguments:

::

   [profile devcreds]
   credential_process = /usr/local/bin/awscreds-saml --hostname idp.me.com

In order to prevent leaking secrets that could be contained in the process
arguments, the clients MUST NOT log any process arguments in any logging mode
other than trace.

.. _aws-identity-resolvers-process-credentials-provider-chain-location:

Provider chain location
=======================

Clients that support the process based credential provider SHOULD use this
provider when the ``credential_process`` config variable is set in the shared
config file.

For clients that add this provider to their default provider chain, the
recommended location for this credential provider is immediately before the
instance metadata provider.

.. _aws-identity-resolvers-process-credentials-per-client-programmatic-configuration:

Per-client, programmatic configuration
======================================

Clients **MAY** define a way to configure loading of ``credential_process`` in
code, specifying the command to be executed as a string. These implementations
**MUST** provide a way for the user to safely specify parameters to the command,
to limit the risk of command injection.

Approved mechanisms are:

1. Requiring the customer to specify the command as a list-of-strings used
   directly by the operating system to create the subprocess, similar to
   Python's
   `subprocess.run <https://docs.python.org/3/library/subprocess.html#subprocess.run>`__
   or Java's
   `ProcessBuilder.command <https://docs.oracle.com/javase/8/docs/api/java/lang/ProcessBuilder.html#command-java.util.List->`__.
   This reduces the risk of command injection by ensuring variables from the
   user can only impact the individual parameter instead of the entire command.
2. Requiring the customer to specify the command as a list-of-strings, escaping
   the parameters in that list of strings before it is passed to a sub-shell.
   Escaping the parameters should be done with a known-safe language-provided
   mechanism like PHP's
   `escapeshellargs <https://www.php.net/manual/en/function.escapeshellarg.php>`__,
   instead of attempting to write an escaping function.

Documentation should encourage the use of the parameterized method of specifying
commands over the single-string method, which **SHOULD** be deprecated.

Test cases
==========

The behavior on this page is checked by this test suite. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `process-credentials-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/process-credentials-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/identity-resolvers/tests/process-credentials-tests.schema.json>`__:
  The credentials the process provider returns for the output of the process, whether they refresh, failures, and logging. 6 tests.
