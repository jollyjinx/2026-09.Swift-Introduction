/*:
# 36 — Test Failures and Iteration

Run the greeting test, change its expectation, then run it again.

Temporarily replace the expectation in `greetingIncludesEmailWhenPresent`:

```swift
#expect(greeting(for: user) == "Hello, Ada.")
```

The test fails: the returned greeting includes the email address.
Inspect the captured actual and expected values, then restore the expectation:

```swift
#expect(greeting(for: user) == "Hello, Ada <ada@example.com>.")
```

Rerun the same filtered test. Keep the checked-in version passing.
*/

print("swift test --filter greetingIncludesEmailWhenPresent")

//: [Previous](@previous)
//: [Next: Parameterized Tests](@next)
