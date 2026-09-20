//: [Previous](@previous)

import PlaygroundSupport

/*:
# 23 — Structured concurrency

- `async` marks work that can suspend.
- `await` marks each suspension point at the call site.
- `async let` performs a fixed number of operations concurrently.
*/

func fetchUser(id: Int) async -> String {
    try? await Task.sleep(for: .milliseconds(50 * id))
    return "User \(id)"
}

PlaygroundPage.current.needsIndefiniteExecution = true

Task {
    async let first = fetchUser(id: 1)
    async let second = fetchUser(id: 2)

    let users = await [first, second]
    print(users)

    PlaygroundPage.current.finishExecution()
}

//: [Next: Actors](@next)
