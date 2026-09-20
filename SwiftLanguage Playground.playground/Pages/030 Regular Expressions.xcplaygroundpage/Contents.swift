/*:
# 30 — Regular Expressions

Regex literals match text. `RegexBuilder` composes patterns from Swift values. `TryCapture` converts captures to domain types.
*/

import RegexBuilder

let email = "ada@example.com"
let emailPattern = /([A-Za-z][A-Za-z0-9._-]*)@([A-Za-z0-9.-]+\.[A-Za-z]{2,})/

if let match = email.wholeMatch(of: emailPattern) {
    print("user:", match.1)
    print("host:", match.2)
}

let log = "users=42 failures=3"
let numbers = log.matches(of: /\d+/).map { match in
    Int(match.output)!
}

print(numbers)

enum TimeUnit: String {
    case milliseconds = "ms"
    case seconds = "s"
}

let measurement = Regex {
    TryCapture {
        OneOrMore(.digit)
    } transform: { digits in
        Int(digits)
    }

    ZeroOrMore(.whitespace)

    TryCapture {
        ChoiceOf {
            "ms"
            "s"
        }
    } transform: { text in
        TimeUnit(rawValue: String(text))
    }
}

if let match = "250 ms".wholeMatch(of: measurement) {
    let value: Int = match.output.1
    let unit: TimeUnit = match.output.2

    print("measurement:", value, unit)
}

//: [Previous](@previous)
//: [Next: Property Wrappers and Argument Parser](@next)
