/*:
# 14 — ARC and Weak References

Strong references keep instances alive. `weak` avoids a strong ownership cycle and becomes `nil` when the instance is released. `deinit` runs at the end of the instance’s lifetime.
*/

final class UserSession {
    let name: String
    var view: UserView?

    init(name: String) {
        self.name = name
        print("created session", name)
    }

    deinit {
        print("released session", name)
    }
}

final class UserView {
    let name: String
    weak var session: UserSession?

    init(name: String) {
        self.name = name
        print("created view", name)
    }

    deinit {
        print("released view", name)
    }
}

do {
    let session = UserSession(name: "Ada")
    let view = UserView(name: "profile")
    session.view = view
    view.session = session
    print(view.session?.name as Any)
}

// Both instances are released when the scope ends.

//: [Previous](@previous)
//: [Next: Protocols](@next)
