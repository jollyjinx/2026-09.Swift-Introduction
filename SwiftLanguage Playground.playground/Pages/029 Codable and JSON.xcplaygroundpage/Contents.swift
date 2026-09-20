//: [Previous](@previous)

import Foundation

/*:
# 29 — `Codable` + `JSONEncoder` = JSON

- `Codable` describes how values are encoded and decoded.
- The encoder chooses the wire format; `Codable` itself is format-neutral.
- The compiler synthesizes the implementation for stored Codable properties.
*/

struct User: Codable, Equatable, Sendable {
    let id: Int
    let name: String
    let email: String?
}

let original = User(id: 1, name: "Ada", email: "ada@example.com")

do {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    let jsonData = try encoder.encode(original)
    print(String(decoding: jsonData, as: UTF8.self))

    let decoded = try JSONDecoder().decode(User.self, from: jsonData)
    print("round trip:", decoded == original)
} catch {
    print("coding failed:", error)
}

//: [Next: Result builders](@next)
