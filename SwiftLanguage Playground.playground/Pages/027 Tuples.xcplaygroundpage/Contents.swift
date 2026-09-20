//: [Previous](@previous)

/*:
# 27 — Tuples group related values

- Labels document each position.
- Destructuring separates the parts again.
- Use a struct when the shape needs identity or protocol conformance.
*/

let server = (host: "127.0.0.1", port: 8080)
print("http://\(server.host):\(server.port)")

let (host, port) = server
print(host, port)

func divide(_ value: Int, by divisor: Int) -> (quotient: Int, remainder: Int) {
    (value / divisor, value % divisor)
}

let result = divide(17, by: 5)
print("\(result.quotient), remainder \(result.remainder)")

let point = (x: 0, y: 3)
switch point {
case (0, 0):
    print("origin")
case (0, let y):
    print("on the y-axis at", y)
default:
    print("somewhere else")
}

//: [Next: Regex](@next)
