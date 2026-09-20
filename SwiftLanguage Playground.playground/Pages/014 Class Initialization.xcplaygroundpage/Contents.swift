//: [Previous](@previous)

/*:
# 14 — Class initialization happens in phases

- Initialize subclass state before delegating upward.
- A designated initializer establishes the complete object.
- A convenience initializer delegates sideways.
*/

class Account {
    let identifier: Int

    init(identifier: Int) {
        self.identifier = identifier
    }

    func summary() -> String {
        "account #\(identifier)"
    }
}

final class Administrator: Account {
    let permissions: Set<String>

    init(identifier: Int, permissions: Set<String>) {
        self.permissions = permissions // Subclass state first.
        super.init(identifier: identifier)
    }

    override convenience init(identifier: Int) {
        self.init(identifier: identifier, permissions: ["read"])
    }

    override func summary() -> String {
        "\(super.summary()), permissions: \(permissions.sorted())"
    }
}

let administrator = Administrator(identifier: 42)
print(administrator.summary())

//: [Next: Optional chaining](@next)
