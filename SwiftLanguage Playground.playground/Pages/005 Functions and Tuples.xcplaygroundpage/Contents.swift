/*:
# 5 — Functions and Tuples

Functions declare parameter and return types. Argument labels make call sites readable.
*/

func greeting(for user: User) -> String {
    return "Hello, \(user.name)."
}

let users = [User(name: "Ada"), User(name: "Grace")]
for user in users {
    print(greeting(for: user))
}

/*:
## Supporting Declarations
*/

struct User {
    var name: String
}

/*:
## Tuple Return Values

Tuples group values without declaring a new type. Elements can be named or destructured.
*/

let server: (host: String, port: Int) = ("127.0.0.1", 8080)
print("http://\(server.host):\(server.port)")

let (host, port) = server
print(host, port)

func divide(_ value: Int, by divisor: Int) -> (quotient: Int, remainder: Int) {
    (value / divisor, value % divisor)
}

let result = divide(17, by: 5)
print("\(result.quotient), remainder \(result.remainder)")

//: [Previous](@previous)
//: [Next: Unicode Strings](@next)
