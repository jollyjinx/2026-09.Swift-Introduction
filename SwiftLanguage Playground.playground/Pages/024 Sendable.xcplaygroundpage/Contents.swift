/*:
# 24 — Sendable

`Sendable` declares that a value can safely cross isolation boundaries. The compiler checks the stored properties.
This internal value type can also infer sendability.
*/

struct User {
    let name: String
    let email: String?
}

extension User: Sendable {}

func demo() async {
    let store = UserStore(seed: [User(name: "Ada", email: nil)])
    await store.add(User(name: "Grace", email: nil))
    let users = await store.allUsers()
    for user in users {
        print(user.name)
    }
}

// Prepared playground runner in this page’s Sources folder.
runDemo(demo)

/*:
## Supporting Declarations
*/

actor UserStore {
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

//: [Previous](@previous)
//: [Next: Structured Concurrency](@next)
