//: [Previous](@previous)

import PlaygroundSupport

/*:
# 10 — `await` means the world may have changed

- Actors prevent data races, not logical races.
- At `await`, another task may enter the actor.
- Re-check assumptions after every suspension point.
*/

struct User: Sendable {
    let name: String
}

actor UserCache {
    private var users: [Int: User] = [:]

    func naiveUser(
        id: Int,
        loader: @Sendable () async -> User
    ) async -> User {
        if let cached = users[id] {
            return cached
        }

        let loaded = await loader() // Actor may run another task here.
        users[id] = loaded
        return loaded
    }

    func safeUser(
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

func demonstrateNaiveCache() async {
    let cache = UserCache()

    async let slow = cache.naiveUser(id: 1) {
        await loadedUser(named: "slow, stale result", after: 160)
    }

    try? await Task.sleep(for: .milliseconds(20))

    async let fast = cache.naiveUser(id: 1) {
        await loadedUser(named: "fast, fresh result", after: 40)
    }

    _ = await (slow, fast)
    print("naive cache:", await cache.cachedUser(id: 1)?.name ?? "empty")
}

func demonstrateSafeCache() async {
    let cache = UserCache()

    async let slow = cache.safeUser(id: 1) {
        await loadedUser(named: "slow, stale result", after: 160)
    }

    try? await Task.sleep(for: .milliseconds(20))

    async let fast = cache.safeUser(id: 1) {
        await loadedUser(named: "fast, fresh result", after: 40)
    }

    let returned = await (slow, fast)
    print("safe callers:", returned.0.name, "/", returned.1.name)
    print("safe cache:  ", await cache.cachedUser(id: 1)?.name ?? "empty")
}

PlaygroundPage.current.needsIndefiniteExecution = true

Task {
    await demonstrateNaiveCache()
    await demonstrateSafeCache()
    PlaygroundPage.current.finishExecution()
}

//: [Next: Move to Ubuntu](@next)
