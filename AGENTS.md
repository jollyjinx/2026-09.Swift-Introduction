---
name: swift-language-presentation
description: Guidance for maintaining the Swift language presentation outline and future presentation artifacts.
---

# Swift language presentation

## Source of truth

Edit `swift-language-presentation.md`. It is the current source of truth for the talk structure, audience framing, examples, demonstrations, and references. Generated slide decks, PDFs, and images are release artifacts and should not replace the outline.

Use the root SwiftPM package as the only runnable presentation. Its 40 numbered executable targets live in `Presentation/<number>-<feature>/main.swift`. The old Xcode playground was removed because its stale editor/output state made presenting unreliable. Do not regenerate it. Keep WWDC24’s Swift Tour as the progressive-disclosure anchor, Patrick’s examples, and the Linux demo.

`Package.swift` lists `presentationPages` in order and derives one product and target (`Page001` through `Page040`) per page. Keep this list, folder names, `Presentation/README.md`, and `.vscode/launch.json` aligned. `scripts/present.py` lists pages or runs one by number. `scripts/check-presentation.py` verifies the manifest mapping, builds/tests the package, and runs every page. It uses the selected Xcode Swift on macOS and `swift` on Linux. Optional `SWIFT_BUILD_SYSTEM` and `SWIFT_BUILD_PATH` settings propagate to SwiftPM commands launched by the presentation.

The root package also contains the prepared `TalkKit`, `swift-talk`, `swift-talk-server`, `swift-talk-client`, and `TalkKitTests` targets. Keep the Hummingbird router and Argument Parser client small enough to explain on stage, and align the shared Codable models with the outline.

Each page is independently runnable on macOS and Ubuntu. Keep projected code concise, use ordinary comments, and introduce new code before supporting declarations. Async pages call `await demo()` or `try await demo()` at the top level in `main.swift`; never add PlaygroundSupport or semaphore-based entry points. The HTML result-builder page shows its call site before implementation.

## Page naming and testing examples

Use recognizable Swift terminology for folder names and headings. Page 031 runs a real Argument Parser command with name and JSON arguments; page 033 imports the real `TalkKit` module. Pages 034–035 invoke package inspection; pages 036–039 invoke filtered `swift test` commands using `PresentationTools.runSwift`. Keep Testing imports/macros inside test targets, with clearly labeled excerpts in the presentation. The subprocess helper inherits terminal streams, uses the source checkout as its working directory, and propagates test failure exit status. Page 038 includes three repetitions. Page 037 describes editing and restoring an expectation; never leave an intentional failure in checked-in tests.

Page 018 demonstrates `extension Collection where Element: Hashable` and the WWDC-style `uniqued()` implementation. Its `Set` conversion does not preserve input order; sorting only makes output predictable.

Pages 026–028 import one shared implementation from `Sources/EmojiSupport/EmojiServer.swift`. Preserve the simple animal sequence, decreasing delays, and presenter-controlled print statements. Do not add a start barrier or waiter continuations. Four callers on pages 026–027 may start fewer than four server requests depending on scheduling. Page 026 permits overwrites; page 027 rechecks after awaiting and keeps the first stored response. Use a fresh cache for each run.

Page 028 stores a `Task<String, Error>` per URL before suspension. The task manages its waiters and retains the completed result. Only its creator removes failures for retry; a caller's cancellation does not cancel the shared task. Four callers make one request. The package’s separate `UserCache` remains the shared-model regression example.

## Audience and tone

- Aim the talk at programmers who already know another language.
- Explain Swift by comparing concepts with familiar language families such as C/C++, Java/Kotlin, Go, Rust, and Python.
- Introduce simple syntax before advanced features; use progressive disclosure.
- Distinguish stable production capabilities from experimental or evolving features.
- Keep performance claims tied to workload-specific measurements.

## Content checks

- Prefer primary sources from Swift.org, Apple Developer Documentation, Swift Evolution, and project repositories.
- When describing platform support, check the current Swift.org platform matrix and identify whether support is development, deployment, community, or experimental.
- The Apple Java-to-Swift example is the Password Monitoring backend. Do not describe it as an APNs migration.
- Preserve the personal project examples and verify their current README/package details before turning the outline into demos.
- Run `swift build`, `swift test`, and `swift run swift-talk` after changing the live demo.
- Exercise `swift-talk-server` with `swift-talk-client` after changing routes, Codable models, arguments, or the `UserStore` actor.
- Build the complete package with an official Linux Swift toolchain after changing server or client code.
- Run `scripts/compare-linux-binaries.sh` on Linux when changing the binary-size demonstration.
- Run `python3 scripts/check-presentation.py` after changing the presentation or its package wiring. It builds and runs all 40 executables and tests. Use the same check with an official Swift Linux toolchain for portability changes. Keep intentional compiler errors commented out so the full package builds.

## Local build verification

On 2026-09-20, the default SwiftPM `swiftbuild` engine failed to sign generated SwiftNIO bundles under this Documents checkout because Finder metadata was attached to them. Removing the two bundles’ `com.apple.FinderInfo` attributes did not survive the next build. `xcrun swift build --build-system native`, `xcrun swift test --build-system native`, and `xcrun swift run --build-system native swift-talk` passed, including all six tests and the four cases of the parameterized greeting test. The parameterized test also passed with three repetitions, and the intentional failure/correction example was verified in a temporary package. This is a temporary local verification fallback: SwiftPM marks the native engine deprecated. Keep the ordinary Ubuntu commands in the presentation, and do not disable signing or change package sources to mask this local metadata issue.

The executable migration was verified on macOS and in the official `swift:6.4` Ubuntu 26.04 ARM64 image: all 40 executables, six package tests (including four parameterized cases), CLI argument parsing, and the original `swift-talk` passed. A separate intentionally failing fixture verified that page 037 propagates the test runner’s nonzero status. The disposable Linux image needed Python 3 installed for the verification script.

## Future rendering

If this outline becomes a Marp deck, keep the Markdown source as the source of truth, separate slides with `---`, and render with HTML enabled when structural HTML is used. Inspect every rendered slide for overflow and unreadably small text.
