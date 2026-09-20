/*:
# 36 — Swift Testing

`@Test` declares a test. `#expect` checks an expression and reports its values on failure.

From `Tests/TalkKitTests/TalkKitTests.swift`:

```swift
import Testing
@testable import TalkKit

@Test func greetingIncludesEmailWhenPresent() {
    let user = User(name: "Ada", email: "ada@example.com")
    #expect(greeting(for: user) == "Hello, Ada <ada@example.com>.")
}
```

Test code belongs to the test target. SwiftPM discovers and runs it with `swift test`.
The playground displays the example; run the command from the package directory.
*/

print("swift test --filter greetingIncludesEmailWhenPresent")

//: [Previous](@previous)
//: [Next: Test Failures and Iteration](@next)
