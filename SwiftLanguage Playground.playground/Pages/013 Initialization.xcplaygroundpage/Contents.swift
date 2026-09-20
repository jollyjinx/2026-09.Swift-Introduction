//: [Previous](@previous)

import Foundation

/*:
# 13 — Initialization establishes invariants

- Every stored property has a value before use.
- Initializers can normalize input.
- Failable initializers reject invalid values with `nil`.
*/

struct User {
    let name: String
    let email: String?
    var loginCount = 0

    init?(name: String, email: String? = nil) {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedName.isEmpty else {
            return nil
        }

        self.name = normalizedName
        self.email = email
    }
}

let ada = User(name: "  Ada  ", email: "ada@example.com")
let invalid = User(name: "   ")

print(ada?.name as Any)
print(invalid as Any)

// `User(...)` is optional because `init?` can fail.

//: [Next: Class initialization](@next)
