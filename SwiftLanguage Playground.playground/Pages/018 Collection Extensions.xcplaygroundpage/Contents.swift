/*:
# 18 — Collection Extensions

Extensions add methods to existing types and protocols.
This method works on any `Collection` whose elements conform to `Hashable`.
`Set` uses that conformance to identify duplicates.
*/

extension Collection where Element: Hashable {
    func uniqued() -> [Element] {
        let unique = Set(self)
        return Array(unique)
    }
}

let names = ["Ada", "Grace", "Ada", "Margaret", "Grace"]
let uniqueNames = names.uniqued()

// Set does not preserve the original order.
// Sort only to make the displayed output predictable.
print(uniqueNames.sorted())

// The same extension also works with integer elements.
let userIDs = [3, 1, 3, 2, 1]
print(userIDs.uniqued().sorted())

//: [Previous](@previous)
//: [Next: Closures and Map](@next)
