/*:
# 20 — Borrowing and Inout

`borrowing` accesses a value without taking ownership. `inout` provides temporary exclusive mutation.
Use explicit ownership when the API or performance requirements call for it.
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

//: [Previous](@previous)
//: [Next: Codable and JSON](@next)
