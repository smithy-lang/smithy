$version: "2"

metadata suppressions = [
    {id: "PatternRedos", namespace: "*", reason: "Tested separately"}
]

namespace smithy.example

// Portable: no events.
@pattern(#re "^[A-Za-z0-9_-]+$")
string Portable

@pattern(#re "^\p{L}[\p{L}\p{Nd}]*\x{1F600}?\A\z$")
string PortableUnicode

@pattern(#re "^[\w\-.]+$")
string EscapedDash

@pattern(#re "^(?s).+$")
string DotAll

@pattern(#re "^(?=a)a$")
string Lookahead

@pattern(#re "^(?!a)b$")
string NegativeLookahead

@pattern(#re "(?<=a)b$")
string Lookbehind

@pattern(#re "^b(?<!a)$")
string NegativeLookbehind

@pattern(#re "^(a)\1$")
string Backreference

@pattern(#re "^(?>a)$")
string AtomicGroup

@pattern(#re "^a++$")
string PossessiveQuantifier

@pattern(#re "^\Qa.b\E$")
string Quoting

@pattern(#re "^[a-z&&[^b]]$")
string ClassIntersection

@pattern(#re "^[a[b]]$")
string NestedClass

@pattern(#re "^\R$")
string LineBreak

@pattern(#re "^a\Z")
string InputEndBeforeTerminatorAnchor

@pattern(#re "\Ga")
string LastMatchAnchor

@pattern(#re "^\e$")
string EscapeEscape

@pattern(#re "^\ud83d\ude00$")
string SurrogateEscape

@pattern(#re "^(?x) a b $")
string CommentsFlag

@pattern(#re "^(?i)k$")
string CaseInsensitive

@pattern(#re "^(?iu)k$")
string CaseInsensitiveUnicode

@pattern(#re "^(?d)a$")
string UnixLinesFlag

@pattern(#re "^(?m)a$")
string MultilineFlag

@pattern(#re "^(?U)\w$")
string UnicodeCharacterClassFlag

@pattern(#re "^a.b$")
string Dot

@pattern(#re "^\d+$")
string UnicodeClass

@pattern(#re "^\s$")
string WhitespaceClass

@pattern(#re "^\v$")
string VerticalSpaceClass

@pattern(#re "^\h$")
string JavaSpaceClass

@pattern(#re "\bword\b")
string WordBoundary

@pattern(#re "^\p{Alpha}$")
string PropertyName

@pattern(#re "^\cJ$")
string ControlEscape

@pattern(#re "^\0101$")
string OctalEscape

@pattern(#re "^\012$")
string ShortOctalEscape

@pattern(#re "^[\x{D800}-\x{DBFF}]$")
string SurrogateCodePoint

@pattern(#re "^[\w-.]+$")
string DashAfterClass

@pattern(#re "^a{1,1001}$")
string LargeCount

@pattern(#re "^a{2}{3}$")
string QuantifiedEmpty

@pattern(#re "^[\w.-]{1,900}$")
string TooBigForRust

@pattern(#re "^(?=a)(?=a)\d\d.$")
string ReportedOnce

@pattern(#re "^[^\000-\037]+$")
string OctalEscapeInRange

@pattern(#re "^(?U)a$")
string UnicodeCharacterClassFlagAlone

@pattern(#re "^(?:a{500}){3}$")
string LargeNestedCount

@pattern(#re "^(?:a{500}){2}(?:b{10})+$")
string NestedCountsBelowTheLimit

@pattern(#re "^\p{Cn}$")
string UnassignedCategory

@pattern(#re "^\p{Cs}$")
string SurrogateCategory

@pattern(#re "^\P{C}+$")
string OtherCategory

@pattern(#re "^a\<b$")
string AngleBracketEscape

@pattern(#re "^[a~~b]$")
string ClassSymmetricDifference

@pattern(#re "^[[:alpha:]]$")
string PosixClass

@pattern(#re "^\uD800$")
string LoneSurrogateEscape

@pattern(#re "^\p{L}{1,300}$")
string TooBigWithAProperty

@pattern(#re "^\p{L}{1,150}$")
string BigButNotTooBig

@pattern(#re "^[a-z--c]$")
string ClassDifference

@pattern(#re "^[%--]$")
string ClassDifferenceAtTheEnd

@pattern(#re "^[--][^---]$")
string OnlyDashes

// Same pattern as Lookahead, so its result comes from the cache.
@pattern(#re "^(?=a)a$")
string SamePattern

@pattern(#re "^\N{LATIN SMALL LETTER A}\X\b{g}$")
string Java9Syntax

@pattern(#re "^\Q\X\E$")
string QuotedJava9Syntax

@pattern(#re "^(?i-d)a$")
string UnixLinesFlagOff

@pattern(#re "^a(?d)$")
string UnixLinesFlagAtTheEnd

@pattern(#re "^(?-u)a(?-x)$")
string UnicodeCaseAndCommentsFlagsOff

@pattern(#re "^\Q(?x)(?u)[~~]\E$")
string QuotedFlags

@pattern(#re "^(?x)a # (?u) [~~]")
string FlagsInAComment

@pattern(#re "^[]~~a]$")
string LeadingBracketThenTildes

@pattern(#re "^[][:alpha:]]$")
string LeadingBracketThenPosixClass

@pattern(#re "^[](?x)]$")
string LeadingBracketThenFlags

@pattern(#re "^[a[b](?x)]$")
string NestedClassThenFlags

@pattern(#re "^[a\é]\😀$")
string NonAsciiEscape

// The regex crate compiles \w up to {1,209}.
@pattern(#re "^\w{1,200}$")
string WordClassBelowTheRustLimit

// Java reads \047 and 7, like RE2.
@pattern(#re "^\0477$")
string OctalEscapeWithTwoDigits

@pattern(#re "^(?iu:a)(?i:k)$")
string CaseInsensitiveAfterUnicodeCase
