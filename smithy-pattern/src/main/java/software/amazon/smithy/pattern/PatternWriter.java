/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.EnumSet;
import java.util.Locale;
import java.util.Set;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * Writes a {@link PatternNode} as a pattern that Java (and for the common subset, ECMA 262) can compile.
 *
 * <p>The output is canonical, not a copy of the source: it is semantically equivalent to the parsed pattern but
 * escapes are normalized, and every char except printable ASCII (which includes whitespace and controls, and any
 * non-ASCII char) is written as a hex escape. The result does not depend on the JDK that wrote it, and is safe even
 * when the {@code COMMENTS} flag is enabled.
 *
 * <p>One difference remains on Java 8: when the text of a pattern has a surrogate or a supplementary char, Java 8
 * never starts a {@code find()} match inside a surrogate pair of the input, and it does for the escapes. So a pattern
 * with a lone surrogate char U+DC00 as it is does not find a match in a pair that has it, and the written
 * {@code \x{dc00}} does on Java 8. Java 11 and later behave the same for both. Lone surrogates are not written as
 * they are, because they cannot be encoded in UTF-8.
 *
 * <p>Writing the result of parsing the output gives the same output.
 *
 * <p>In a class, the items of a right operand of {@code &&} that are not nested classes are written before the
 * nested classes, because Java 8 and 11 drop the nested classes that come first. So a class is written with the
 * meaning of its AST on every Java version, except for the negation of classes with nested classes or
 * intersections on Java 8 (see {@link PatternNode.CharClass}).
 *
 * <p>Nodes have the flags that are in effect where they appear, and the writer derives the inline flag expressions
 * from them. It tracks the flags the same way the JDK does while parsing (they change at an inline flag expression
 * and are restored at the end of a group), and writes an expression like {@code (?i)} or {@code (?-s)} before a
 * node whose flags differ from the current ones. As a result, a node that is not the root is written so it behaves
 * the same as in the pattern it came from, even when the flags came from an enclosing group. The JDK cannot turn
 * {@link PatternFlag#UNICODE_CHARACTER_CLASS} off, so an {@link IllegalStateException} is thrown for a tree that
 * needs to.
 */
@SmithyUnstableApi
public final class PatternWriter {

    private PatternWriter() {}

    /**
     * Writes a node as a pattern.
     *
     * @param node Node to write.
     * @return the pattern text.
     */
    public static String write(PatternNode node) {
        Writer writer = new Writer();
        node.accept(writer);
        return writer.sb.toString();
    }

    private static final class Writer implements PatternNode.Visitor<Void> {
        private final StringBuilder sb = new StringBuilder();
        private final EnumSet<PatternFlag> current = EnumSet.noneOf(PatternFlag.class);
        private boolean inClass;
        // The length of the output just after the last numeric backreference.
        private int numericBackreferenceEnd = -1;

        /**
         * Writes the flag expression needed to change the current flags to the given ones, if any.
         */
        private void switchFlags(Set<PatternFlag> target) {
            if (inClass || current.equals(target)) {
                return;
            }
            sb.append("(?");
            writeFlagChange(target);
            sb.append(')');
        }

        /**
         * Writes the flags to turn on and off to go from the current flags to the target, and makes the target the
         * current flags.
         */
        private void writeFlagChange(Set<PatternFlag> target) {
            EnumSet<PatternFlag> on = EnumSet.copyOf(target.isEmpty() ? EnumSet.noneOf(PatternFlag.class) : target);
            on.removeAll(current);
            EnumSet<PatternFlag> off = current.isEmpty() ? EnumSet.noneOf(PatternFlag.class) : EnumSet.copyOf(current);
            off.removeAll(target);
            if (off.contains(PatternFlag.UNICODE_CHARACTER_CLASS)) {
                throw new IllegalStateException("The JDK cannot turn off the " + PatternFlag.UNICODE_CHARACTER_CLASS
                        + " flag once it is on, so the pattern cannot be written");
            }
            if (on.contains(PatternFlag.UNICODE_CHARACTER_CLASS)) {
                // It turns UNICODE_CASE on too, so that one is turned off again if the target does not have it.
                on.remove(PatternFlag.UNICODE_CASE);
                if (!target.contains(PatternFlag.UNICODE_CASE)) {
                    off.add(PatternFlag.UNICODE_CASE);
                }
            }
            for (PatternFlag flag : on) {
                sb.append(flag.getFlagChar());
            }
            if (!off.isEmpty()) {
                sb.append('-');
                for (PatternFlag flag : off) {
                    sb.append(flag.getFlagChar());
                }
            }
            current.clear();
            current.addAll(target);
        }

        private void restore(Set<PatternFlag> saved) {
            current.clear();
            current.addAll(saved);
        }

        @Override
        public Void visitLiteral(PatternNode.Literal node) {
            switchFlags(node.getFlags());
            writeCodePoint(node.getCodePoint());
            return null;
        }

        private void writeCodePoint(int cp) {
            if (!inClass && sb.length() == numericBackreferenceEnd && cp >= '0' && cp <= '9') {
                // A digit right after a numeric backreference would be read as part of the reference, wherever the
                // two nodes are in the tree.
                sb.append("(?:)");
            }
            if (needsHexEscape(cp)) {
                if (cp <= 0xFF) {
                    sb.append("\\x").append(hex2(cp));
                } else {
                    sb.append("\\x{").append(Integer.toHexString(cp)).append('}');
                }
            } else if (isSyntax(cp)) {
                sb.append('\\').appendCodePoint(cp);
            } else {
                sb.appendCodePoint(cp);
            }
        }

        private String hex2(int cp) {
            String hex = Integer.toHexString(cp).toLowerCase(Locale.ENGLISH);
            return hex.length() == 1 ? "0" + hex : hex;
        }

        private boolean isSyntax(int cp) {
            if (inClass) {
                return cp == '\\' || cp == '^' || cp == '[' || cp == ']' || cp == '-' || cp == '&' || cp == '#';
            }
            switch (cp) {
                case '\\':
                case '^':
                case '$':
                case '.':
                case '|':
                case '?':
                case '*':
                case '+':
                case '(':
                case ')':
                case '[':
                case ']':
                case '{':
                case '}':
                case '#':
                    return true;
                default:
                    return false;
            }
        }

        private static boolean needsHexEscape(int cp) {
            // Only printable ASCII is written as is, so the output does not depend on the Unicode data of the JDK
            // that writes it, and has no invisible or ambiguous chars.
            return cp < 0x21 || cp > 0x7E;
        }

        @Override
        public Void visitDot(PatternNode.Dot node) {
            switchFlags(node.getFlags());
            sb.append('.');
            return null;
        }

        @Override
        public Void visitAnchor(PatternNode.Anchor node) {
            switchFlags(node.getFlags());
            sb.append(node.getKind().getSyntax());
            return null;
        }

        @Override
        public Void visitPredefinedClass(PatternNode.PredefinedClass node) {
            switchFlags(node.getFlags());
            sb.append('\\').append(node.getKind().getEscape());
            return null;
        }

        @Override
        public Void visitLineBreak(PatternNode.LineBreak node) {
            switchFlags(node.getFlags());
            sb.append("\\R");
            return null;
        }

        @Override
        public Void visitProperty(PatternNode.Property node) {
            switchFlags(node.getFlags());
            sb.append(node.isNegated() ? "\\P{" : "\\p{").append(node.getName()).append('}');
            return null;
        }

        @Override
        public Void visitBackreference(PatternNode.Backreference node) {
            switchFlags(node.getFlags());
            if (node.getName() != null) {
                sb.append("\\k<").append(node.getName()).append('>');
            } else {
                sb.append('\\').append(node.getNumber());
                numericBackreferenceEnd = sb.length();
            }
            return null;
        }

        @Override
        public Void visitCharClass(PatternNode.CharClass node) {
            switchFlags(node.getFlags());
            boolean previous = inClass;
            inClass = true;
            sb.append('[');
            if (node.isNegated()) {
                sb.append('^');
            }
            boolean firstOperand = true;
            for (PatternNode.ClassOperand operand : node.getOperands()) {
                if (firstOperand) {
                    operand.accept(this);
                } else {
                    sb.append("&&");
                    writeRightOperand(operand);
                }
                firstOperand = false;
            }
            sb.append(']');
            inClass = previous;
            return null;
        }

        /**
         * Writes the items of a right operand of {@code &&} that are not nested classes first: Java 8 and 11 drop
         * the nested classes that come before the first other item of a right operand, and every version reads
         * the nested classes that come after it.
         */
        private void writeRightOperand(PatternNode.ClassOperand operand) {
            for (PatternNode item : operand.getItems()) {
                if (!(item instanceof PatternNode.CharClass)) {
                    item.accept(this);
                }
            }
            for (PatternNode item : operand.getItems()) {
                if (item instanceof PatternNode.CharClass) {
                    item.accept(this);
                }
            }
        }

        @Override
        public Void visitClassOperand(PatternNode.ClassOperand node) {
            for (PatternNode item : node.getItems()) {
                item.accept(this);
            }
            return null;
        }

        @Override
        public Void visitClassRange(PatternNode.ClassRange node) {
            writeCodePoint(node.getLow());
            sb.append('-');
            writeCodePoint(node.getHigh());
            return null;
        }

        @Override
        public Void visitSequence(PatternNode.Sequence node) {
            for (PatternNode element : node.getElements()) {
                if (element instanceof PatternNode.Alternation) {
                    writeWrapped(element);
                } else {
                    element.accept(this);
                }
            }
            return null;
        }

        @Override
        public Void visitAlternation(PatternNode.Alternation node) {
            boolean first = true;
            for (PatternNode alternative : node.getAlternatives()) {
                if (!first) {
                    sb.append('|');
                }
                first = false;
                alternative.accept(this);
            }
            return null;
        }

        @Override
        public Void visitGroup(PatternNode.Group node) {
            switchFlags(node.getFlags());
            EnumSet<PatternFlag> saved = EnumSet.copyOf(current);
            switch (node.getKind()) {
                case CAPTURING:
                    sb.append('(');
                    break;
                case NAMED_CAPTURING:
                    sb.append("(?<").append(node.getName()).append('>');
                    break;
                case NON_CAPTURING:
                    sb.append("(?");
                    // Use the flags of the body when they differ, for example (?i:...).
                    if (!current.equals(node.getBody().getFlags())) {
                        writeFlagChange(node.getBody().getFlags());
                    }
                    sb.append(':');
                    break;
                case ATOMIC:
                    sb.append("(?>");
                    break;
                case LOOKAHEAD:
                    sb.append("(?=");
                    break;
                case NEGATIVE_LOOKAHEAD:
                    sb.append("(?!");
                    break;
                case LOOKBEHIND:
                    sb.append("(?<=");
                    break;
                case NEGATIVE_LOOKBEHIND:
                    sb.append("(?<!");
                    break;
                default:
                    throw new IllegalStateException("Unexpected group kind: " + node.getKind());
            }
            node.getBody().accept(this);
            sb.append(')');
            restore(saved);
            return null;
        }

        /**
         * Writes a node inside of a non-capturing group, so it can be quantified or sit in a sequence.
         */
        private void writeWrapped(PatternNode node) {
            EnumSet<PatternFlag> saved = EnumSet.copyOf(current);
            sb.append("(?:");
            node.accept(this);
            sb.append(')');
            restore(saved);
        }

        @Override
        public Void visitRepeat(PatternNode.Repeat node) {
            PatternNode body = node.getBody();
            if (needsGroup(body)) {
                writeWrapped(body);
            } else {
                body.accept(this);
            }
            int min = node.getMin();
            int max = node.getMax();
            if (min == 0 && max == 1) {
                sb.append('?');
            } else if (min == 0 && max == PatternNode.Repeat.UNBOUNDED) {
                sb.append('*');
            } else if (min == 1 && max == PatternNode.Repeat.UNBOUNDED) {
                sb.append('+');
            } else if (max == PatternNode.Repeat.UNBOUNDED) {
                sb.append('{').append(min).append(",}");
            } else if (min == max) {
                sb.append('{').append(min).append('}');
            } else {
                sb.append('{').append(min).append(',').append(max).append('}');
            }
            sb.append(node.getMode().getSuffix());
            return null;
        }

        private static boolean needsGroup(PatternNode body) {
            return body instanceof PatternNode.Sequence
                    || body instanceof PatternNode.Alternation
                    || body instanceof PatternNode.Repeat;
        }
    }
}
