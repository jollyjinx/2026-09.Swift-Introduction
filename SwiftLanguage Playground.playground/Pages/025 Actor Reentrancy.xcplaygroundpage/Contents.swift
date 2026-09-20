//: [Previous](@previous)

import PlaygroundSupport

/*:
# 25 — `await` means the world may have changed

- Actors prevent data races, not logical races.
- At `await`, another task may enter the actor.
- This cache check becomes stale while loading.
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

        let loaded = await loader() // Another task can enter here.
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

    _ = await (slow, fast)
    print("naive cache:", await cache.cachedUser(id: 1)?.name ?? "empty")

    PlaygroundPage.current.finishExecution()
}

//: [Next: Recheck after await](@next)
