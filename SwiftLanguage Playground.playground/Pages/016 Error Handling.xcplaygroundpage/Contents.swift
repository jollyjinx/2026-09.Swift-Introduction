//: [Previous](@previous)

/*:
# 16 — Failure is part of the API

- `throws` is visible at declaration and call sites.
- Error values carry useful context.
- `defer` runs cleanup on every exit path.
*/

enum ValidationError: Error {
    case emptyName
    case malformedEmail(String)
}

func validatedUser(name: String, email: String) throws -> String {
    print("begin validation")
    defer { print("end validation") }

    guard !name.isEmpty else {
        throw ValidationError.emptyName
    }

    guard email.contains("@") else {
        throw ValidationError.malformedEmail(email)
    }

    return "\(name) <\(email)>"
}

do {
    print(try validatedUser(name: "Ada", email: "ada.example.com"))
} catch ValidationError.emptyName {
    print("The name is required.")
} catch ValidationError.malformedEmail(let email) {
    print("Not an email:", email)
} catch {
    print("Unexpected error:", error)
}

//: [Next: Extensions](@next)
