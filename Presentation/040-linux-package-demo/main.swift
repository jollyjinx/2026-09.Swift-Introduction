/*
# 40 — Linux Package Demo

Open the same package in VS Code on Ubuntu.

Inspect its targets and build:

    swift package describe
    swift build
    swift run swift-talk

Run the testing examples:

    swift test --filter greetingIncludesEmailWhenPresent
    swift test --filter greetingFormatsUsers
    swift test --filter createdUserCanBeReadBack
    swift test

Show generated CLI help, then start the server:

    swift run swift-talk-client --help
    swift run swift-talk-server

Use another terminal:

    swift run swift-talk-client
    swift run swift-talk-client Margaret --email margaret@example.com
    swift run swift-talk-client --json

Trace JSON through the route closure, `UserStore` actor, and response model.
`create` assigns an ID and inserts the record without suspending internally.

Finish with `./scripts/compare-linux-binaries.sh`.
*/

print("""
Same package, macOS or Ubuntu:
  swift run 001-strings-and-interpolation
  swift run 028-shared-tasks
  swift test

Server terminal:
  swift run swift-talk-server

Client terminal:
  swift run swift-talk-client Margaret --email margaret@example.com
  swift run swift-talk-client --json

Linux binary sizes:
  ./scripts/compare-linux-binaries.sh
""")
