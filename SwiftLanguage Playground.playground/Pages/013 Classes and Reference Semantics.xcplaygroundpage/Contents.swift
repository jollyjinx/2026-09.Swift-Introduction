/*:
# 13 — Classes and Reference Semantics

Class assignment shares an instance. `===` compares identity. A `let` reference can still refer to mutable state.
*/

final class UserStore {
    private var users: [User]

    init(seed: [User]) {
        users = seed
    }

    func add(_ user: User) {
        users.append(user)
    }

    func allUsers() -> [User] {
        return users
    }
}

let store = UserStore(seed: [User(name: "Ada", email: nil)])
let sameStore = store
sameStore.add(User(name: "Grace", email: nil))

print(store.allUsers().count)
print(store === sameStore)

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

//: [Previous](@previous)
//: [Next: ARC and Weak References](@next)
