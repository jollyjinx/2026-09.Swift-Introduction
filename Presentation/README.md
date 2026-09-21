# Presentation pages

Each numbered folder is an independent executable in the root Swift package.
Open its `main.swift` to present the code, then run it by product name or page number:

```bash
swift run 028-shared-tasks
swift run present 28
swift run present 31 -- Grace --json
```

Run commands from the repository root. Open `Package.swift` in Xcode and select the numbered executable scheme, or open the repository in VS Code on macOS or Ubuntu. Swift 6.4 or later is required. There is no playground runner or generated copy of the examples.

Pages 034–035 invoke SwiftPM to show the package and dependency graph. Pages 036–039 launch the actual filtered Swift Testing suite, including repetitions on page 038. These pages require the Swift toolchain and source checkout; failures preserve SwiftPM's exit status. For page 037, edit the expectation in `Tests/TalkKitTests/TalkKitTests.swift`, rerun, then restore it.

The async examples use a top-level `await` in `main.swift`. Pages 026–028 import the same `EmojiSupport` module. Page 031 runs Argument Parser; page 033 imports the real `TalkKit` library.

Page 032 demonstrates `@Observable` and `withObservationTracking` using only the cross-platform `Observation` module. The callback fires once, before the first change to a property read in the tracking closure. Register tracking again to continue observing. Later Swift Testing pages revisit macros with `@Test`, `#expect`, and `#require`.

## Running order

| Page | Source | Command |
|---|---|---|
| 001 — Strings and Interpolation | [main.swift](001-strings-and-interpolation/main.swift) | `swift run 001-strings-and-interpolation` |
| 002 — Constants Variables and Types | [main.swift](002-constants-variables-and-types/main.swift) | `swift run 002-constants-variables-and-types` |
| 003 — Structs and Value Semantics | [main.swift](003-structs-and-value-semantics/main.swift) | `swift run 003-structs-and-value-semantics` |
| 004 — Arrays and Copy-on-Write | [main.swift](004-arrays-and-copy-on-write/main.swift) | `swift run 004-arrays-and-copy-on-write` |
| 005 — Functions and Tuples | [main.swift](005-functions-and-tuples/main.swift) | `swift run 005-functions-and-tuples` |
| 006 — Unicode Strings | [main.swift](006-unicode-strings/main.swift) | `swift run 006-unicode-strings` |
| 007 — Optionals | [main.swift](007-optionals/main.swift) | `swift run 007-optionals` |
| 008 — Guard | [main.swift](008-guard/main.swift) | `swift run 008-guard` |
| 009 — Dictionaries | [main.swift](009-dictionaries/main.swift) | `swift run 009-dictionaries` |
| 010 — Enums and Error | [main.swift](010-enums-and-error/main.swift) | `swift run 010-enums-and-error` |
| 011 — Throwing Functions | [main.swift](011-throwing-functions/main.swift) | `swift run 011-throwing-functions` |
| 012 — Error Handling | [main.swift](012-error-handling/main.swift) | `swift run 012-error-handling` |
| 013 — Classes and Reference Semantics | [main.swift](013-classes-and-reference-semantics/main.swift) | `swift run 013-classes-and-reference-semantics` |
| 014 — ARC and Weak References | [main.swift](014-arc-and-weak-references/main.swift) | `swift run 014-arc-and-weak-references` |
| 015 — Protocols | [main.swift](015-protocols/main.swift) | `swift run 015-protocols` |
| 016 — Extensions and Protocol Conformance | [main.swift](016-extensions-and-protocol-conformance/main.swift) | `swift run 016-extensions-and-protocol-conformance` |
| 017 — Generics | [main.swift](017-generics/main.swift) | `swift run 017-generics` |
| 018 — Collection Extensions | [main.swift](018-collection-extensions/main.swift) | `swift run 018-collection-extensions` |
| 019 — Closures and Map | [main.swift](019-closures-and-map/main.swift) | `swift run 019-closures-and-map` |
| 020 — Borrowing and Inout | [main.swift](020-borrowing-and-inout/main.swift) | `swift run 020-borrowing-and-inout` |
| 021 — Codable and JSON | [main.swift](021-codable-and-json/main.swift) | `swift run 021-codable-and-json` |
| 022 — Async and Await | [main.swift](022-async-and-await/main.swift) | `swift run 022-async-and-await` |
| 023 — Actors | [main.swift](023-actors/main.swift) | `swift run 023-actors` |
| 024 — Sendable | [main.swift](024-sendable/main.swift) | `swift run 024-sendable` |
| 025 — Structured Concurrency | [main.swift](025-structured-concurrency/main.swift) | `swift run 025-structured-concurrency` |
| 026 — Actor Reentrancy | [main.swift](026-actor-reentrancy/main.swift) | `swift run 026-actor-reentrancy` |
| 027 — Actor State After Await | [main.swift](027-actor-state-after-await/main.swift) | `swift run 027-actor-state-after-await` |
| 028 — Shared Tasks | [main.swift](028-shared-tasks/main.swift) | `swift run 028-shared-tasks` |
| 029 — Result Builders | [main.swift](029-result-builders/main.swift) | `swift run 029-result-builders` |
| 030 — Regular Expressions | [main.swift](030-regular-expressions/main.swift) | `swift run 030-regular-expressions` |
| 031 — Property Wrappers and Argument Parser | [main.swift](031-property-wrappers-and-argument-parser/main.swift) | `swift run 031-property-wrappers-and-argument-parser` |
| 032 — Macros and Observation | [main.swift](032-macros-and-observation/main.swift) | `swift run 032-macros-and-observation` |
| 033 — Access Control and Modules | [main.swift](033-access-control-and-modules/main.swift) | `swift run 033-access-control-and-modules` |
| 034 — Swift Package Manager | [main.swift](034-swift-package-manager/main.swift) | `swift run 034-swift-package-manager` |
| 035 — Package Dependencies | [main.swift](035-package-dependencies/main.swift) | `swift run 035-package-dependencies` |
| 036 — Swift Testing | [main.swift](036-swift-testing/main.swift) | `swift run 036-swift-testing` |
| 037 — Test Failures and Iteration | [main.swift](037-test-failures-and-iteration/main.swift) | `swift run 037-test-failures-and-iteration` |
| 038 — Parameterized Tests | [main.swift](038-parameterized-tests/main.swift) | `swift run 038-parameterized-tests` |
| 039 — Async Tests and Require | [main.swift](039-async-tests-and-require/main.swift) | `swift run 039-async-tests-and-require` |
| 040 — Linux Package Demo | [main.swift](040-linux-package-demo/main.swift) | `swift run 040-linux-package-demo` |
