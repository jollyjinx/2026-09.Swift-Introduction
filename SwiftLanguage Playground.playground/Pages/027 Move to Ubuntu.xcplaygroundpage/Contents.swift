//: [Previous](@previous)

import Foundation

/*:
# 27 — Same language, normal project

- The model does not change when the tool changes.
- Swift Package Manager defines libraries, executables, tests, and dependencies.
- Switch screens: open this repository in VS Code on Ubuntu.

Run there:

    swift build
    swift test
    swift run swift-talk

Then compare Linux binaries:

    ./scripts/compare-linux-binaries.sh
*/

struct User: Codable, Sendable {
    let name: String
    let email: String?
}

let user = User(name: "Ada", email: "ada@example.com")

do {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    let data = try encoder.encode(user)
    print(String(decoding: data, as: UTF8.self))

    let decoded = try JSONDecoder().decode(User.self, from: data)
    print("decoded:", decoded.name)
} catch {
    print("encoding failed:", error)
}

//: [Start again](@first)
