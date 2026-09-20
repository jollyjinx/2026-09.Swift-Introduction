//: [Previous](@previous)

import Foundation

/*:
# 10 — Enumerations model valid states

- Cases can carry different associated values.
- `switch` must handle every case.
- Adding a case reveals every decision that needs revisiting.
*/

enum ConnectionState: Sendable {
    case disconnected
    case connecting(attempt: Int)
    case connected(since: Date)
    case failed(reason: String)
}

func label(for state: ConnectionState) -> String {
    switch state {
    case .disconnected:
        "offline"
    case .connecting(let attempt):
        "connecting, attempt \(attempt)"
    case .connected(let date):
        "online since \(date.formatted(date: .omitted, time: .standard))"
    case .failed(let reason):
        "failed: \(reason)"
    }
}

let state = ConnectionState.connected(since: .now)
print(label(for: state))

// Demo: add `case reconnecting` and watch the switch become incomplete.

//: [Next: Structs and classes](@next)
