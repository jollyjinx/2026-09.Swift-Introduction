/*:
# 21 — Codable and JSON

`Codable` combines encoding and decoding. `JSONEncoder` chooses JSON as the format; `JSONDecoder` reconstructs the model.
*/

import Foundation

extension User: Codable {}

let ada = User(name: "Ada", email: "ada@example.com")

do {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try encoder.encode(ada)
    print(String(decoding: data, as: UTF8.self))

    let decoded = try JSONDecoder().decode(User.self, from: data)
    print(greeting(for: decoded))
} catch {
    print("Encoding or decoding failed:", error)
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

//: [Previous](@previous)
//: [Next: Async and Await](@next)
