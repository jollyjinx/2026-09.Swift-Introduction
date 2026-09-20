/*:
# 8 — Guard

`guard` exits early when a condition fails. `guard let` unwraps an optional for the remaining scope.
*/

func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }
    return "Hello, \(user.name) <\(email)>."
}

let ada = User(name: "Ada", email: "ada@example.com")
let grace = User(name: "Grace", email: nil)

print(greeting(for: ada))
print(greeting(for: grace))

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

//: [Previous](@previous)
//: [Next: Dictionaries](@next)
