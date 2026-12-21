$version: "2"

namespace smithy.example

@pattern(#re "^(?!-)[a-zA-Z0-9-]{2,32}$")
string Name

@pattern(#re "^(?!-)[a-zA-Z0-9-]{2,32}$")
string OtherName

@pattern(#re "^[0-9]+(?![\s\S])")
string Digits

@pattern(#re "^[a-z]+$")
string NoLookarounds

@pattern(#re "^(?!.*(.).*\1)[dgimsuy]+$")
string Backreference

structure Container {
    @pattern(#re "(?<=a)b")
    member: String

    plain: Name
}

@pattern(#re "^(?!.*(.).*\1)[dgimsuy]+$")
string OtherBackreference

@mixin
structure WithName {
    @pattern(#re "^(?!-)[a-z-]{2,8}$")
    name: String
}

structure UsesMixin with [WithName] {}

string Applied

apply Applied @pattern(#re "(?<=a)b")

@pattern(#re "^(?=.{1,64}$)[a-z]+$")
string LengthOnly

@length(max: 10)
@pattern(#re "^(?=.{1,64}$)[a-z]+$")
string LengthAndTrait

@length(min: 100)
@pattern(#re "^(?=.{1,64}$)[a-z]+$")
string LengthConflict

@length(max: 20)
string ShortString

structure WithLength {
    @pattern(#re "^(?=.{0,64}$)[a-z]*$")
    member: ShortString
}

@pattern(#re "^(?=.{1,64}$)[a-z]+$")
string LengthOnTarget

@pattern(#re "^(?=.{1,64}$)[a-y]+$")
string LengthOnBlockedTarget

structure MembersWithLength {
    @length(max: 100)
    longer: LengthOnTarget

    @length(min: 5)
    shorter: LengthOnTarget

    @length(min: 100)
    conflict: LengthOnBlockedTarget
}

@pattern(#re "^(?=.*$)[a-z]+$")
string NoLengthLimit

structure MembersWithPattern {
    // Their own pattern replaces the one of the target, so the limit moved to the target must not reach them.
    @pattern(#re "^[a-z]+$")
    noLength: LengthOnTarget

    @pattern(#re "^[a-z]+$")
    targetLength: LengthAndTrait

    @pattern(#re "^(?=.{0,4}$)[a-z]*$")
    ownLimit: LengthOnTarget

    @pattern(#re "^[a-z]+$")
    @length(max: 100)
    ownLength: LengthOnTarget
}
