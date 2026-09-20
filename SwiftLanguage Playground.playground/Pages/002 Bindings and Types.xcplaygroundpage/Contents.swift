//: [Previous](@previous)

/*:
# 2 — Bindings, basic types, and tuples

- `let` creates an immutable binding; `var` permits mutation.
- Types are inferred, not absent.
- `Int` and `UInt` use the platform word size; fixed-width variants run from 8 to 64 bits.
- Numeric conversions are explicit.
- Tuples group a few related values without declaring a new type.
*/

var score = 41
score += 1

let signedInteger: Int = -42
let unsignedInteger: UInt = 42
let signedByte: Int8 = -128
let unsignedByte: UInt8 = 255
let double: Double = 3.141_592_653_5
let float: Float = 3.141_592_7
let boolean: Bool = true
let string: String = "Swift"
let character: Character = "S"

let inferredInteger = 42
let inferredDouble = 70.0
let converted = Double(inferredInteger) + inferredDouble

print(
    signedInteger,
    unsignedInteger,
    signedByte,
    unsignedByte,
    double,
    float,
    boolean,
    string,
    character
)

let server: (host: String, port: Int) = ("127.0.0.1", 8080)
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

print(score, converted)

// Uncomment each line and let the compiler explain the rule:
// inferredInteger += 1
// let mixedNumbers = inferredInteger + inferredDouble

//: [Next: Optionals](@next)
