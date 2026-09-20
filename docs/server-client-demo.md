---
name: server-client-demo
description: Stage flow for the cross-platform Hummingbird server and Argument Parser client.
---

# Hummingbird server and client demonstration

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
- Contrast this with the playground cache example, where an external loader introduces an `await` inside the actor method and requires a state recheck.
- `Codable` is format-neutral. JSON appears because the client and server choose JSON encoders and decoders.
