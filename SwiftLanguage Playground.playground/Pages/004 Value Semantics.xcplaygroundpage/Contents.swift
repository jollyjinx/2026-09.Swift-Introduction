//: [Previous](@previous)

/*:
# 4 — Value semantics and copy-on-write

- Arrays, dictionaries, and strings are values.
- Mutation of a copy does not mutate the original.
- Copy-on-write avoids eager storage copies.
*/

var original = ["modbus", "mqtt"]
var copy = original
copy.append("swift")

print("original:", original)
print("copy:    ", copy)

var ports = ["http": 80, "https": 443]
var customPorts = ports
customPorts["http"] = 8080

print("ports:       ", ports)
print("customPorts: ", customPorts)

// Classes are different: assignment shares identity.
final class Box {
    var value: Int

    init(_ value: Int) {
        self.value = value
    }
}

let firstBox = Box(1)
let sameBox = firstBox
sameBox.value = 2

print("shared class instance:", firstBox.value)

//: [Next: Enums and safety](@next)
