/*:
# 12 — Error Handling

`do` groups throwing operations. `catch` handles errors from that group.
*/

do {
    let user = try makeUser(name: "", email: nil)
    print(greeting(for: user))
} catch {
    print("Could not create user:", error)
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

enum UserInputError: Error {
    case emptyName
}

func makeUser(name: String, email: String?) throws -> User {
    guard !name.isEmpty else {
        throw UserInputError.emptyName
    }
    return User(name: name, email: email)
}

//: [Previous](@previous)
//: [Next: Classes and Reference Semantics](@next)
