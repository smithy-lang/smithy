/*
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0
 */
package software.amazon.smithy.pattern;

import java.util.Collections;
import java.util.EnumSet;
import java.util.List;
import java.util.Objects;
import java.util.Set;

import software.amazon.smithy.utils.ListUtils;
import software.amazon.smithy.utils.SmithyUnstableApi;

/**
 * A node in the AST of a parsed pattern.
 *
 * <p>Nodes are immutable. Every node knows the char offsets in the source pattern it was parsed from (or -1 when it
 * was not parsed from a source) and the flags that were in effect where it appears. Equality ignores offsets.
 * {@link #toString()} writes the node as a pattern.
 *
 * <p>The parser creates nodes with package-private constructors that do not validate their arguments, because they
 * mirror what the JDK accepts. Code that builds or rewrites patterns uses the {@code of} factory methods, which
 * validate their arguments and use {@link #NO_OFFSET} for the offsets.
 */
@SmithyUnstableApi
public abstract class PatternNode {

    /**
     * The value of {@link #getStart()} and {@link #getEnd()} for nodes that are not from a parsed pattern.
     */
    public static final int NO_OFFSET = -1;

    private final int start;
    private final int end;
    private final Set<PatternFlag> flags;

    PatternNode(int start, int end, Set<PatternFlag> flags) {
        this.start = start;
        this.end = end;
        this.flags = resolveFlags(flags);
    }

    /**
     * @return the offset of the first char of this node in the source pattern, or -1.
     */
    public final int getStart() {
        return start;
    }

    /**
     * @return the offset after the last char of this node in the source pattern, or -1.
     */
    public final int getEnd() {
        return end;
    }

    /**
     * Gets the flags in effect where this node appears, with inline flag expressions like {@code (?i)} already
     * applied. Inline flag expressions are not nodes, they only change the flags of the nodes that follow them
     * until the end of the enclosing group. For a container node (a sequence, an alternation, or a group) these are
     * the flags at the start of the node. {@link PatternFlag#COMMENTS} is never included because it only affects
     * how the text of a pattern is tokenized.
     *
     * <p>Like in the JDK, {@code (?U)} turns on both {@link PatternFlag#UNICODE_CHARACTER_CLASS} and
     * {@link PatternFlag#UNICODE_CASE}, and a later {@code (?-u)} turns {@link PatternFlag#UNICODE_CASE} off again.
     *
     * @return the flags in effect where this node appears.
     */
    public final Set<PatternFlag> getFlags() {
        return flags;
    }

    /**
     * Applies a visitor to this node.
     *
     * @param visitor Visitor to apply.
     * @param <T>     Value returned by the visitor.
     * @return the value returned by the visitor.
     */
    public abstract <T> T accept(Visitor<T> visitor);

    /**
     * Gets the nodes directly inside of this node, in the order they appear in the pattern: the elements of a
     * sequence, the alternatives of an alternation, the body of a group or a quantified node, the operands of a
     * class, and the items of an operand. The list is empty for the other nodes.
     *
     * @return the children of the node.
     */
    public List<PatternNode> getChildren() {
        return Collections.emptyList();
    }

    @Override
    public final String toString() {
        return PatternWriter.write(this);
    }

    static void requireCodePoint(int codePoint, String description) {
        if (!Character.isValidCodePoint(codePoint)) {
            throw new IllegalArgumentException("Invalid " + description + ": " + codePoint);
        }
    }

    private static Set<PatternFlag> resolveFlags(Set<PatternFlag> flags) {
        EnumSet<PatternFlag> copy = EnumSet.noneOf(PatternFlag.class);
        copy.addAll(flags);
        // Comments mode only changes how the pattern text is tokenized, it has no effect on the nodes.
        copy.remove(PatternFlag.COMMENTS);
        return Collections.unmodifiableSet(copy);
    }

    /**
     * Visits the nodes of a pattern.
     *
     * @param <T> Value returned by the visitor.
     */
    public interface Visitor<T> {
        T visitLiteral(Literal node);

        T visitDot(Dot node);

        T visitAnchor(Anchor node);

        T visitPredefinedClass(PredefinedClass node);

