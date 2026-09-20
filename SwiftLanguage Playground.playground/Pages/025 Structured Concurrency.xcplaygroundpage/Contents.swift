/*:
# 25 — Structured Concurrency

`async let` starts child tasks. Await their results before returning from the enclosing scope.
*/

func fetchUser(named name: String) async throws -> User {
    try await Task.sleep(for: .milliseconds(50))
    return User(name: name, email: nil)
}

func demo() async throws {
    async let ada = fetchUser(named: "Ada")
    async let grace = fetchUser(named: "Grace")
    let users = try await [ada, grace]
    for user in users {
        print(user.name)
    }
}

runDemo(demo)

/*:
## Supporting Declarations
*/

struct User: Sendable {
    let name: String
    let email: String?
}

//: [Previous](@previous)
//: [Next: Actor Reentrancy](@next)
