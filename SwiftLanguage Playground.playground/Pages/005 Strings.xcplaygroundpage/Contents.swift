//: [Previous](@previous)

/*:
# 5 — Strings are Unicode-correct values

- A `Character` is an extended grapheme cluster.
- Strings are collections, but not byte arrays.
- Mutation preserves value semantics.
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

//: [Next: Collections](@next)
