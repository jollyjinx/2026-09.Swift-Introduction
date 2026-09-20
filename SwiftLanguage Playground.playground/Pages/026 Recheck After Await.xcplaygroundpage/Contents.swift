//: [Previous](@previous)

import PlaygroundSupport

/*:
# 26 — Re-check after every suspension point

- The loaded value is safe to use.
- The old assumption about actor state is not.
- Check the cache again before committing the result.
*/

struct User: Sendable {
    let name: String
}

actor UserCache {
    private var users: [Int: User] = [:]

    func user(
        id: Int,
        loader: @Sendable () async -> User
    ) async -> User {
        if let cached = users[id] {
            return cached
        }

        let loaded = await loader()

        // The cache may have changed while this task was suspended.
        if let cached = users[id] {
            return cached
        }

        users[id] = loaded
        return loaded
    }

    func cachedUser(id: Int) -> User? {
        users[id]
    }
}

func loadedUser(named name: String, after milliseconds: Int) async -> User {
    try? await Task.sleep(for: .milliseconds(milliseconds))
    return User(name: name)
}

PlaygroundPage.current.needsIndefiniteExecution = true

Task {
    let cache = UserCache()

    async let slow = cache.user(id: 1) {
        await loadedUser(named: "slow, stale result", after: 160)
    }

    try? await Task.sleep(for: .milliseconds(20))

    async let fast = cache.user(id: 1) {
        await loadedUser(named: "fast, fresh result", after: 40)
    }

    let returned = await (slow, fast)
    print("callers:", returned.0.name, "/", returned.1.name)
    print("cache:  ", await cache.cachedUser(id: 1)?.name ?? "empty")

    PlaygroundPage.current.finishExecution()
}

//: [Next: Move to Ubuntu](@next)
