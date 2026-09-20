# Swift: a language for the whole stack

Presentation notes for introducing Swift to programmers who already use other languages.

The current source is [`swift-language-presentation.md`](swift-language-presentation.md). It is an outline and content plan first; the visual slide deck can be added after the structure has been reviewed.

The talk grows one user-directory example from plain values through modeling, missing data, errors, shared identity, protocols, and concurrency, then runs the prepared client and server on Ubuntu. The outline has one timed main route and optional reference material for deeper topics and project examples.

## Xcode playground

Open [`SwiftLanguage Playground.playground`](SwiftLanguage%20Playground.playground). It is the one presentation playground, with 40 numbered, independently runnable pages and one forward sequence ending at the Ubuntu demo.

The WWDC Swift Tour supplies the teaching pattern: introduce a concrete need, reveal a small language feature, and show its effect. Our user directory, personal examples, and Linux demonstration supply the content. Numeric types, tuples, Unicode, ARC, ownership, actor reentrancy, and typed regexes sit beside the concepts they build on. There is no separate workbook or duplicate basics sequence.

Pages 26–28 use the same simple offline `EmojiServer`. Successive requests return 🐧, 🐭, 🐻, and 🦁 after delays of 200, 100, 0, and 0 ms. Pages 26–27 launch four callers for the same URL: overlapping responses can overwrite the cache on page 26, while page 27 rechecks after `await` and returns the same cached emoji to every caller. Scheduling determines how many server requests start before the first response fills the cache.

Page 28 then stores one shared task per URL before awaiting. Four callers produce one server request and receive the same emoji; later calls reuse the completed result, and failed requests can be retried.

Page 18 demonstrates a constrained `Collection` extension with `uniqued()`, following protocols and generics. It removes duplicates through `Set`; it does not preserve input order.

Pages use direct Swift feature names and short explanations. Familiar declarations appear under “Supporting Declarations.” Run pages manually while revealing the code. The HTML page shows its call site first and implementation below; async pages keep only their Xcode execution scaffolding in per-page `Sources` folders.

Page 31 previews Argument Parser declarations as a labeled package fragment. Run the actual command after the Ubuntu handoff. The `makeUser` validation helper remains a teaching exercise, separate from the HTTP service.

Pages 34–35 explain SwiftPM’s directory layout, targets, products, and package dependencies. Pages 36–39 show Swift Testing: a single `@Test`, an intentional failure and correction, parameterized cases with `@Test(arguments:)`, repeated runs, and an async test using `#require`. Their real implementations are in [`Tests/TalkKitTests/TalkKitTests.swift`](Tests/TalkKitTests/TalkKitTests.swift); execute them through `swift test` during the Ubuntu demo.

Type-check all pages with the selected full Xcode installation:

```bash
python3 scripts/check-playgrounds.py
```

The checker uses Swift 6 with complete concurrency checking and compiles page support code as a separate module, matching Xcode’s visibility boundary.

## Live demo package

The repository is also a Swift Package Manager project containing the same `User` model used in the playground part of the talk. It has a reusable library, the original small executable, an actor-backed Hummingbird server, a dedicated Argument Parser client, and tests.

```bash
swift build
swift test
swift run swift-talk
```

Run the testing examples individually:

```bash
swift test --filter greetingIncludesEmailWhenPresent
swift test --filter greetingFormatsUsers
swift test --filter greetingFormatsUsers --maximum-repetitions 3
swift test --filter createdUserCanBeReadBack
```

The parameterized test runs four input/expected-output pairs. Add a row to extend coverage. Page 37 explains how to make the first test fail temporarily, inspect its diagnostic, and restore the correct expectation.

Run the web demonstration in two terminals:

```bash
swift run swift-talk-server
swift run swift-talk-client
swift run swift-talk-client Margaret --email margaret@example.com
swift run swift-talk-client --json
```

Both server and client use the shared Codable models from `TalkKit`. Concurrent Hummingbird request handlers access mutable user state through the `UserStore` actor. See [`docs/server-client-demo.md`](docs/server-client-demo.md) for the presentation flow and cross-machine commands.

The package and its original five-test baseline were built with the official Swift 6.4 Linux ARM64 toolchain, including both web-demo executables. The expanded Swift Testing examples are verified locally with the selected Xcode toolchain.

On Linux, compare an ordinary release build with one that statically links the Swift standard library:

```bash
./scripts/compare-linux-binaries.sh
```

The second executable still uses ordinary Linux system libraries; `--static-swift-stdlib` does not promise a completely static ELF.

The reproducible UTM/Ubuntu setup and pre-talk checklist are documented in [`docs/ubuntu-demo-machine.md`](docs/ubuntu-demo-machine.md).
