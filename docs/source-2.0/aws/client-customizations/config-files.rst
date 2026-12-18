.. _aws-client-customizations-config-files:

===================
Configuration files
===================

AWS SDKs support configuration via an ini-like configuration file, typically
located at ``~/.aws/config`` and ``~/.aws/credentials``. This specification
defines the structure of these configuration files. This format is publically
documented for the AWS CLI
`here <https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-configure.html>`__.

The specification is broken down into two sections:

1. **File Loading** - The way in which the files are loaded from disk into
   memory. This describes the parsing logic, but no specific settings or
   properties in the files.
2. **Property Handling** - The supported cross-sdk properties in the files and
   how they are used to load client regions and endpoint settings. This does not
   describe properties specific to one AWS SDK.

.. _aws-client-customizations-config-files-file-loading:

File Loading
============

::

   [default]
   aws_access_key_id = ACCESS_KEY_0
   aws_secret_access_key = SECRET_KEY_0

   # My Profile
   [profile my-profile]
   aws_access_key_id = ACCESS_KEY_1
   aws_secret_access_key = SECRET_KEY_1
   s3 =
     max_concurrent_requests = 20

The AWS SDK configuration files contain a set of *profiles*. A *profile* is a
set of configuration values that can be referenced from the AWS SDK using its
*profile name*. A *property* is an attribute attached to a profile in order to
configure some aspect of the AWS SDK when that profile is used.

In the example above, the ``default`` and ``my-profile`` profiles define
different ``aws_access_key_id`` and ``aws_secret_access_key`` properties.

.. _aws-client-customizations-config-files-terms:

Terms
-----

The following terms are used in the specification below.

+------------+---------------------+----------------------------+-----------------------+
| Term       | Definition          | Regular Expression         | Example               |
+============+=====================+============================+=======================+
| Line       | A single piece of   | ``[^\r\n]*``               | ``# Comment``         |
|            | content between     |                            |                       |
|            | line breaks         |                            |                       |
+------------+---------------------+----------------------------+-----------------------+
| Whitespace | Spacing used for    | ``[\t ]*``                 | A space               |
|            | ease of readability |                            |                       |
+------------+---------------------+----------------------------+-----------------------+
| Operator   | A single symbol     | Varies                     | ``=``                 |
|            | used to break up    |                            |                       |
|            | parts of a line     |                            |                       |
+------------+---------------------+----------------------------+-----------------------+
| Identifier | A unique reference  | ``[A-Za-z0-9_\-/.%@:\+]+`` | ``aws_access_key_id`` |
|            | that indexes a      |                            |                       |
|            | particular resource |                            |                       |
+------------+---------------------+----------------------------+-----------------------+
| Value      | An arbitrary value, | ``.*``                     | ``us-east-1``         |
|            | indexed by an       |                            |                       |
|            | identifier          |                            |                       |
+------------+---------------------+----------------------------+-----------------------+

.. _aws-client-customizations-config-files-file-types:

File Types
----------

Two files are used for AWS SDK configuration: a *configuration* file and a
*credentials* file. Both files are UTF-8 encoded and support all AWS SDK
configuration parameters, but have slight format differences.

============= ====================== ===============================
File          Default Location       Location Environment Variable
============= ====================== ===============================
Configuration ``~/.aws/config``      ``AWS_CONFIG_FILE``
Credentials   ``~/.aws/credentials`` ``AWS_SHARED_CREDENTIALS_FILE``
============= ====================== ===============================

**Default Location:** The location of the file by default.

**Location Environment Variable:** An environment variable that implementations
*must* support for overriding the default file location.

**User Home Resolution:** The user's home directory *must* be resolved when the
file location starts with ``~/`` or ``~`` followed by the operating system's
default path separator by checking the following variables, in order:

1. (All Platforms) The ``HOME`` environment variable.
2. (Windows Platforms) The ``USERPROFILE`` environment variable.
3. (Windows Platforms) The ``HOMEDRIVE`` environment variable prepended to the
   ``HOMEPATH`` environment variable (ie. ``$HOMEDRIVE$HOMEPATH``).
4. (Optional) A language-specific home path resolution function or variable.

If the implementation cannot determine the customer's platform, the
``USERPROFILE`` and ``HOMEDRIVE`` + ``HOMEPATH`` environment variables *must* be
checked for *all* platforms. If the implementation can determine the customer's
platform, the ``USERPROFILE`` and ``HOMEDRIVE`` + ``HOMEPATH`` environment
variables *must not* be checked on non-windows platforms.

