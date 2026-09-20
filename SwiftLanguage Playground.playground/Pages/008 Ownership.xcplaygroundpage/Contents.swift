//: [Previous](@previous)

/*:
# 8 — Ownership when performance matters

- Ordinary code keeps value semantics.
- `borrowing` avoids taking ownership.
- `inout` gives temporary, exclusive mutation.
- Advanced APIs such as `Span` build on the same lifetime model.
*/

func summary(of values: borrowing [Int]) -> String {
    "count=\(values.count), total=\(values.reduce(0, +))"
}

func double(_ values: inout [Int]) {
    for index in values.indices {
        values[index] *= 2
    }
}

var samples = [1, 2, 3, 4]
print(summary(of: samples))

double(&samples)
print(samples)

func exchange(_ first: inout Int, _ second: inout Int) {
    (first, second) = (second, first)
}

var left = 1
var right = 2
exchange(&left, &right)
print(left, right)

// Exclusive access is checked by the compiler:
// exchange(&samples[0], &samples[0])

//: [Next: Actors](@next)
