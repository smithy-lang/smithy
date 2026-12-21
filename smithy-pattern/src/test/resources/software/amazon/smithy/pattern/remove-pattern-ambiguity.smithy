$version: "2"

namespace smithy.example

@pattern(#re "^arn:aws[-a-z]*:aps:[-a-z0-9]+:[0-9]{12}:anomalydetector/ws-.+/ad-.+$")
string Arn

@pattern(#re "^arn:aws[-a-z]*:aps:[-a-z0-9]+:[0-9]{12}:anomalydetector/ws-.+/ad-.+$")
string OtherArn

@pattern(#re "^[a-z]+$")
string NotAmbiguous

@pattern(#re "^(a+)+$")
string Exponential

@pattern(#re "^(a+)+\1$")
string Backreference