If the user attempts to specify a specific user's home directory (eg.
``~username/.aws/config``), the implementation *should* resolve the base of the
path to the specified username's home directory (eg.
``/home/username/.aws/config``).

**Inaccessible File:** If a file is not found or cannot be opened in the
configured location, the implementation *must* treat it as an empty file, and
*must not* attempt to fall back to any other location.

.. _aws-client-customizations-config-files-line-types:

Line Types
----------

A line in a configuration file may be one of the following:

+------------------+-------------------+--------------------------------------+------------------------------------+
| Term             | Definition        | Examples                             | Format Overview                    |
+==================+===================+======================================+====================================+
| Section          | A line that       | ``[default]``,                       | ``[ Identifier ]``                 |
| Definition       | applies a name to | ``[profile my-profile]``,            | ``[ profile Identifier ]``         |
|                  | a set of          | ``[sso-session my-session]``         | ``[ sso-session Identifier ]``     |
|                  | properties        |                                      |                                    |
+------------------+-------------------+--------------------------------------+------------------------------------+
| Property         | A key, value      | ``aws_access_key_id = ACCESS_KEY_0`` | ``Identifier = Value``             |
| Definition       | property applied  |                                      |                                    |
|                  | to a section.     |                                      |                                    |
|                  | Keys are          |                                      |                                    |
|                  | case-insensitive. |                                      |                                    |
|                  | Values are        |                                      |                                    |
|                  | case-sensitive.   |                                      |                                    |
+------------------+-------------------+--------------------------------------+------------------------------------+
| Property         | The continuation  | A space, then                        | ``Whitespace Value``               |
| Continuation     | of a value        | ``max_concurrent_requests = 20``     | ``Whitespace Identifier = Value``  |
|                  | started in a      |                                      |                                    |
|                  | property          |                                      |                                    |
|                  | definition        |                                      |                                    |
+------------------+-------------------+--------------------------------------+------------------------------------+
| Comment Line     | A human-readable  | ``# My Profile``                     | ``# Value`` ``; Value``            |
|                  | line of text,     |                                      |                                    |
|                  | ignored by the    |                                      |                                    |
|                  | implementation    |                                      |                                    |
+------------------+-------------------+--------------------------------------+------------------------------------+
| Blank Line       | A whitespace-only | A space                              | ``Whitespace``                     |
|                  | line, ignored by  |                                      |                                    |
|                  | the               |                                      |                                    |
|                  | implementation    |                                      |                                    |
+------------------+-------------------+--------------------------------------+------------------------------------+

.. _aws-client-customizations-config-files-blank-line:

Blank Line
----------

A blank line is an empty line put into the file for readability. These lines
MUST be ignored by the AWS SDK.

**Format**: ``Whitespace``

.. _aws-client-customizations-config-files-comment-line:

Comment Line
------------

A comment line is a human-readable piece of text defined on its own line. These
lines MUST be ignored by the AWS SDK. Profile definition and property
definitions permit appending to a comment to the end, with certain caveats
discussed later.

**Format**: ``# Value`` or ``; Value`` **Components:** A comment line consists
of a *comment operator*, and a *body*.

+------------------+------------------------------------------------+----------+
| Component        | Description                                    | Type     |
+==================+================================================+==========+
| Comment Operator | A ``#`` or ``;`` indicating that the remainder | Operator |
|                  | of the line is a comment                       |          |
+------------------+------------------------------------------------+----------+
| Body             | The body of the comment, ignored by the AWS    | Value    |
|                  | SDK                                            |          |
+------------------+------------------------------------------------+----------+

**Examples:**

============================= ==================================
Example                       File
============================= ==================================
Declaring an empty comment    ``#`` ``;``
Declaring a non-empty comment ``# My Comment`` ``; My Comment``
============================= ==================================

.. _aws-client-customizations-config-files-profile-definition-line-section:

Profile Definition Line (Section)
---------------------------------

A profile definition line declares that the attributes that follow (until
another section definition is encountered) are part of a named collection of
attributes. This profile is referenced by the user when they use the AWS SDK.
For example, the CLI allows the customer to define the profile used as a
command-line parameter: ``aws s3 --profile my-profile``.

