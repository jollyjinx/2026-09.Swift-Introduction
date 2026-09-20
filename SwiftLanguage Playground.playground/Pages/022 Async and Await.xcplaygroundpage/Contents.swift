/*:
# 22 — Async and Await

`async` allows a function to suspend. `await` marks a possible suspension point.
The delay simulates I/O; suspension does not require creating a new thread.
*/

func fetchUser() async throws -> User {
    try await Task.sleep(for: .milliseconds(50))
    return User(name: "Ada", email: nil)
}

func demo() async throws {
    print("Request started")
    let user = try await fetchUser()
    print(greeting(for: user))
}

// Prepared playground runner in this page’s Sources folder.
runDemo(demo)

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
//: [Next: Actors](@next)
