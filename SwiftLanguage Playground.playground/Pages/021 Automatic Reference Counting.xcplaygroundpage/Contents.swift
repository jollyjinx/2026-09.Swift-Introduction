//: [Previous](@previous)

/*:
# 21 — ARC manages object lifetimes

- Strong references keep class instances alive.
- `weak` breaks ownership cycles and becomes `nil` automatically.
- `deinit` exposes the end of an object’s lifetime.
*/

final class Owner {
    let name: String
    var device: Device?

    init(name: String) {
        self.name = name
        print("created owner", name)
    }

    deinit {
        print("released owner", name)
    }
}

final class Device {
    let name: String
    weak var owner: Owner?

    init(name: String) {
        self.name = name
        print("created device", name)
    }

    deinit {
        print("released device", name)
    }
}

do {
    let owner = Owner(name: "Ada")
    let device = Device(name: "scanner")
    owner.device = device
    device.owner = owner
    print(device.owner?.name as Any)
}

// Both instances are released when the scope ends.

//: [Next: Ownership and memory safety](@next)
