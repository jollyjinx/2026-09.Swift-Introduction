//: [Previous](@previous)

/*:
# 7 — Progressive disclosure

- Start concrete; generalize when the problem asks for it.
- Protocols describe capabilities.
- Extensions add conformance without changing the original design.
*/

protocol Named {
    var name: String { get }
}

struct User {
    let name: String
}

struct Device {
    let name: String
}

extension User: Named {}
extension Device: Named {}

func names<Values: Sequence>(of values: Values) -> [String]
where Values.Element: Named {
    values.map(\.name)
}

let users = [User(name: "Ada"), User(name: "Grace")]
let devices = [Device(name: "scanner"), Device(name: "inverter")]

print(names(of: users))
print(names(of: devices))

func total(_ values: [Int]) -> Int {
    values.reduce(0, +)
}

func total<Value: AdditiveArithmetic>(_ values: [Value]) -> Value {
    values.reduce(.zero, +)
}

print(total([1, 2, 3]))
print(total([1.5, 2.5, 3.5]))

//: [Next: Ownership](@next)
