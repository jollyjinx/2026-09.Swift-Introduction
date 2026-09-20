//: [Previous](@previous)

/*:
# 15 — Optional chaining follows uncertain paths

- Every `?.` stops cleanly when it encounters `nil`.
- The complete expression remains optional.
- A default value can be supplied once, at the end.
*/

struct Address {
    let city: String
}

struct Profile {
    let address: Address?
}

struct User {
    let name: String
    let profile: Profile?
}

let users = [
    User(name: "Ada", profile: Profile(address: Address(city: "London"))),
    User(name: "Grace", profile: nil),
]

for user in users {
    let city = user.profile?.address?.city ?? "unknown"
    print(user.name, "—", city)
}

//: [Next: Error handling](@next)
