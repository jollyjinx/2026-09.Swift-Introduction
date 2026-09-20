//: [Previous](@previous)

import Foundation

/*:
# 5 — Enums make states explicit

- Cases can carry different data.
- `switch` is exhaustive.
- Add a case and the compiler finds every decision to revisit.
*/

enum ConnectionState: Sendable {
    case disconnected
    case connecting
    case connected(lastMessage: Date)
    case failed(reason: String)
}

func label(for state: ConnectionState) -> String {
    switch state {
    case .disconnected:
        "offline"
    case .connecting:
        "connecting…"
    case .connected(let lastMessage):
        "online since \(lastMessage.formatted(date: .omitted, time: .standard))"
    case .failed(let reason):
        "failed: \(reason)"
    }
}

let states: [ConnectionState] = [
    .disconnected,
    .connecting,
    .connected(lastMessage: .now),
    .failed(reason: "timeout"),
]

for state in states {
    print(label(for: state))
}

// Demo: add `case reconnecting` and watch the switch become incomplete.

//: [Next: Errors](@next)
