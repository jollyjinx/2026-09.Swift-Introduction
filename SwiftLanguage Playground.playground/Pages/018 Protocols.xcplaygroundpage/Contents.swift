//: [Previous](@previous)

/*:
# 18 — Protocols describe capabilities

- Conformance is checked at compile time.
- Protocol extensions can provide shared behavior.
- `some` preserves a concrete type; `any` stores mixed conformers.
*/

protocol SummaryProviding {
    var summary: String { get }
}

extension SummaryProviding {
    func printSummary() {
        print(summary)
    }
}

struct User: SummaryProviding {
    let name: String
    var summary: String { "user: \(name)" }
}

struct Device: SummaryProviding {
    let serialNumber: String
    var summary: String { "device: \(serialNumber)" }
}

func inspect(_ value: some SummaryProviding) {
    value.printSummary()
}

inspect(User(name: "Ada"))

let mixedValues: [any SummaryProviding] = [
    User(name: "Grace"),
    Device(serialNumber: "scanner-01"),
]

for value in mixedValues {
    print(value.summary)
}

//: [Next: Generics](@next)
