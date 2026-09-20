/*:
# 7 — Optionals

`String?` contains a string or `nil`. `if let` unwraps a present value.
*/

struct User {
    let name: String
    let email: String?
}

let ada = User(name: "Ada", email: "ada@example.com")
let grace = User(name: "Grace", email: nil)

for user in [ada, grace] {
    if let email = user.email {
        print(email)
    } else {
        print("No email address")
    }
}

//: [Previous](@previous)
//: [Next: Guard](@next)