        T visitLineBreak(LineBreak node);

        T visitProperty(Property node);

        T visitBackreference(Backreference node);

        T visitCharClass(CharClass node);

        T visitClassOperand(ClassOperand node);

        T visitClassRange(ClassRange node);

        T visitSequence(Sequence node);

        T visitAlternation(Alternation node);

        T visitGroup(Group node);

        T visitRepeat(Repeat node);

        /**
         * A visitor that sends the nodes it does not override to {@link #getDefault(PatternNode)}. Prefer it to
         * implementing {@link Visitor} directly, since new kinds of nodes will not break it.
         *
         * @param <T> Value returned by the visitor.
         */
        abstract class Default<T> implements Visitor<T> {

            /**
             * Gets the value for a node that the visitor does not override.
             *
             * @param node Node to visit.
             * @return the value.
             */
            protected abstract T getDefault(PatternNode node);

            @Override
            public T visitLiteral(Literal node) {
                return getDefault(node);
            }

            @Override
            public T visitDot(Dot node) {
                return getDefault(node);
            }

            @Override
            public T visitAnchor(Anchor node) {
                return getDefault(node);
            }

            @Override
            public T visitPredefinedClass(PredefinedClass node) {
                return getDefault(node);
            }

            @Override
            public T visitLineBreak(LineBreak node) {
                return getDefault(node);
            }

            @Override
            public T visitProperty(Property node) {
                return getDefault(node);
            }

            @Override
            public T visitBackreference(Backreference node) {
                return getDefault(node);
            }

            @Override
            public T visitCharClass(CharClass node) {
                return getDefault(node);
            }

            @Override
            public T visitClassOperand(ClassOperand node) {
                return getDefault(node);
            }

            @Override
            public T visitClassRange(ClassRange node) {
                return getDefault(node);
            }

            @Override
            public T visitSequence(Sequence node) {
                return getDefault(node);
            }

            @Override
            public T visitAlternation(Alternation node) {
                return getDefault(node);
            }

            @Override
            public T visitGroup(Group node) {
                return getDefault(node);
            }

            @Override
            public T visitRepeat(Repeat node) {
                return getDefault(node);
            }
        }
    }

    /**
     * A single code point. Also used inside character classes.
     */
    public static final class Literal extends PatternNode {
        private final int codePoint;

        Literal(int codePoint, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.codePoint = codePoint;
        }

        public int getCodePoint() {
            return codePoint;
        }

