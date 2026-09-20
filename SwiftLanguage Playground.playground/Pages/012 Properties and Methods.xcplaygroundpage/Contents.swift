//: [Previous](@previous)

/*:
# 12 — Behavior belongs with the model

- Stored properties hold state.
- Computed properties derive values.
- Struct methods declare mutation explicitly.
*/

struct Progress {
    let total: Int
    private(set) var completed = 0

    var fraction: Double {
        guard total > 0 else { return 1 }
        return Double(completed) / Double(total)
    }

    var isFinished: Bool {
        completed >= total
    }

    mutating func advance() {
        if !isFinished {
            completed += 1
        }
    }
}

var progress = Progress(total: 3)
progress.advance()
progress.advance()

print(progress.completed)
print(progress.fraction)
print(progress.isFinished)

// progress.completed = 100 // Setter is private.

//: [Next: Initialization](@next)
