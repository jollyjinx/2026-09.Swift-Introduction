/*:
# 39 — Async Tests and Require

Test functions can be `async` and `throws`.
`#require` unwraps an optional or stops the test when a prerequisite fails.

From `Tests/TalkKitTests/TalkKitTests.swift`:

```swift
@Test func createdUserCanBeReadBack() async throws {
    let store = UserStore()
    _ = await store.create(CreateUserRequest(name: "Ada", email: nil))

    let users = await store.allUsers()
    let user = try #require(users.first)
    #expect(user.id == 1)
    #expect(user.name == "Ada")
}
```

Each test owns its store, so parallel tests do not share mutable state.
*/

print("swift test --filter createdUserCanBeReadBack")

//: [Previous](@previous)
//: [Next: Linux Package Demo](@next)
