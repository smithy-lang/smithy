.. _aws-client-customizations-retries:

=======
Retries
=======

.. _aws-client-customizations-retries-out-of-scope:

Out of Scope
============

Some AWS SDKs perform additional retry behavior in special cases, usually
combined with client behavior beyond just retrying a request. The following
features are out of scope for this specification. AWS SDKs that have this
behavior MUST preserve it:

- Retrying endpoint discovery errors. The endpoint discovery specification
  defines specific cases where an operation can be retried.

.. _aws-client-customizations-retries-legacy-retry-mode:

Legacy Retry Mode
=================

In addition to ``standard`` and ``adaptive``, AWS SDKs have a third retry mode:

- legacy - The retry strategy an AWS SDK had before it implemented ``standard``.
  Its behavior varies per AWS SDK.

The rule for a retry mode that a client does not support applies to ``legacy``
too.

.. _aws-client-customizations-retries-retry-after-header:

Retry-After Header
==================

AWS SDKs **MUST** ignore the standard HTTP ``Retry-After`` header.

.. _aws-client-customizations-retries-retry-configuration:

Retry Configuration
===================

+----------------------+------------------+-------------------+-------------------+
| Env Var              | Config File      | Default           | Values            |
+======================+==================+===================+===================+
| ``AWS_MAX_ATTEMPTS`` | ``max_attempts`` | 3 (``legacy``:    | Positive Integers |
|                      |                  | the AWS SDK's own |                   |
|                      |                  | default)          |                   |
+----------------------+------------------+-------------------+-------------------+
| ``AWS_RETRY_MODE``   | ``retry_mode``   | standard          | legacy, standard, |
|                      |                  |                   | adaptive          |
+----------------------+------------------+-------------------+-------------------+

``AWS_MAX_ATTEMPTS`` and ``max_attempts`` set the max attempts value, and
``AWS_RETRY_MODE`` and ``retry_mode`` set the retry mode. In the ``legacy``
mode, the default max attempts is the AWS SDK's own max attempts default.

.. _aws-client-customizations-retries-configuration-precedence:

Configuration Precedence
------------------------

The standard config precedence used in the AWS SDKs applies to these config
values:

- Check client configuration.
- Next check for environment variables
- Next check in the shared ``~/.aws/config`` file.
- Finally fall back to default values.

Precedence is considered on a per-value basis e.g.if ``max_attempts`` is set in
your profile to ``"1"`` and ``AWS_RETRY_MODE`` is set to ``"adaptive"``, the
resulting config has a max attempts of 1 and a retry mode set to ``"adaptive"``.