        /**
         * Creates a literal that is not from a parsed pattern.
         *
         * @param codePoint Code point to match.
         * @param flags     Flags in effect.
         * @return the node.
         */
        public static Literal of(int codePoint, Set<PatternFlag> flags) {
            requireCodePoint(codePoint, "code point");
            return new Literal(codePoint, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitLiteral(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Literal that = (Literal) o;
            return that.codePoint == codePoint
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + codePoint;
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * The {@code .} character. Which chars it matches depends on the {@code DOTALL} and {@code UNIX_LINES} flags.
     */
    public static final class Dot extends PatternNode {
        Dot(Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitDot(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Dot that = (Dot) o;
            return that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + "dot".hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A zero width assertion that is not a group.
     */
    public static final class Anchor extends PatternNode {

        /**
         * The kinds of anchors.
         */
        public enum Kind {
            /**
             * {@code ^}. Depends on the {@code MULTILINE} flag.
             */
            LINE_START("^"),
            /**
             * {@code $}. Depends on the {@code MULTILINE} flag.
             */
            LINE_END("$"),
            WORD_BOUNDARY("\\b"),
            NOT_WORD_BOUNDARY("\\B"),
            INPUT_START("\\A"),
            LAST_MATCH_END("\\G"),
            INPUT_END_BEFORE_TERMINATOR("\\Z"),
            INPUT_END("\\z");

            private final String syntax;

            Kind(String syntax) {
                this.syntax = syntax;
            }

            public String getSyntax() {
                return syntax;
            }
        }

        private final Kind kind;

        Anchor(Kind kind, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.kind = Objects.requireNonNull(kind, "kind");
        }

        public Kind getKind() {
            return kind;
        }

        /**
         * Creates an anchor that is not from a parsed pattern.
         *
         * @param kind  Kind of anchor.
         * @param flags Flags in effect.
         * @return the node.
         */
        public static Anchor of(Kind kind, Set<PatternFlag> flags) {
            return new Anchor(kind, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitAnchor(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Anchor that = (Anchor) o;
            return that.kind == kind && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + kind.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A predefined class like {@code \d}. Also used inside character classes.
     */
    public static final class PredefinedClass extends PatternNode {

        /**
         * The kinds of predefined classes.
         */
        public enum Kind {
            DIGIT('d'),
            NOT_DIGIT('D'),
            SPACE('s'),
            NOT_SPACE('S'),
            WORD('w'),
            NOT_WORD('W'),
            HORIZONTAL_SPACE('h'),
            NOT_HORIZONTAL_SPACE('H'),
            VERTICAL_SPACE('v'),
            NOT_VERTICAL_SPACE('V');

            private final char escape;
            Kind(char escape) {
                this.escape = escape;
            }

            /**
             * @return the char after the backslash.
             */
            public char getEscape() {
                return escape;
            }
        }

        private final Kind kind;

        PredefinedClass(Kind kind, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.kind = Objects.requireNonNull(kind);
        }

        public Kind getKind() {
            return kind;
        }

        /**
         * Creates a predefined class that is not from a parsed pattern.
         *
         * @param kind  Kind of class.
         * @param flags Flags in effect.
         * @return the node.
         */
        public static PredefinedClass of(Kind kind, Set<PatternFlag> flags) {
            return new PredefinedClass(kind, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitPredefinedClass(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            PredefinedClass that = (PredefinedClass) o;
            return that.kind == kind && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + kind.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * The {@code \R} linebreak matcher.
     */
    public static final class LineBreak extends PatternNode {
        LineBreak(Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitLineBreak(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            LineBreak that = (LineBreak) o;
            return that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + "linebreak".hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A {@code \p{name}} or {@code \P{name}} class. The name is not validated, it is exactly the text between the
     * braces (or the single letter in the {@code \pL} form).
     */
    public static final class Property extends PatternNode {
        private final String name;
        private final boolean negated;

        Property(String name, boolean negated, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.name = Objects.requireNonNull(name);
            this.negated = negated;
        }

        public String getName() {
            return name;
        }

        public boolean isNegated() {
            return negated;
        }

        /**
         * Creates a property class that is not from a parsed pattern.
         *
         * @param name    Name of the property. It cannot be empty or contain a closing curly brace.
         * @param negated True for {@code \P}.
         * @param flags   Flags in effect.
         * @return the node.
         */
        public static Property of(String name, boolean negated, Set<PatternFlag> flags) {
            if (name.isEmpty() || name.indexOf('}') >= 0) {
                throw new IllegalArgumentException("Invalid property name: " + name);
            }
            return new Property(name, negated, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitProperty(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Property that = (Property) o;
            return that.name.equals(name)
                    && that.negated == negated
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + name.hashCode();
            result = 31 * result + Boolean.hashCode(negated);
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A reference to a capturing group, either by number ({@code \1}) or by name ({@code \k<name>}).
     */
    public static final class Backreference extends PatternNode {
        private final int number;
        private final String name;

        private Backreference(int number, String name, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.number = number;
            this.name = name;
        }

        static Backreference ofNumber(int number, Set<PatternFlag> flags, int start, int end) {
            return new Backreference(number, null, flags, start, end);
        }

        static Backreference ofName(String name, Set<PatternFlag> flags, int start, int end) {
            return new Backreference(-1, Objects.requireNonNull(name), flags, start, end);
        }

        /**
         * @return the group number, or -1 if this is a reference by name.
         */
        public int getNumber() {
            return number;
        }

        /**
         * @return the group name, or null if this is a reference by number.
         */
        public String getName() {
            return name;
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitBackreference(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Backreference that = (Backreference) o;
            return that.number == number
                    && Objects.equals(that.name, name)
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + number;
            result = 31 * result + Objects.hashCode(name);
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A range of code points inside a character class, like {@code a-z}.
     */
    public static final class ClassRange extends PatternNode {
        private final int low;
        private final int high;

        ClassRange(int low, int high, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.low = low;
            this.high = high;
        }

        public int getLow() {
            return low;
        }

        public int getHigh() {
            return high;
        }

        /**
         * Creates a class range that is not from a parsed pattern.
         *
         * @param low   First code point of the range.
         * @param high  Last code point of the range, which cannot be less than the first.
         * @param flags Flags in effect.
         * @return the node.
         */
        public static ClassRange of(int low, int high, Set<PatternFlag> flags) {
            requireCodePoint(low, "low code point");
            requireCodePoint(high, "high code point");
            if (high < low) {
                throw new IllegalArgumentException("Illegal range: " + low + " is greater than " + high);
            }
            return new ClassRange(low, high, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitClassRange(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            ClassRange that = (ClassRange) o;
            return that.low == low
                    && that.high == high
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + low;
            result = 31 * result + high;
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A bracketed character class.
     *
     * <p>The class is the intersection (the {@code &&} operator) of one or more {@link ClassOperand}s, and each
     * operand is the union of its items. An operand can be empty, as in {@code [a&&]} or {@code [^&&a]}, and the JDK
     * treats an empty operand specially, so it is kept: an empty left operand is ignored, so {@code [&&a]} is
     * {@code [a]}, and an empty right operand intersects with the last item before the {@code &&}, so
     * {@code [a-c\d&&]} is {@code \d} and {@code [ab&&]} is {@code [ab]}.
     *
     * <p>The JDK versions disagree on the meaning of some classes, so consumers that compute the set of chars
     * must decide which behavior to follow:
     * <ul>
     * <li>Whether {@code negated} applies to the whole class (Java 9 and later) or only to the plain items of the
     * first operand (Java 8) when the class has nested classes or intersections.</li>
     * <li>For {@code [a-z&&[b]c]} Java 8 and 11 drop the nested class from the right operand, and Java 17 and
     * later keep it. This AST keeps it. In the JDK the rest of the class after the first item of a right operand
     * that is not a nested class is a class of its own, so {@code [a-z&&[b]c&&d]} is {@code [a-z&&[b][c&&d]]} in
     * Java 17 and later, and the AST has that nested intersection.</li>
     * </ul>
     *
     * <p>A bare {@code &} after the nested classes that start the right operand of an {@code &&} is a member of the
     * union that contains the whole intersection, so the intersection is represented as a nested class. For
     * example, {@code [a-z&&[^a]&]} is the union of {@code [a-z&&[^a]]} and {@code &}. The JDK keeps the single chars
     * of a class below U+0100 in one bit set that it reads when the class is complete, and it adds that bit set to
     * the union again with the next single char, usually the {@code &} (in comments mode it drops an {@code &} that
     * whitespace follows). So the parser also copies these chars of the left operand into the union there:
     * {@code [ab&&[^a]&]} is the union of {@code [ab&&[^a]]}, {@code a}, {@code b} and {@code &}. Java 8 negates the
     * items of a negated class one by one and not the class as a whole, so a negated class that has such a nested
     * intersection is not written back with the same meaning on Java 8.
     */
    public static final class CharClass extends PatternNode {
        private final boolean negated;
        private final List<ClassOperand> operands;

        CharClass(boolean negated, List<ClassOperand> operands, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.negated = negated;
            this.operands = ListUtils.copyOf(operands);
        }

        public boolean isNegated() {
            return negated;
        }

        /**
         * @return the operands of the intersection.
         */
        public List<ClassOperand> getOperands() {
            return operands;
        }

        @Override
        public List<PatternNode> getChildren() {
            // The list is already unmodifiable and that will
            // be detected by `unmodifiableList`. The call below
            // avoids the unchecked cast here from List<ClassOperand>
            // to List<PatternNode>
            return Collections.unmodifiableList(operands);
        }

        /**
         * Creates a character class that is not from a parsed pattern.
         *
         * @param negated  True if the class is negated.
         * @param operands Operands of the intersection. At least one of them must have an item.
         * @param flags    Flags in effect.
         * @return the node.
         */
        public static CharClass of(boolean negated, List<ClassOperand> operands, Set<PatternFlag> flags) {
            boolean hasItems = false;
            for (ClassOperand operand : operands) {
                hasItems = hasItems || !operand.getItems().isEmpty();
            }
            if (!hasItems) {
                throw new IllegalArgumentException("A character class needs at least one item");
            }
            return new CharClass(negated, operands, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitCharClass(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            CharClass that = (CharClass) o;
            return that.negated == negated
                    && that.operands.equals(operands)
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + Boolean.hashCode(negated);
            result = 31 * result + operands.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * An operand of the intersection in a {@link CharClass}: the union of its items. An item is a {@link Literal},
     * {@link ClassRange}, {@link PredefinedClass}, {@link Property}, or a nested {@link CharClass}.
     */
    public static final class ClassOperand extends PatternNode {
        private final List<PatternNode> items;

        ClassOperand(List<PatternNode> items, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.items = ListUtils.copyOf(items);
        }

        /**
         * @return the items of the union, which is empty for an empty operand.
         */
        public List<PatternNode> getItems() {
            return items;
        }

        @Override
        public List<PatternNode> getChildren() {
            return items;
        }

        /**
         * Creates a class operand that is not from a parsed pattern.
         *
         * @param items Items of the operand, which can be {@link Literal}, {@link ClassRange},
         *              {@link PredefinedClass}, {@link Property}, or {@link CharClass} nodes.
         * @param flags Flags in effect.
         * @return the node.
         */
        public static ClassOperand of(List<PatternNode> items, Set<PatternFlag> flags) {
            for (PatternNode item : items) {
                if (!(item instanceof Literal
                        || item instanceof ClassRange
                        || item instanceof PredefinedClass
                        || item instanceof Property
                        || item instanceof CharClass)) {
                    throw new IllegalArgumentException("Invalid character class item: " + item);
                }
            }
            return new ClassOperand(items, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitClassOperand(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            ClassOperand that = (ClassOperand) o;
            return that.items.equals(items)
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + "operand".hashCode();
            result = 31 * result + items.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A concatenation of nodes. An empty sequence matches the empty string.
     */
    public static final class Sequence extends PatternNode {
        private final List<PatternNode> elements;

        Sequence(List<PatternNode> elements, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.elements = ListUtils.copyOf(elements);
        }

        public List<PatternNode> getElements() {
            return elements;
        }

        /**
         * Creates a sequence that is not from a parsed pattern.
         *
         * @param elements Elements of the sequence. It matches the empty string when there are none.
         * @param flags    Flags in effect at the start of the sequence.
         * @return the node.
         */
        public static Sequence of(List<PatternNode> elements, Set<PatternFlag> flags) {
            return new Sequence(elements, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public List<PatternNode> getChildren() {
            return elements;
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitSequence(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Sequence that = (Sequence) o;
            return that.elements.equals(elements)
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + elements.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A choice between two or more alternatives.
     */
    public static final class Alternation extends PatternNode {
        private final List<PatternNode> alternatives;

        Alternation(List<PatternNode> alternatives, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.alternatives = ListUtils.copyOf(alternatives);
        }

        public List<PatternNode> getAlternatives() {
            return alternatives;
        }

        /**
         * Creates an alternation that is not from a parsed pattern.
         *
         * @param alternatives Alternatives, at least two.
         * @param flags        Flags in effect at the start of the alternation.
         * @return the node.
         */
        public static Alternation of(List<PatternNode> alternatives, Set<PatternFlag> flags) {
            if (alternatives.size() < 2) {
                throw new IllegalArgumentException("An alternation needs at least two alternatives");
            }
            return new Alternation(alternatives, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public List<PatternNode> getChildren() {
            return alternatives;
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitAlternation(this);
        }

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) {
                return false;
            }
            Alternation that = (Alternation) o;
            return that.alternatives.equals(alternatives)
                    && that.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + alternatives.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A parenthesized group. The flags set by a group like {@code (?i:...)} are not part of the group, they are
     * in the {@link #getFlags() flags} of the nodes in its body.
     */
    public static final class Group extends PatternNode {

        /**
         * The kinds of groups.
         */
        public enum Kind {
            CAPTURING,
            NAMED_CAPTURING,
            NON_CAPTURING,
            ATOMIC,
            LOOKAHEAD,
            NEGATIVE_LOOKAHEAD,
            LOOKBEHIND,
            NEGATIVE_LOOKBEHIND
        }

        private final Kind kind;
        private final String name;
        private final PatternNode body;

        Group(
                Kind kind,
                String name,
                PatternNode body,
                Set<PatternFlag> flags,
                int start,
                int end
        ) {
            super(start, end, flags);
            this.kind = Objects.requireNonNull(kind);
            this.name = name;
            this.body = Objects.requireNonNull(body);
        }

        public Kind getKind() {
            return kind;
        }

        /**
         * @return the name of a {@link Kind#NAMED_CAPTURING} group, or null.
         */
        public String getName() {
            return name;
        }

        public PatternNode getBody() {
            return body;
        }

        @Override
        public List<PatternNode> getChildren() {
            return Collections.singletonList(body);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitGroup(this);
        }

        @Override
        public boolean equals(Object o) {
            if (!(o instanceof Group)) {
                return false;
            }
            Group other = (Group) o;
            return other.kind == kind
                    && Objects.equals(other.name, name)
                    && other.body.equals(body)
                    && other.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + kind.hashCode();
            result = 31 * result + Objects.hashCode(name);
            result = 31 * result + body.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }

    /**
     * A quantified node.
     */
    public static final class Repeat extends PatternNode {

        /**
         * How the quantifier consumes input.
         */
        public enum Mode {
            GREEDY(""),
            LAZY("?"),
            POSSESSIVE("+");

            private final String suffix;

            Mode(String suffix) {
                this.suffix = suffix;
            }

            public String getSuffix() {
                return suffix;
            }
        }

        /**
         * The value of {@link #getMax()} when there is no upper bound.
         */
        public static final int UNBOUNDED = -1;

        private final PatternNode body;
        private final int min;
        private final int max;
        private final Mode mode;

        Repeat(PatternNode body, int min, int max, Mode mode, Set<PatternFlag> flags, int start, int end) {
            super(start, end, flags);
            this.body = Objects.requireNonNull(body);
            this.min = min;
            this.max = max;
            this.mode = Objects.requireNonNull(mode);
        }

        public PatternNode getBody() {
            return body;
        }

        public int getMin() {
            return min;
        }

        /**
         * @return the maximum number of repetitions, or {@link #UNBOUNDED}.
         */
        public int getMax() {
            return max;
        }

        public Mode getMode() {
            return mode;
        }

        /**
         * Creates a quantified node that is not from a parsed pattern.
         *
         * @param body  Quantified node.
         * @param min   Minimum number of repetitions.
         * @param max   Maximum number of repetitions, or {@link #UNBOUNDED}.
         * @param mode  How the quantifier consumes input.
         * @param flags Flags in effect.
         * @return the node.
         */
        public static Repeat of(PatternNode body, int min, int max, Mode mode, Set<PatternFlag> flags) {
            if (min < 0 || (max != UNBOUNDED && max < min)) {
                throw new IllegalArgumentException("Illegal repetition range: " + min + ", " + max);
            }
            return new Repeat(body, min, max, mode, flags, NO_OFFSET, NO_OFFSET);
        }

        @Override
        public List<PatternNode> getChildren() {
            return Collections.singletonList(body);
        }

        @Override
        public <T> T accept(Visitor<T> visitor) {
            return visitor.visitRepeat(this);
        }

        @Override
        public boolean equals(Object o) {
            if (!(o instanceof Repeat)) {
                return false;
            }
            Repeat other = (Repeat) o;
            return other.min == min
                    && other.max == max
                    && other.mode == mode
                    && other.body.equals(body)
                    && other.getFlags().equals(getFlags());
        }

        @Override
        public int hashCode() {
            int result = 31 + body.hashCode();
            result = 31 * result + min;
            result = 31 * result + max;
            result = 31 * result + mode.hashCode();
            result = 31 * result + getFlags().hashCode();
            return result;
        }
    }
}
