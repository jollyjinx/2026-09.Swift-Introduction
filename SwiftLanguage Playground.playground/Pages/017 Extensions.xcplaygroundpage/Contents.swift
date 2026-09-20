//: [Previous](@previous)

import Foundation

/*:
# 17 — Extensions add focused capabilities

- Add methods and computed properties without subclassing.
- Organize conformances separately from core data.
- Existing types can gain application-specific behavior.
*/

struct User {
    let name: String
    let email: String?
}

extension User {
    var displayName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func greeting() -> String {
        if let email {
            return "Hello, \(displayName) <\(email)>."
        }

        return "Hello, \(displayName)."
    }
}

extension Collection {
    var isNotEmpty: Bool { !isEmpty }
}

let user = User(name: " Ada ", email: "ada@example.com")
print(user.greeting())
print([user].isNotEmpty)

//: [Next: Protocols](@next)
