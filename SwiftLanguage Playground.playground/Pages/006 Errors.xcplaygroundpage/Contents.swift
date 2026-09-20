//: [Previous](@previous)

/*:
# 6 — Failure is part of the API

- `throws` is visible at the declaration and call site.
- Typed errors can carry useful context.
- Pattern matching makes recovery precise.
*/

enum ValidationError: Error {
    case emptyName
    case malformedEmail(String)
}

func validatedUser(name: String, email: String) throws -> String {
    guard !name.isEmpty else {
        throw ValidationError.emptyName
    }

    guard email.contains("@") else {
        throw ValidationError.malformedEmail(email)
    }

    return "\(name) <\(email)>"
}

do {
    let user = try validatedUser(name: "Ada", email: "ada.example.com")
    print(user)
} catch ValidationError.emptyName {
    print("The name is required.")
} catch ValidationError.malformedEmail(let email) {
    print("Not an email:", email)
} catch {
    print("Unexpected error:", error)
}

//: [Next: Protocols and generics](@next)
