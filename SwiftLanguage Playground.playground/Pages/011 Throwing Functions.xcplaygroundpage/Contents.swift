/*:
# 11 — Throwing Functions

`throws` marks a function that can fail. `throw` reports an error. `try` marks the call.

This validation helper is a teaching example; the HTTP service does not use it.
*/

func makeUser(name: String, email: String?) throws -> User {
    guard !name.isEmpty else {
        throw UserInputError.emptyName
    }
    return User(name: name, email: email)
}

let user = try makeUser(name: "Ada", email: nil)
print(user.name)

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

enum UserInputError: Error {
    case emptyName
}

//: [Previous](@previous)
//: [Next: Error Handling](@next)
