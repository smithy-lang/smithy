/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * The embedded flags that can be turned on or off in a pattern, for example {@code (?i)}.
 */
@SmithyUnstableApi
public enum PatternFlag {
    CASE_INSENSITIVE('i'),
    UNIX_LINES('d'),
    MULTILINE('m'),
    DOTALL('s'),
    UNICODE_CASE('u'),
    CANON_EQ('c'),
    COMMENTS('x'),
    UNICODE_CHARACTER_CLASS('U');

    private final char flagChar;

    PatternFlag(char flagChar) {
        this.flagChar = flagChar;
    }

    /**
     * @return the character used to toggle this flag in an embedded flag expression.
     */
    public char getFlagChar() {
        return flagChar;
    }

    /**
     * Gets a flag from its embedded flag character.
     *
     * @param c Character to look up.
     * @return the flag or null if the character is not a flag.
     */
    public static PatternFlag fromChar(int c) {
        for (PatternFlag flag : values()) {
            if (flag.flagChar == c) {
                return flag;
            }
        }
        return null;
    }
}
