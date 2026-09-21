/*
# 36 — Swift Testing

`@Test` declares a test. `#expect` checks an expression and reports its values on failure.
Like @Observable, @Test is an attached macro; #expect is a freestanding macro.
The generated code captures expression values for useful failure diagnostics.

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
This executable launches the filtered test through SwiftPM.
*/

import PresentationTools

try runSwift(["test", "--filter", "greetingIncludesEmailWhenPresent"])
