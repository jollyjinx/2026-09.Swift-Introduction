# Swift: a language for the whole stack

Presentation notes for introducing Swift to programmers who already use other languages.

The current source is [`swift-language-presentation.md`](swift-language-presentation.md). It is an outline and content plan first; the visual slide deck can be added after the structure has been reviewed.

The talk grows one user-directory example from plain values through modeling, missing data, errors, shared identity, protocols, and concurrency, then runs the prepared client and server on Ubuntu. The outline has one timed main route and optional reference material for deeper topics and project examples.

## Executable presentation

Open [`Package.swift`](Package.swift) in Xcode, or open this repository in VS Code on macOS or Ubuntu. The presentation is now **40 independent executable targets** in [`Presentation`](Presentation/README.md), with numbered product names and one forward sequence. Swift 6.4 or later is required.

Open the page's `main.swift`, select its executable scheme in Xcode, and run. The same source runs from a terminal:

```bash
swift run 001-strings-and-interpolation
swift run 026-actor-reentrancy
swift run 027-actor-state-after-await
swift run 028-shared-tasks
swift run 031-property-wrappers-and-argument-parser Grace --json
```

The Swift launcher lists the pages or runs one by number:

```bash
swift run present
swift run present 28
swift run present 31 -- --help
```

The [page index](Presentation/README.md) links every source and command. VS Code launch configurations are provided for all 40 pages. The old playground has been removed; each executable runs in a fresh process, with output in the terminal or debugger console.

The WWDC Swift Tour supplies the teaching pattern: introduce a concrete need, reveal a small language feature, and show its effect. The user directory, personal examples, and Linux demonstration supply the content. Keep the source visible and reveal supporting declarations only when needed.

Pages 026–028 import the same [`EmojiServer`](Sources/EmojiSupport/EmojiServer.swift). Page 026 lets overlapping responses overwrite the cache; page 027 rechecks after `await`; page 028 stores one shared request task per URL. The simple server has no start barrier, so scheduling affects the number of requests on pages 026–027. Page 028 always shares one request among its four callers.

Page 018 demonstrates the constrained `Collection.uniqued()` extension. Page 031 is a working Argument Parser command, including generated help. Page 033 imports the actual `TalkKit` module. Pages 034–035 execute SwiftPM package/dependency inspection. Pages 036–039 launch real filtered Swift Testing runs, including repeated parameterized tests; intentional failures are made by editing the test expectation and then restoring it. These package/test pages need the source checkout and Swift toolchain available.

Page 032 introduces compile-time macros with `@Observable` and a console-only `withObservationTracking` example. It shows property-specific tracking, the callback before the first change, and the need to register again. `Observation` works on Linux without SwiftUI. Later testing pages revisit attached and freestanding macros with `@Test`, `#expect`, and `#require`.

```bash
swift run 032-macros-and-observation
```

Build, test, and run every presentation executable:

```bash
swift run check-presentation
```

On this Mac, use the selected Xcode toolchain with the documented temporary native-build fallback:

```bash
export SWIFT_BUILD_SYSTEM=native
xcrun swift run --build-system native present 28
xcrun swift run --build-system native check-presentation
```

The Swift launcher, package/test launchers, and maintenance checker use `xcrun swift` on macOS and `swift` on Linux. `SWIFT_BUILD_SYSTEM` is optional; leave it unset on Ubuntu. `SWIFT_BUILD_PATH` selects a build directory for commands launched by the presentation tools. For the initial `swift run`, also pass `--scratch-path "$SWIFT_BUILD_PATH"` or set SwiftPM's `SWIFTPM_BUILD_DIR` to the same path. The UTM demo VM uses guest-local build storage; see [its setup notes](docs/ubuntu-demo-machine.md#build-directory-on-the-ubuntu-vm). `SWIFT_PRESENTATION_ROOT` can point package/test launchers at a moved source checkout.

## Live demo package

The repository is also a Swift Package Manager project containing the same `User` model used in the numbered presentation examples. It has a reusable library, the original small executable, an actor-backed Hummingbird server, a dedicated Argument Parser client, and tests.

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

The package includes the six TalkKit tests and four subprocess tests covering large output, literal argument forwarding, failure diagnostics, and timeouts. The Swift presentation checker also runs each executable, its package/test launchers, and the Argument Parser example with arguments. All 40 current executables and the tests passed on macOS with Xcode’s Swift 6.4 toolchain in a temporary source copy after removing the standalone request/response-model page. On 2026-09-20, the current presentation also passed the complete checker in the official Swift 6.4 Linux ARM64 container, including Observation, package tests, launcher checks, and `swift-talk`. That full-package verification used `container run --memory 8G` after a build with default container resources was killed with status 137.

On Linux, compare an ordinary release build with one that statically links the Swift standard library:

```bash
swift run compare-linux-binaries
```

From this Mac, use the existing `swiftlinux` shell alias to run inside the `swift:6.4` container:

```bash
swiftlinux run --scratch-path .build/linux-launcher compare-linux-binaries --build-path /home/.build/linux-size
```

The alias mounts the current directory at `/home`. These paths keep Linux build products separate from macOS builds and preserve the comparison artifacts in `.build/linux-size/comparison` after the container exits. Plain `swift` runs the locally selected toolchain; it does not enter the container. Swiftly may select Swift 6.3 independently of Xcode, while `xcrun swift --version` checks the selected Xcode toolchain. The comparison executable itself requires Linux.

The Swift comparison command uses the standard Linux `file` and `ldd` tools directly, without a shell script. Binary inspection is best effort: the official `swift:6.4` container omits `file`, so the command reports that it is unavailable and continues with `ldd` and the artifact paths. It saves both binaries under `<build-path>/comparison`; use `--build-path` to choose the build directory.

The second executable still uses ordinary Linux system libraries; `--static-swift-stdlib` does not promise a completely static ELF.

The reproducible UTM/Ubuntu setup and pre-talk checklist are documented in [`docs/ubuntu-demo-machine.md`](docs/ubuntu-demo-machine.md).