If the user does not specify the profile to be used, the ``default`` profile
*must* be used by the AWS SDK. The default profile *must* be overridable using
the ``AWS_PROFILE`` environment variable.

**Format (Configuration Files):**
``[ Whitespace? profile Whitespace Identifier Whitespace? ] Whitespace? CommentLine?``
**Format (Credentials Files):**
``[ Whitespace? Identifier Whitespace? ] Whitespace? CommentLine?``
**Components:** A profile line consists of *brackets*, and a *profile name*:
``[profile-name]``. A comment line can be appended after the value, with or
without whitespace separating it from the profile definition.

+--------------+-------------------------------+-------------------------------+
| Component    | Description                   | Type                          |
+==============+===============================+===============================+
| Brackets     | The ``[`` and ``]``           | ``Operator``                  |
|              | characters at the beginning   |                               |
|              | and end of the profile        |                               |
|              | definition                    |                               |
+--------------+-------------------------------+-------------------------------+
| Profile Name | An identifier that can be     | ``Identifier``                |
|              | referenced when the AWS SDK   | ``profile Identifier``        |
|              | is used to refer to this      |                               |
|              | group of properties           |                               |
+--------------+-------------------------------+-------------------------------+

In **configuration** files, the profile name *must* start with ``profile``. (eg.
``[profile profile-name]``), except where the profile name is ``default``. When
the profile name is ``default`` it *may* start with ``profile``. (eg.
``[profile default]`` or ``[default]``). Any amount of whitespace is permitted
between ``profile`` and the profile name.

In **credentials** files, the profile name *must not* start with ``profile``.
(eg. ``[profile-name]``).

**Examples:**

+-------------------------+----------------------------------------+-----------------------------+
| Example                 | Configuration File                     | Credentials File            |
+=========================+========================================+=============================+
| Declaring a profile     | ``[profile my-profile]``               | ``[my-profile]``            |
| named "my-profile"      |                                        |                             |
+-------------------------+----------------------------------------+-----------------------------+
| Declaring a commented   | ``[profile my-profile]; Comment``      | ``[my-profile]; Comment``   |
| profile named           |                                        |                             |
| "my-profile"            |                                        |                             |
+-------------------------+----------------------------------------+-----------------------------+
| Declaring a profile     | ``[ \t profile \t my-profile \t ] \t`` | ``[ \t my-profile \t ] \t`` |
| with extra whitespace   |                                        |                             |
+-------------------------+----------------------------------------+-----------------------------+
| Declaring the default   | ``[default]`` ``[profile default]``    | ``[default]``               |
| profile                 |                                        |                             |
+-------------------------+----------------------------------------+-----------------------------+

.. _aws-client-customizations-config-files-sso-session-definition-line-section:

SSO Session Definition Line (Section)
-------------------------------------

An ``sso-session`` definition line declares that the attributes that follow
(until another section definition is encountered) are part of a named collection
of attributes. This ``sso-session`` section is referenced by the user when
configuring a profile to derive an SSO token.

**Format (Configuration Files):**
``[ Whitespace? sso-session Whitespace Identifier Whitespace? ] Whitespace? CommentLine?``
**Format (Credentials Files):** This type of section is not valid in the
credentials file. **Components:** An SSO session section line consists of
*brackets*, and a *session name*: ``[sso-session-name]``. A comment line can be
appended after the value, with or without whitespace separating it from the
sso-session section definition.

+--------------+----------------------------------+----------------------------+
| Component    | Description                      | Type                       |
+==============+==================================+============================+
| Brackets     | The ``[`` and ``]`` characters   | ``Operator``               |
|              | at the beginning and end of the  |                            |
|              | SSO session definition           |                            |
+--------------+----------------------------------+----------------------------+
| Session Name | An identifier that can be        | ``sso-session Identifier`` |
|              | referenced when the AWS SDK is   |                            |
|              | used to refer to this group of   |                            |
|              | properties                       |                            |
+--------------+----------------------------------+----------------------------+

In **configuration** files, the session name *must* start with ``sso-session``.
(eg. ``[sso-session session-name]``). Any amount of whitespace is permitted
between ``sso-session`` and the session name. The session name *must* be
explicitly provided. A default ``sso-session`` section or default value for a
session name *must not* be supported. If the session name is empty, the section
and all following properties *must* be ignored.

**Examples:**

