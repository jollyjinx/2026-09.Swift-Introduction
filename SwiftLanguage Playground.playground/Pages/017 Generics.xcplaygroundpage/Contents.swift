/*:
# 17 — Generics

A generic function works with different concrete types. `Value: Named` requires each type to provide `name`.
*/

func label<Value: Named>(for value: Value) -> String {
    return value.name
}

let ada = User(name: "Ada", email: nil)
let request = CreateUserRequest(name: "Margaret", email: nil)

print(label(for: ada))
print(label(for: request))

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

struct CreateUserRequest {
    let name: String
    let email: String?
}

protocol Named {
    var name: String { get }
}

extension User: Named {}

extension CreateUserRequest: Named {}

//: [Previous](@previous)
//: [Next: Collection Extensions](@next)
