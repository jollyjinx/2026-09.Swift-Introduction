/*:
# 15 — Protocols

A protocol declares requirements. `Named` requires a readable `name` property; `User` already provides it.
*/

protocol Named {
    var name: String { get }
}

extension User: Named {}

let ada = User(name: "Ada", email: nil)
print(ada.name)

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

//: [Previous](@previous)
//: [Next: Extensions and Protocol Conformance](@next)
