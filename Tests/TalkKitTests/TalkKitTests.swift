import Testing
@testable import TalkKit

@Test func greetingIncludesEmailWhenPresent() {
    let user = User(name: "Ada", email: "ada@example.com")
    #expect(greeting(for: user) == "Hello, Ada <ada@example.com>.")
}

@Test func greetingHandlesMissingEmail() {
    let user = User(name: "Grace", email: nil)
    #expect(greeting(for: user) == "Hello, Grace.")
}

@Test func cacheRechecksStateAfterAwait() async {
    let cache = UserCache()
    let winner = User(name: "Already cached", email: nil)

    let result = await cache.user(id: 7) { _ in
        await cache.insert(winner, for: 7)
        return User(name: "Downloaded", email: nil)
    }

    #expect(result == winner)
}