+-----------------------------+--------------------------------------------+------------------+
| Example                     | Configuration File                         | Credentials File |
+=============================+============================================+==================+
| Declaring a session named   | ``[sso-session my-session]``               | Invalid          |
| "my-session"                |                                            |                  |
+-----------------------------+--------------------------------------------+------------------+
| Declaring a commented       | ``[sso-session my-session]; Comment``      | Invalid          |
| session named "my-session"  |                                            |                  |
+-----------------------------+--------------------------------------------+------------------+
| Declaring a session with    | ``[ \t sso-session \t my-session \t ] \t`` | Invalid          |
| extra whitespace            |                                            |                  |
+-----------------------------+--------------------------------------------+------------------+

.. _aws-client-customizations-config-files-services-definition-line-section:

Services Definition Line (Section)
----------------------------------

A ``services`` definition declares that the attributes that follow (until
another section definition is encountered) are part of a named collection of
attributes. This ``services`` section is referenced in profile via the
``services`` parameter to configure clients for service-specific parameters.

**Format (Configuration Files):**
``[ Whitespace? services Whitespace Identifier Whitespace? ] Whitespace? CommentLine?``

**Format (Credentials Files):** This type of section is not valid in the
credentials file.

**Components:** A services configuration section line consists of *brackets*,
and a *services configuration name*: ``[services-configuration-name]``. A
comment line can be appended after the value, with or without whitespace
separating it from the services section definition.

+-------------------------+-------------------------+-------------------------+
| Component               | Description             | Type                    |
+=========================+=========================+=========================+
| Brackets                | The ``[`` and ``]``     | ``Operator``            |
|                         | characters at the       |                         |
|                         | beginning and end of    |                         |
|                         | the services definition |                         |
+-------------------------+-------------------------+-------------------------+
| Services configuration  | An identifier that can  | ``services Identifier`` |
| name                    | be referenced when the  |                         |
|                         | AWS SDK is used to      |                         |
|                         | refer to this group of  |                         |
|                         | properties              |                         |
+-------------------------+-------------------------+-------------------------+

In configuration files, the services configuration section name *MUST* start
with ``services``. (eg. ``[services services-config-name]``). Any amount of
whitespace is permitted between ``services`` and the name of the configuration
section. The services name *MUST* be explicitly provided. A default ``services``
section or default value for a ``services`` configuration name *MUST NOT* be
supported. If the ``services`` configuration name is empty, the section and all
following properties *MUST* be ignored.

*Examples:*

+-------------------------+-------------------------------------------------+-------------------------+
| Example                 | Configuration File                              | Credentials File        |
+=========================+=================================================+=========================+
| Declaring a services    | ``[services my-services-config]``               | Invalid, not allowed in |
| configuration named     |                                                 | credential file         |
| "my-services-config"    |                                                 |                         |
+-------------------------+-------------------------------------------------+-------------------------+
| Declaring a commented   | ``[services my-services-config]; Comment``      | Invalid, not allowed in |
| services configuration  |                                                 | credential file         |
+-------------------------+-------------------------------------------------+-------------------------+
| Declaring a services    | ``[ \t services \t my-services-config \t ] \t`` | Invalid, not allowed in |
| configuration with      |                                                 | credential file         |
| extra whitespace        |                                                 |                         |
+-------------------------+-------------------------------------------------+-------------------------+

.. _aws-client-customizations-config-files-property-definition-line:

Property Definition Line
------------------------

A property is an attribute configured in a particular profile. The set of
supported attributes is discussed later.

**Format:**
``Identifier Whitespace? = Whitespace? Value? Whitespace? (Whitespace CommentLine)?``
**Components:** A property definition line consists of a *key*, an *equals sign*
and a *value*: ``key = value``. A comment line can be appended after the value,
but it must be prepended with whitespace to separate it from the rest of the
value.

+----------------+--------------------------------------------+----------------+
| Component      | Description                                | Type           |
+================+============================================+================+
| Property Key   | An identifier defined by the AWS SDK as a  | ``Identifier`` |
|                | supported setting. Property keys MUST be   |                |
|                | considered case-insensitive.               |                |
+----------------+--------------------------------------------+----------------+
| Equals Sign    | The ``=`` between the property key and     | ``Operator``   |
|                | value                                      |                |
+----------------+--------------------------------------------+----------------+
| Property Value | The customer-defined value for the setting | ``Value``      |
+----------------+--------------------------------------------+----------------+

