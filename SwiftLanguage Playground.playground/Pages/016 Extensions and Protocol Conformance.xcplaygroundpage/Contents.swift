/*:
# 16 — Extensions and Protocol Conformance

An extension adds protocol conformance to an existing type. Both `User` and `CreateUserRequest` satisfy `Named`.
*/

struct CreateUserRequest {
    let name: String
    let email: String?
}

extension CreateUserRequest: Named {}

let request = CreateUserRequest(name: "Margaret", email: nil)
print(request.name)

/*:
## Supporting Declarations
*/

protocol Named {
    var name: String { get }
}

extension User: Named {}

struct User {
    let name: String
    let email: String?
}

//: [Previous](@previous)
//: [Next: Generics](@next)
