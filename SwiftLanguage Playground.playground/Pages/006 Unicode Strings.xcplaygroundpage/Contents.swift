/*:
# 6 — Unicode Strings

`Character` represents an extended grapheme cluster. Character counts and UTF-8 byte counts can differ.
*/

let flag: Character = "🇩🇪"
let family = "👨‍👩‍👧‍👦"

print("flag characters:", String(flag).count)
print("family characters:", family.count)
print("family UTF-8 bytes:", family.utf8.count)

var message = "Hello"
message.append("!")
message += " \(flag)"

print(message)

let command = #"swift run "swift-talk""#
print(command)

//: [Previous](@previous)
//: [Next: Optionals](@next)
