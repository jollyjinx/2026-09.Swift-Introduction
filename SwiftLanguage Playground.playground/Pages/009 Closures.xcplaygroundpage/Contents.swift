//: [Previous](@previous)

import Foundation

/*:
# 9 — Closures are functions as values

- Capture behavior next to the operation that uses it.
- Type inference shortens common collection transformations.
- Trailing-closure syntax keeps pipelines readable.
*/

struct User {
    let name: String
    let isActive: Bool
}

let users = [
    User(name: "Grace", isActive: true),
    User(name: "Ada", isActive: true),
    User(name: "Barbara", isActive: false),
]

let activeNames = users
    .filter { $0.isActive }
    .map(\.name)
    .sorted { $0.localizedStandardCompare($1) == .orderedAscending }

print(activeNames)

let formatter: (User) -> String = { user in
    "user=\(user.name)"
}

print(users.map(formatter))

//: [Next: Enumerations](@next)
