/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import software.amazon.smithy.model.node.Node;

final class PatternTestUtils {

    /** Maximum number of states of the automata that the tests build. */
    static final int MAX_STATES = 100_000;

    /** The patterns from the task description. */
    static final String[] TASK_PATTERNS = {
            "^[0-9]+(?![\\s\\S])",
            "^(?!-)[a-zA-Z0-9-]{2,32}$",
            "^(AWS\\/)?(?=.{1,64}$)[A-Za-z0-9]+(?:[._-][A-Za-z0-9]+)*$",
            "^(?!\\s)(?!.*\\\\)(?!(.*/)?\\.\\.(/|$))[^/]+(/[^/]+)+$",
            "^(?![ \\t]*(?:\\[[Dd][Rr][Aa][Ff][Tt]\\]|\\([Dd][Rr][Aa][Ff][Tt]\\)|[Dd][Rr][Aa][Ff][Tt]:))"
                    + "[^\\p{Cc}]+(?![\\s\\S])",
            "^(?!\\.\\.?(?:/|(?![\\s\\S])))(?![\\s\\S]*/\\.\\.?(?:/|(?![\\s\\S])))[^\\p{Cc}\\\\/]+"
                    + "(?:/[^\\p{Cc}\\\\/]+)*(?![\\s\\S])",
            "^(?![-/.])(?!@(?![\\s\\S]))(?![\\s\\S]*\\.\\.)(?![\\s\\S]*//)(?![\\s\\S]*@\\{)(?![\\s\\S]*/\\.)"
                    + "(?![\\s\\S]*\\.lock/)(?![\\s\\S]*(?:\\.lock|[./])(?![\\s\\S]))[^\\p{Cc} ~^:?*\\[\\\\]+"
                    + "(?![\\s\\S])",
            "^(?!.*(.).*\\1)[dgimsuy]+$"
    };

    private PatternTestUtils() {}

    /**
     * An entry of the corpus generated with Java 8.
     */
    static final class Jdk8Entry {
        final String pattern;
        final boolean accepted;

        Jdk8Entry(String pattern, boolean accepted) {
            this.pattern = pattern;
            this.accepted = accepted;
        }
    }

    /**
     * Loads patterns with whether Pattern.compile on Java 8 accepted them, so the parser can be checked against
     * Java 8 behavior regardless of the JDK that runs the tests.
     */
    static List<Jdk8Entry> jdk8Corpus() throws IOException {
        List<Jdk8Entry> result = new ArrayList<>();
        try (InputStream in = PatternTestUtils.class.getResourceAsStream("jdk8-patterns.txt")) {
            String text = new String(readAll(in), StandardCharsets.UTF_8);
            // Git can check the file out with \r\n on Windows, and a pattern that ends with a backslash would then
            // escape the \r.
            for (String line : text.split("\r?\n")) {
                if (line.isEmpty() || line.startsWith("#")) {
                    continue;
                }
                result.add(new Jdk8Entry(unescape(line.substring(2)), line.charAt(0) == 'A'));
            }
        }
        return result;
    }

    private static byte[] readAll(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buffer = new byte[8192];
        int read;
        while ((read = in.read(buffer)) != -1) {
            out.write(buffer, 0, read);
        }
        return out.toByteArray();
    }

