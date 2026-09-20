//: [Previous](@previous)

/*:
# 28 — Regex literals are typed

- Regex syntax is part of Swift source.
- Captures are available by position.
- Matching integrates with normal string APIs.
*/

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

//: [Next: Codable and JSON](@next)
