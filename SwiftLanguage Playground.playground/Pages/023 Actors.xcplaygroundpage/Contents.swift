/*:
# 23 — Actors

An actor isolates mutable state. Calls from outside its isolation require `await`.
These store methods complete their changes without suspending internally.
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

func demo() async {
    let store = UserStore(seed: [User(name: "Ada", email: nil)])
    await store.add(User(name: "Grace", email: nil))
    let users = await store.allUsers()
    print(users.count)

    // Replace the awaited lookup above with this to see the diagnostic:
    // let users = store.allUsers()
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

//: [Previous](@previous)
//: [Next: Sendable](@next)