**Implementation Guidance:** After parsing, profiles undergo complex merging
logic to merge profile from multiple individual files. To reduce the risk of
bugs, AWS SDKs MAY lowercase all profile keys during the parsing phase to
simplify later logic.

**Examples:**

+-----------------------------------------+------------------------------------+
| Example                                 | File                               |
+=========================================+====================================+
| Declaring a property ``key`` with value | ``key = my value``                 |
| ``my value``                            |                                    |
+-----------------------------------------+------------------------------------+
| Declaring a commented property ``key``  | ``key = my value ; Comment``       |
| with value ``my value``                 |                                    |
+-----------------------------------------+------------------------------------+
| Declaring a property ``key`` with value | ``key = my value; Failed Comment`` |
| ``my value; Failed Comment``            |                                    |
+-----------------------------------------+------------------------------------+
| Declaring a property with extra         | ``key \t = \t my value \t``        |
| whitespace                              |                                    |
+-----------------------------------------+------------------------------------+
| Declaring a property with minimal       | ``key=my value``                   |
| spacing                                 |                                    |
+-----------------------------------------+------------------------------------+

.. _aws-client-customizations-config-files-property-continuation-line:

Property Continuation Line
--------------------------

A property continuation adds additional information to the value of the previous
property definition. For example, ``region = us-`` followed by the line
``west-2`` defines the value of the ``region`` property to be ``us-\nwest-2``.
This whitespace-based continuation is described in more formal details in `RFC
882, section 3.1.1 <https://tools.ietf.org/html/rfc822.html#section-3.1.1>`__.

If a blank (empty valued) property is followed by a property continuation, the
property continuation is considered to be a sub-property of the blank property.
In this case, the property continuation line must be parsed in the same manner
as a Property Definition, except that comments are also considered part of the
sub-property's value. For example, ``s3 =`` followed by the line
``max_concurrent_requests = 30`` defines the value of the ``s3`` property to be
a mapping from ``max_concurrent_requests`` to ``30``.

**Continuing a non-blank property definition**

**Format:** ``Whitespace Value Whitespace?`` **Components:** A property
continuation consists of *whitespace* followed by a *value*. Unlike Profile and
Property definitions, a comment appended to a property continuation is
considered part of the value.

+------------+----------------------------------------------------+------------+
| Component  | Description                                        | Type       |
+============+====================================================+============+
| Whitespace | An indicator that the value to follow is part of   | Whitespace |
|            | the previous property definition                   |            |
+------------+----------------------------------------------------+------------+
| Value      | The value that must be appended to the previous    | Value      |
|            | property definition's value (prepended with a new  |            |
|            | line)                                              |            |
+------------+----------------------------------------------------+------------+

**Examples:**

+---------------------------------------+----------------------------------------------------+
| Example                               | File                                               |
+=======================================+====================================================+
| Adding ``\nwest-2`` to the ``region`` | ``region = us-\n west-2``                          |
| property                              |                                                    |
+---------------------------------------+----------------------------------------------------+
| Adding                                | ``region = us-\n west-2 # Failed Comment Attempt`` |
| ``\nwest-2 # Failed Comment Attempt`` |                                                    |
| to the ``region`` property            |                                                    |
+---------------------------------------+----------------------------------------------------+
| Adding ``\nwest-2`` to the ``region`` | ``region \t = \t us-\n \t west-2 \t``              |
| property with extra whitespace        |                                                    |
+---------------------------------------+----------------------------------------------------+

**Continuing a blank property definition (sub-property)**

**Formal Format:**
``Whitespace Identifier Whitespace? = Whitespace? Value Whitespace?``
**Components:** A sub-property consists of *whitespace* followed by a *key* for
the sub-property, an *equals sign* and a *value*: ``\tkey = value``. A comment
line cannot be appended after the value. A property continuation cannot be used.
Any content after the ``=`` sign is considered part of the value.

