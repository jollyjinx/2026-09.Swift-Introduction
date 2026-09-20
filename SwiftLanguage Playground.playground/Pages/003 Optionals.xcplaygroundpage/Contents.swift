//: [Previous](@previous)

/*:
# 3 — Absence is part of the type

- `String` always contains a value.
- `String?` contains either a value or `nil`.
- Unwrap deliberately with `if let`, `guard`, or `??`.
*/

let fullName = "Ada Lovelace"
let nickname: String? = nil

if let nickname {
    print("Nickname:", nickname)
} else {
    print("No nickname")
}

let displayName = nickname ?? fullName
print(displayName)

func greeting(for name: String?) -> String {
    guard let name else {
        return "Hello, stranger."
    }

    return "Hello, \(name)."
}

print(greeting(for: "Grace"))

// The compiler rejects implicit use of a missing value:
// print(nickname.uppercased())

//: [Next: Operators and ranges](@next)
