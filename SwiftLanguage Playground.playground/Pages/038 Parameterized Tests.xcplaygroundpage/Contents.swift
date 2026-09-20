/*:
# 38 — Parameterized Tests

`@Test(arguments:)` runs the same test for each argument set.
Each case has its own result and failure diagnostics.

From `Tests/TalkKitTests/TalkKitTests.swift`:

```swift
@Test(arguments: [
    (User(name: "Ada", email: "ada@example.com"),
     "Hello, Ada <ada@example.com>."),
    (User(name: "Grace", email: nil), "Hello, Grace."),
    (User(name: "Élodie", email: nil), "Hello, Élodie."),
    (User(name: "李雷", email: "li@example.com"),
     "Hello, 李雷 <li@example.com>."),
])
func greetingFormatsUsers(user: User, expected: String) {
    #expect(greeting(for: user) == expected)
}
```

Add one row to cover another input. Change one expected string to inspect a failing case, then restore it.
Inputs and expected values stay paired; no duplicated test body is needed.

Repeat the selected tests three times:

    swift test --filter greetingFormatsUsers --maximum-repetitions 3

Argument cases vary the inputs. Repetitions rerun those same cases.
*/

print("swift test --filter greetingFormatsUsers")

//: [Previous](@previous)
//: [Next: Async Tests and Require](@next)