+--------------------------------------+------------------------------------------------------------------+
| Example                              | File                                                             |
+======================================+==================================================================+
| Setting ``max_concurrent_requests``  | ``s3 =\n max_concurrent_requests = 30``                          |
| to ``30`` under the parent ``s3``    |                                                                  |
| property                             |                                                                  |
+--------------------------------------+------------------------------------------------------------------+
| Setting ``max_concurrent_requests``  | ``s3 =\n max_concurrent_requests = 30 ; Failed Comment Attempt`` |
| to ``30 ; Failed Comment Attempt``   |                                                                  |
| under the parent ``s3`` property     |                                                                  |
+--------------------------------------+------------------------------------------------------------------+
| Setting ``max_concurrent_requests``  | ``s3 \t = \t \n \t max_concurrent_requests \t = \t 30 \t``       |
| to ``30`` under the parent ``s3``    |                                                                  |
| property with extra whitespace       |                                                                  |
+--------------------------------------+------------------------------------------------------------------+
| Setting ``max_concurrent_requests``  | ``s3=\n max_concurrent_requests=30``                             |
| to ``30`` under the parent ``s3``    |                                                                  |
| property with minimal spacing        |                                                                  |
+--------------------------------------+------------------------------------------------------------------+

A sub-property line can be followed by a sub-property line.

+--------------------------------------+------------------------------------------------------------+
| Example                              | File                                                       |
+======================================+============================================================+
| Setting ``max_concurrent_requests``  | ``s3 =\n max_concurrent_requests = 30\n max_retries = 10`` |
| to ``30`` and ``max_retries`` to     |                                                            |
| ``10`` under the parent ``s3``       |                                                            |
| property                             |                                                            |
+--------------------------------------+------------------------------------------------------------+

If a sub-property line is followed by a property line, the sub-property section
is concluded.

+--------------------------------------+--------------------------------------------------------------------------------+
| Example                              | File                                                                           |
+======================================+================================================================================+
| Setting ``max_concurrent_requests``  | ``s3 =\n max_concurrent_requests = 30\n max_retries = 10\nregion = us-west-2`` |
| to ``30`` and ``max_retries`` to     |                                                                                |
| ``10`` under the parent ``s3``       |                                                                                |
| property and ``region`` to           |                                                                                |
| ``us-west-2``                        |                                                                                |
+--------------------------------------+--------------------------------------------------------------------------------+

A section can contain multiple sub-property sections.

+--------------------------------------+---------------------------------------------------------------------------------------------+
| Example                              | File                                                                                        |
+======================================+=============================================================================================+
| Setting ``max_concurrent_requests``  | ``s3 =\n max_concurrent_requests = 30\ndynamodb =\n endpoint_url = https://localhost:1234`` |
| to ``30`` under the parent ``s3``    |                                                                                             |
| property and ``endpoint_url`` to     |                                                                                             |
| ``https://localhost:1234`` under the |                                                                                             |
| parent ``dynamodb`` property         |                                                                                             |
+--------------------------------------+---------------------------------------------------------------------------------------------+

.. _aws-client-customizations-config-files-edge-cases:

Edge Cases
----------

.. _aws-client-customizations-config-files-unknown-line-type:

Unknown Line Type
~~~~~~~~~~~~~~~~~

In the event that a line cannot be determined to be one of the types documented
above, parsing of the profile *must* fail immediately.

The following examples constitute unknown line types:

1. A profile definition without a closing ``]``
2. A property definition without an ``=``
3. A sub-property definition without an ``=``

.. _aws-client-customizations-config-files-invalid-profile-name:

Invalid Profile Name
~~~~~~~~~~~~~~~~~~~~

In the event of an invalid profile name, the entire profile and its properties
*must* be ignored.

A profile name is considered invalid if:

1. A non-default profile is defined in the configuration file *without* the
   "profile" prefix.
2. A profile is defined in the credentials file *with* the "profile" prefix.
3. A profile name includes invalid characters, such as spaces.

.. _aws-client-customizations-config-files-invalid-property-name:

Invalid Property Name
~~~~~~~~~~~~~~~~~~~~~

In the event of an invalid property name, the property *must* be ignored.

A property name is considered invalid if the property definition key includes
invalid characters, such as spaces.

.. _aws-client-customizations-config-files-duplicate-profiles-in-the-same-file:

Duplicate Profiles in the Same File
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

When a profile is defined multiple times in the same file, their properties
*must* be merged.

In the configuration file, ``[default]`` and ``[profile default]`` are *not*
considered duplicate profiles. When both of these profiles are defined, the
properties in ``[profile default]`` *must* be used, and the properties in
``[default]`` must be dropped.

**Example 1**

::

   [default]
   aws_access_key_id = ACCESS_KEY_0

   [default]
   aws_secret_access_key = SECRET_KEY_1

The values used for the ``default`` profile *must* contain both
``aws_access_key_id = ACCESS_KEY_0`` and
``aws_secret_access_key = SECRET_KEY_1``.

