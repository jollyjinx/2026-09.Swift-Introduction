/*:
# 9 — Dictionaries

A dictionary maps keys to values. A missing key returns `nil`, so lookup produces an optional.
*/

let ada = User(name: "Ada", email: "ada@example.com")
let usersByName = ["Ada": ada]

for name in ["Ada", "Margaret"] {
    let found = usersByName[name]
    if let user = found {
        print(greeting(for: user))
    } else {
        print("User not found")
    }
}

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }
    return "Hello, \(user.name) <\(email)>."
}

//: [Previous](@previous)
//: [Next: Enums and Error](@next)
