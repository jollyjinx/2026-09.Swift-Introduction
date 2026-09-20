//: [Previous](@previous)

/*:
# 2 — Bindings and types

- `let` creates an immutable binding; `var` permits mutation.
- Types are inferred, not absent.
- Numeric conversions are explicit.
*/

var score = 41
score += 1

let answer = 42
let inferredDouble = 70.0
let explicitDouble: Double = 70
let converted = Double(answer) + explicitDouble

print(score, inferredDouble, converted)

// Uncomment each line and let the compiler explain the rule:
// answer += 1
// let mixedNumbers = answer + inferredDouble

//: [Next: Optionals](@next)
