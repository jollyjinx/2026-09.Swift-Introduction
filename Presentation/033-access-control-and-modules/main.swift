/*
# 33 — Access Control and Modules

`public` exposes declarations outside the module. Declarations default to `internal`.
`Equatable` supplies value comparison for tests.

The declarations below live in `Sources/TalkKit/User.swift`.
This executable imports and uses that separate module.
*/

import TalkKit

let ada = User(name: "Ada", email: nil)
let copy = ada
print(ada == copy)
print(greeting(for: ada))

/*
## Library Declarations

public struct User: Codable, Equatable, Sendable {
    public let name: String
    public let email: String?

    public init(name: String, email: String?) {
        self.name = name
        self.email = email
    }
}

public func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }

    return "Hello, \(user.name) <\(email)>."
}
*/
