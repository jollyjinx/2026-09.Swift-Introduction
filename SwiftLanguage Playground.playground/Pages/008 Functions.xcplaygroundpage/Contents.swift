//: [Previous](@previous)

/*:
# 8 — Functions make call sites readable

- Argument labels describe intent.
- Default arguments keep common calls short.
- Multiple results can be returned as a tuple.
*/

func greeting(
    for name: String,
    from city: String = "Berlin"
) -> String {
    "Hello, \(name), from \(city)."
}

print(greeting(for: "Ada"))
print(greeting(for: "Grace", from: "New York"))

func minimumAndMaximum(of values: [Int]) -> (minimum: Int, maximum: Int)? {
    guard let minimum = values.min(), let maximum = values.max() else {
        return nil
    }

    return (minimum, maximum)
}

if let limits = minimumAndMaximum(of: [8, 3, 11, 5]) {
    print("range:", limits.minimum...limits.maximum)
}

//: [Next: Closures](@next)
