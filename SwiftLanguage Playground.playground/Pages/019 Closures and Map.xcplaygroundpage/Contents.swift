/*:
# 19 — Closures and Map

A closure is an inline function value. `map` applies it to each element and returns the results.
*/

let ada = User(name: "Ada", email: "ada@example.com")
let grace = User(name: "Grace", email: nil)

let greetings = [ada, grace].map { user in
    greeting(for: user)
}

for text in greetings {
    print(text)
}

// After naming the parameter, try the shorthand:
// let greetings = [ada, grace].map { greeting(for: $0) }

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
//: [Next: Borrowing and Inout](@next)
