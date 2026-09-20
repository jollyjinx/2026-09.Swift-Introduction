/*:
# 4 — Arrays and Copy-on-Write

Arrays have value semantics. Mutating the copy leaves the original array unchanged.
Storage can be shared until mutation requires a separate buffer.
*/

let ada = User(name: "Ada")
let grace = User(name: "Grace")

let users = [ada]
var otherUsers = users
otherUsers.append(grace)

print(users.count)
print(otherUsers.count)

/*:
## Supporting Declarations
*/

struct User {
    var name: String
}

//: [Previous](@previous)
//: [Next: Functions and Tuples](@next)
