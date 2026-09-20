---
name: server-client-demo
description: Stage flow for the cross-platform Hummingbird server and Argument Parser client.
---

# Hummingbird server and client demonstration

Use section 9 of [`swift-language-presentation.md`](../swift-language-presentation.md) for the presentation sequence after the language features have been introduced. This runbook supplies commands and operational fallbacks. Introduce the package’s `UserRecord` IDs and `CreateUserRequest` explicitly when moving from the simpler executable examples.

## What the demo proves

- The same SwiftPM package builds on macOS and Linux.
- `Codable` models become JSON through `JSONEncoder`, `JSONDecoder`, and Hummingbird’s response encoder.
- Argument Parser derives a typed CLI and help screen from property wrappers.
- Hummingbird’s `RouterBuilder` is a real result-builder DSL.
- Concurrent HTTP handlers share mutable state safely through the `UserStore` actor.

The complete package and its five tests were verified with the official Swift 6.4 Linux ARM64 toolchain on 2026-09-20.

## Files to show

1. `Package.swift`: products, external packages, and target dependencies.
2. `Sources/TalkKit/UserService.swift`: shared Codable DTOs and the actor isolation boundary.
3. `Sources/SwiftTalkServer/SwiftTalkServer.swift`: Argument Parser options and Hummingbird route DSL.
4. `Sources/SwiftTalkClient/SwiftTalkClient.swift`: typed command-line arguments and portable `URLSession` use.
5. `Tests/TalkKitTests/TalkKitTests.swift`: JSON round-trip and concurrent actor tests.

## Package and testing sequence

Use executable pages 034–040 to connect the language examples to the package:

```bash
swift package describe
swift build
swift test --filter greetingIncludesEmailWhenPresent
swift test --filter greetingFormatsUsers
swift test --filter greetingFormatsUsers --maximum-repetitions 3
swift test --filter createdUserCanBeReadBack
swift test
```

For the failure demonstration, temporarily change the first test’s expectation to `"Hello, Ada."`, inspect the captured values, then restore `"Hello, Ada <ada@example.com>."` before continuing. The parameterized test runs four paired cases; adding a row extends the inputs without duplicating the test body. Repetitions rerun the same cases. Keep each async test’s store local to that test.

## Two-terminal local flow

Start the server:

```bash
swift run swift-talk-server
```

In a second terminal, list the seeded users:

```bash
swift run swift-talk-client
```

Create a user. The client encodes `CreateUserRequest` as JSON, Hummingbird decodes it, and the actor assigns the ID:

```bash
swift run swift-talk-client Margaret --email margaret@example.com
```

Show the complete JSON representation:

```bash
swift run swift-talk-client --json
```

Show the generated CLI documentation:

```bash
swift run swift-talk-client --help
swift run swift-talk-server --help
```

## Cross-machine flow

To run the server in Ubuntu and the client on macOS, bind the server to every guest interface:

```bash
swift run swift-talk-server --host 0.0.0.0 --port 8080
```

Find the Ubuntu guest address with `ip address`, then point the macOS client at it:

```bash
swift run swift-talk-client --server http://<ubuntu-address>:8080 --json
```

If direct guest networking is unavailable, run both processes inside Ubuntu. The build-portability point remains the same and avoids spending presentation time on VM networking.

## Useful HTTP requests

The dedicated client should be the main demonstration. Keep these direct requests as a backup:

```bash
curl http://127.0.0.1:8080/health
curl http://127.0.0.1:8080/users
curl http://127.0.0.1:8080/stats
curl -X POST http://127.0.0.1:8080/users \
  -H 'content-type: application/json' \
  -d '{"name":"Margaret","email":"margaret@example.com"}'
```

## Presenter notes

- Point at `await store.allUsers()` and `await store.create(input)`: the request handlers may run concurrently, but actor isolation serializes access to the dictionary and ID counter.
- The actor methods do not suspend internally, so their state changes are atomic with respect to actor reentrancy.
- Contrast this with executable pages 026–027: four callers request animal emojis through the same cache, and the cache method must recheck state after awaiting `emoji(for:)`. Page 027 keeps the first cached response; page 028 stores the request task before awaiting so all callers share one server request.
- `Codable` is format-neutral. JSON appears because the client and server choose JSON encoders and decoders.