**Example 2**

::

   # Configuration File
   [default]
   aws_access_key_id = ACCESS_KEY_0
   aws_secret_access_key = SECRET_KEY_0
   region = us-west-1

   [profile default]
   aws_access_key_id = ACCESS_KEY_1

   [profile default]
   aws_secret_access_key = SECRET_KEY_1

   [default]
   region = us-west-1

The values used for the ``default`` profile *must* contain exactly
``aws_access_key_id = ACCESS_KEY_1`` and
``aws_secret_access_key = SECRET_KEY_1``. Values in the first and fourth profile
definition are ignored because the second and third profiles have a ``profile``
prefix, and such profiles always take precedence over their non-prefixed
duplicates. The values in the second and third profiles are merged.

.. _aws-client-customizations-config-files-duplicate-profiles-in-different-files:

Duplicate Profiles in Different Files
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

When a profile is defined in both the configuration and credentials files, their
properties *must* be merged.

When a profile has the same property defined in both the configuration and
credentials files, the credentials properties *must* be used.

**Example 1**

*Configuration File*

::

   [default]
   aws_access_key_id = ACCESS_KEY_0
   aws_secret_access_key = SECRET_KEY_0
   region = us-west-1

   [profile default]
   aws_access_key_id = ACCESS_KEY_1
   region = us-east-1

*Credentials File*

::

   [default]
   aws_access_key_id = ACCESS_KEY_2
   aws_secret_access_key = SECRET_KEY_2

The values used for the ``default`` profile *must* contain exactly
``aws_access_key_id = ACCESS_KEY_2``, ``aws_secret_access_key = SECRET_KEY_2``
and ``region = us-east-1`` because ``profile default`` is used from the
configuration file, and credential file properties override configuration file
properties.

.. _aws-client-customizations-config-files-duplicate-properties:

Duplicate Properties
~~~~~~~~~~~~~~~~~~~~

In the event of a duplicate property definition within the same file and
profile, the later attribute in the profile *must* be used. Note: ``REGION``,
``region``, ``Region`` etc. are all considered duplicates of the same
properties.

**Examples**

::

   [default]
   region = us-east-1
   region = us-west-2

or

::

   [default]
   region = us-east-1

   [default]
   region = us-west-2

The values used for the ``default`` profile in both of these cases *must* be
``region = us-west-2``.

.. _aws-client-customizations-config-files-invalid-line-ordering:

Invalid Line Ordering
~~~~~~~~~~~~~~~~~~~~~

If the user attempts to configure a parameter before they have specified a
profile definition, parsing of the profile *must* fail immediately.

If the user attempts to define a continuation before they have specified a
property within the current profile, parsing of the profile *must* fail
immediately.

**Example 1**

::

   region = us-east-1
   [default]

Parsing of this file must fail, because the property ``region`` was defined
outside of a profile.

**Example 2**

::

   [default]
   region = us-

   [default]
     west-1

Parsing of this file must fail, because the continuation was not defined in the
same profile as the property.

.. _aws-client-customizations-config-files-property-keys-are-case-insensitive:

Property keys are case-insensitive
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Property keys are case-insensitive. The following config files MUST behave
identically:

**File 1**

::

   [default]
   region = us-east-1

**File 2**

::

   [default]
   REGION = us-east-1

.. _aws-client-customizations-config-files-error-logging:

Error Logging
~~~~~~~~~~~~~

Implementations are encouraged to log when information in a profile is ignored
due to common syntax errors. In particular the following situations *should* be
logged as a warning to the customer:

1. A profile is ignored because its declaration was invalid.
2. A profile property is ignored because it included invalid characters.
3. A profile property is ignored because it was duplicated later in the profile.
4. A profile property in the configuration file is ignored because it was
   already defined in the credentials file.
5. A language-specific feature is used that will not work with other AWS SDKs
   because it deviates from this specification.
6. A ``[default]`` profile in a configuration file is ignored because it was
   defined in the same file as a ``[profile default]`` profile.
7. A language-specific feature is used that will not work with other AWS SDKs
   because it deviates from this specification.

When file parsing fails or errors are logged, implementations *should* reference
the problematic line number and any contextual information neccessary to explain
the customer's mistake and how to fix it. Implementations *should* reference the
formal CLI documentation for the file format. Value components (eg. comments,
property values) *must* never be logged.

.. _aws-client-customizations-config-files-property-handling:

