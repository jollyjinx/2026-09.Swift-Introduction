//: [Previous](@previous)

/*:
# 3 — Structs, functions, and optionals

- Structs are value types.
- `String?` makes absence part of the type.
- Argument labels make call sites read naturally.
*/

struct User: Codable, Sendable {
    let name: String
    let email: String?
}

func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }

    return "Hello, \(user.name) <\(email)>."
}

let users = [
    1: User(name: "Ada", email: "ada@example.com"),
    2: User(name: "Grace", email: nil),
]

let selectedUser = users[2] // User?

if let selectedUser {
    print(greeting(for: selectedUser))
}

//: [Next: Value semantics](@next)
