/*:
# 3 — Structs and Value Semantics

A struct groups stored properties. Assigning this `User` creates an independent value.
*/

struct User {
    var name: String
}

var original = User(name: "Ada")
var copy = original
copy.name = "Grace"

print(original.name)
print(copy.name)

//: [Previous](@previous)
//: [Next: Arrays and Copy-on-Write](@next)