Property Handling
=================

Once the file is loaded into memory according to the specification above, the
following properties are standardized between the different AWS SDK
implementations:

Note: all of these properties keys are case-insensitive.

============= ========================================================
Property Name Description
============= ========================================================
``region``    The AWS signing and endpoint region to use for a profile
============= ========================================================

.. _aws-client-customizations-config-files-region-loading:

Region Loading
--------------

When a customer is acting under a particular profile (either the default profile
or a profile they have requested), the ``region`` property specifies which
region should be used to construct the AWS endpoint and which region should be
used in AWS V4 signing.

.. _aws-client-customizations-config-files-endpoint-settings:

Endpoint Settings
-----------------

The following settings configure endpoint resolution. Each one sets an `endpoint
rule set built-in <https://smithy.io/2.0/aws/rules-engine/built-ins.html>`__.
Each setting is read from client configuration, then the environment variable,
then the profile property, in that order of precedence. When none of them sets
it, the built-in keeps its default.

+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+
| Setting       | Environment Variable                         | Profile Property                         | Values       | Built-in                                    |
+===============+==============================================+==========================================+==============+=============================================+
| FIPS          | ``AWS_USE_FIPS_ENDPOINT``                    | ``use_fips_endpoint``                    | ``true``,    | ``AWS::UseFIPS``                            |
| endpoints     |                                              |                                          | ``false``    |                                             |
+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+
| Dual-stack    | ``AWS_USE_DUALSTACK_ENDPOINT``               | ``use_dualstack_endpoint``               | ``true``,    | ``AWS::UseDualStack``                       |
| endpoints     |                                              |                                          | ``false``    |                                             |
+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+
| S3 Access     | ``AWS_S3_USE_ARN_REGION``                    | ``s3_use_arn_region``                    | ``true``,    | ``AWS::S3::UseArnRegion``                   |
| Point ARN     |                                              |                                          | ``false``    |                                             |
| region        |                                              |                                          |              |                                             |
+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+
| S3            | ``AWS_S3_DISABLE_MULTIREGION_ACCESS_POINTS`` | ``s3_disable_multiregion_access_points`` | ``true``,    | ``AWS::S3::DisableMultiRegionAccessPoints`` |
| Multi-Region  |                                              |                                          | ``false``    |                                             |
| Access Points |                                              |                                          |              |                                             |
+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+
| STS regional  | ``AWS_STS_REGIONAL_ENDPOINTS``               | ``sts_regional_endpoints``               | ``legacy``,  | ``AWS::STS::UseGlobalEndpoint``, ``true``   |
| endpoints     |                                              |                                          | ``regional`` | when the value is ``legacy``                |
+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+
| S3            | ``AWS_S3_US_EAST_1_REGIONAL_ENDPOINT``       | ``s3_us_east_1_regional_endpoint``       | ``legacy``,  | ``AWS::S3::UseGlobalEndpoint``, ``true``    |
| ``us-east-1`` |                                              |                                          | ``regional`` | when the value is ``legacy``                |
| regional      |                                              |                                          |              |                                             |
| endpoint      |                                              |                                          |              |                                             |
+---------------+----------------------------------------------+------------------------------------------+--------------+---------------------------------------------+

The ``s3_use_arn_region`` and ``s3_disable_multiregion_access_points`` settings
**MUST** only accept ``true`` or ``false``, and the AWS SDK **MUST** provide an
error for any other value. The values of ``sts_regional_endpoints`` and
``s3_us_east_1_regional_endpoint`` are case insensitive. If
``sts_regional_endpoints`` is set to a value other than ``legacy`` or
``regional``, the AWS SDK should fail and report the error to the user.

Test cases
==========

The behavior on this page is checked by these test suites. Each suite is a JSON file with a JSON Schema that defines it. Each test has an ``id`` and a ``documentation`` sentence.

* `config-file-location-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/config-file-location-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/config-file-location-tests.schema.json>`__:
  Which configuration file, credentials file and profile are loaded for a given environment and platform. 10 tests.
* `config-file-parser-tests.json
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/config-file-parser-tests.json>`__
  and its `schema
  <https://github.com/smithy-lang/smithy/blob/main/docs/source-2.0/aws/client-customizations/tests/config-file-parser-tests.schema.json>`__:
  How the contents of a configuration file and a credentials file become profiles and SSO sessions, and which contents fail to parse. 118 tests.
