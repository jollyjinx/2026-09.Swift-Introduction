/*:
# 2 — Constants Variables and Types

`let` fixes a binding. `var` permits reassignment. Swift infers types from initial values.
*/

var count = 1
let savedCount = count
count += 1

print(count)
print(savedCount)

// Try this diagnostic, then comment the line again:
// savedCount += 1

/*:
## Explicit Numeric Types

Swift supports fixed-width integers and floating-point types. Numeric conversions are explicit.
*/

var score = 41
score += 1

let signedInteger: Int = -42
let unsignedByte: UInt8 = 255
let double: Double = 3.141_592_653_5
let float: Float = 3.141_592_7
let boolean: Bool = true

let inferredInteger = 42
let inferredDouble = 70.0
let converted = Double(inferredInteger) + inferredDouble

let string: String = "Swift"
let character: Character = "S"
print(score, converted)

//: [Previous](@previous)
//: [Next: Structs and Value Semantics](@next)