    private static String unescape(String value) {
        StringBuilder result = new StringBuilder();
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            if (c != '\\') {
                result.append(c);
                continue;
            }
            char next = value.charAt(++i);
            if (next == 'n') {
                result.append('\n');
            } else if (next == 't') {
                result.append('\t');
            } else if (next == 'u') {
                result.append((char) Integer.parseInt(value.substring(i + 1, i + 5), 16));
                i += 4;
            } else {
                result.append(next);
            }
        }
        return result.toString();
    }

    /**
     * Whether the tests run on Java 8, where the parser can be compared to the JDK without exceptions.
     */
    static boolean isJava8() {
        return System.getProperty("java.specification.version").equals("1.8");
    }

    /**
     * Patterns where later JDKs are known to differ from Java 8, so the JDK that runs the tests is not an oracle.
     */
    static boolean hasKnownJdkDifference(String pattern) {
        return !isJava8()
                && (pattern.contains("\\v") || Pattern.compile("\\(\\?[a-zA-Z]*-[a-zA-Z]*U").matcher(pattern).find());
    }

    /**
     * Compares two patterns over every string up to length 3 on a small alphabet, including the groups.
     *
     * @return null if they behave the same, otherwise a description of the first difference.
     */
    static String findDifference(Pattern a, Pattern b, String source) {
        StringBuilder alphabet = new StringBuilder("ab1-& \n");
        source.codePoints()
                .filter(c -> c < 0x250 && Character.isLetterOrDigit(c)
                        && alphabet.indexOf(new String(Character.toChars(c))) < 0)
                .limit(2)
                .forEach(alphabet::appendCodePoint);
        List<String> inputs = new ArrayList<>();
        inputs.add("");
        int start = 0;
        for (int length = 1; length <= 3; length++) {
            int end = inputs.size();
            for (int i = start; i < end; i++) {
                for (int j = 0; j < alphabet.length(); j++) {
                    inputs.add(inputs.get(i) + alphabet.charAt(j));
                }
            }
            start = end;
        }
        for (String input : inputs) {
            Matcher ma = a.matcher(input);
            Matcher mb = b.matcher(input);
            String difference = compare(ma, mb, ma.find(), mb.find(), input, "find");
            if (difference == null) {
                difference = compare(ma, mb, ma.matches(), mb.matches(), input, "matches");
            }
            if (difference == null) {
                difference = compare(ma, mb, ma.lookingAt(), mb.lookingAt(), input, "lookingAt");
            }
            if (difference != null) {
                return difference;
            }
        }
        return null;
    }

    private static String compare(Matcher a, Matcher b, boolean resultA, boolean resultB, String input, String what) {
        if (resultA != resultB) {
            return what + " differs on '" + input.replace("\n", "\\n") + "': " + resultA + " vs " + resultB;
        }
        if (resultA) {
            if (a.groupCount() != b.groupCount()) {
                return "group count differs";
            }
            for (int g = 0; g <= a.groupCount(); g++) {
                if (a.start(g) != b.start(g) || a.end(g) != b.end(g)) {
                    return what + " group " + g + " differs on '" + input.replace("\n", "\\n") + "'";
                }
            }
        }
        return null;
    }

    static Pattern compileOrNull(String pattern) {
        try {
            return Pattern.compile(pattern);
        } catch (RuntimeException e) {
            return null;
        }
    }

    /**
     * Finds the values of {@code @pattern("...")} in the .smithy files under the test resources.
     */
    static List<String> corpusFromTestModels() throws IOException {
        TreeSet<String> result = new TreeSet<>();
        Pattern find = Pattern.compile("@pattern\\((#re)?\\s*\"((?:\\\\.|[^\"\\\\])*)\"");
        Path root = Paths.get("src/test/resources");
        if (!Files.isDirectory(root)) {
            return Collections.emptyList();
        }
        List<Path> files;
        try (Stream<Path> stream = Files.walk(root)) {
            files = stream.filter(p -> p.toString().endsWith(".smithy")).collect(Collectors.toList());
        }
        for (Path file : files) {
            String text = new String(Files.readAllBytes(file), StandardCharsets.UTF_8);
            Matcher matcher = find.matcher(text);
            while (matcher.find()) {
                try {
                    result.add(Node.parse("\"" + matcher.group(2) + "\"").expectStringNode().getValue());
                } catch (RuntimeException e) {
                    // Not a plain string literal, ignore it.
                }
            }
        }
        return new ArrayList<>(result);
    }
}
