/*:
# 32 — Request and Response Models

The client submits `CreateUserRequest`. The server assigns an ID and returns `UserRecord`. `User` remains the plain model.
*/

struct UserRecord {
    let id: Int
    let name: String
    let email: String?
}

let request = CreateUserRequest(name: "Margaret", email: nil)
let record = UserRecord(id: 1, name: request.name, email: request.email)

print(record.id, record.name)

/*:
## Supporting Declarations
*/

struct CreateUserRequest {
    let name: String
    let email: String?
}

//: [Previous](@previous)
//: [Next: Access Control and Modules](@next)
