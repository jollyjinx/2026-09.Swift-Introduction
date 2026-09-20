//: [Previous](@previous)

import PlaygroundSupport

/*:
# 24 — Actors isolate mutable state

- Tasks express concurrent work.
- Actors serialize access to their own mutable state.
- `Sendable` values can cross isolation boundaries safely.
*/

actor Counter {
    private var value = 0

    func increment() {
        value += 1
    }

    func currentValue() -> Int {
        value
    }
}

let counter = Counter()

PlaygroundPage.current.needsIndefiniteExecution = true

Task {
    await withTaskGroup(of: Void.self) { group in
        for _ in 0..<1_000 {
            group.addTask {
                await counter.increment()
            }
        }
    }

    print("counter:", await counter.currentValue())
    PlaygroundPage.current.finishExecution()
}

//: [Next: Actor reentrancy](@next)
