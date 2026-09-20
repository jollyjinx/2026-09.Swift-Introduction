//: [Previous](@previous)

/*:
# 19 — Generics preserve type information

- Write an algorithm once without erasing its types.
- Constraints state the capabilities an algorithm needs.
- Generic containers remain type-safe at every use site.
*/

struct Cache<Key: Hashable, Value> {
    private var storage: [Key: Value] = [:]

    subscript(key: Key) -> Value? {
        get { storage[key] }
        set { storage[key] = newValue }
    }
}

var names = Cache<Int, String>()
names[42] = "Ada"

print(names[42] as Any)

func middle<Element>(of values: [Element]) -> Element? {
    guard !values.isEmpty else { return nil }
    return values[values.count / 2]
}

print(middle(of: [1, 2, 3]) as Any)
print(middle(of: ["A", "B", "C", "D"]) as Any)

// names[1] = 100 // The value type is String.

//: [Next: Value semantics](@next)
