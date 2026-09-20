//: [Previous](@previous)

/*:
# 31 — Same package, macOS and Linux

- Swift Package Manager resolves the same targets and dependencies.
- Argument Parser turns typed properties into a command-line interface.
- Hummingbird uses a result-builder DSL and an actor-backed store.

Build everything:

    swift build
    swift test

Start the server:

    swift run swift-talk-server --host 0.0.0.0 --port 8080

Use the dedicated client:

    swift run swift-talk-client
    swift run swift-talk-client Margaret --email margaret@example.com
    swift run swift-talk-client --json

Then compare Linux binaries:

    ./scripts/compare-linux-binaries.sh
*/

print("Switch to VS Code on Ubuntu.")

//: [Start again](@first)
