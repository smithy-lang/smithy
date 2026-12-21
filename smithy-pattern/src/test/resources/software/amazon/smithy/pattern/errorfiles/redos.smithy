$version: "2"

metadata suppressions = [
    {id: "PatternPortability", namespace: "*", reason: "Tested separately"}
]

namespace smithy.example

@pattern(#re "^(a+)+$")
string NestedQuantifiers

@pattern(#re "^(\w|\d)*$")
string OverlappingAlternatives

@pattern(#re "^(\w+\s?)*$")
string OptionalSeparator

@pattern(#re "^a*a*$")
string AdjacentLoops

@pattern(#re "\s+$")
string UnanchoredStart

@pattern(#re "^(a)\1$")
string Backreference

@pattern(#re "^(?=(a|a)*$)b$")
string AmbiguousLookahead

@pattern(#re "^[a-z]+(?:-[a-z]+)*$")
string Segments

@pattern(#re "^(?=.*[a-z])(?=.*\d).{8,}$")
string Password

@pattern(#re "^[a-z0-9]{1,64}$")
string Bounded

@pattern(#re "^(AWS\/)?(?=.{1,64}$)[A-Za-z0-9]+(?:[._-][A-Za-z0-9]+)*$")
string Name

@pattern(#re "^(?:[a-z]{1,10}){1,10}$")
string NestedCounts

@pattern(#re "^(?:[a-z]{1,5}){1,5}$")
string SmallNestedCounts

@pattern(#re "^(a+)+\1$")
string AmbiguousWithBackreference

@pattern(#re "^(?>(a+)+)b$")
string SafeAtomicGroup

@pattern(#re "^(?>(a+)+$)")
string UnsafeAtomicGroup

@pattern(#re "^(a|a)*$")
@length(max: 10)
string ShortExponential

@pattern(#re "^(a|a)*$")
@length(max: 100)
string LongExponential

structure Container {
    @pattern(#re "^[a-z]*[a-z]*$")
    shortQuadratic: ShortString
}

@length(max: 50)
string ShortString

structure Lengths {
    // The member's own length trait replaces the one of its target.
    @pattern(#re "^[a-z]*[a-z]*$")
    @length(max: 100000)
    wideMember: ShortString

    @pattern(#re "^[a-z]*[a-z]*$")
    @length(min: 1)
    minOnlyMember: ShortString

    @length(max: 100000)
    wideUse: ShortQuadratic
}

// A member that uses this pattern allows longer strings.
@pattern(#re "^\s*\s*$")
@length(max: 50)
string ShortQuadratic

// The body of the lookahead scans to the end, and it runs at each iteration.
@pattern(#re "^(?:(?!.*--)[a-z-])*$")
string TemperedToken

// The body of the lookahead runs at each start position.
@pattern(#re "(?=.*[0-9])[a-z0-9]{8,64}$")
string UnanchoredLookahead

// The lookahead keeps the iterations apart, so only one fits, and Java is linear. The earlier iterations of the loop,
// analyzed without the lookahead, made it exponential.
@pattern(#re "^(?:\w+(?=,))*")
string LookaheadInLoop

// Java is quadratic, and it was reported as exponential.
@pattern(#re "(?:[a-z]+(?=\d))+")
string LookaheadInUnanchoredLoop

// The lookahead is only reached at the start.
@pattern(#re "^(?!\s*$).+|x$")
string AnchoredLookahead

// \X is Java 9 syntax, which the parser does not accept.
@pattern(#re "^\X+$")
string Java9Syntax
