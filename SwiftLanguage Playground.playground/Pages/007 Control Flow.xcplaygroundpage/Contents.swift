//: [Previous](@previous)

/*:
# 7 — Control flow includes pattern matching

- `if`, `for`, and `while` work as expected.
- `switch` is exhaustive and has no implicit fallthrough.
- Cases can match ranges, tuples, and conditions.
*/

let response = (status: 429, retryAfter: 30)

switch response {
case (200..<300, _):
    print("success")
case (429, let seconds):
    print("retry after \(seconds) seconds")
case (400..<500, _):
    print("client error")
default:
    print("server or transport error")
}

for number in 1...10 where number.isMultiple(of: 3) {
    print("multiple of three:", number)
}

//: [Next: Functions](@next)
