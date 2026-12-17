---
name: swift-language-presentation
description: Guidance for maintaining the Swift language presentation outline and future presentation artifacts.
---

# Swift language presentation

## Source of truth

Edit `swift-language-presentation.md`. It is the current source of truth for the talk structure, audience framing, examples, demonstrations, and references. Generated slide decks, PDFs, and images are release artifacts and should not replace the outline.

Use the root SwiftPM package as the only runnable presentation. Its 40 numbered executable targets live in `Presentation/<number>-<feature>/main.swift`. The old Xcode playground was removed because its stale editor/output state made presenting unreliable. Do not regenerate it. Keep WWDC24’s Swift Tour as the progressive-disclosure anchor, Patrick’s examples, and the Linux demo.

`Package.swift` lists `presentationPages` in order and derives one product and target (`Page001` through `Page040`) per page. Keep this list, folder names, `Presentation/README.md`, and `.vscode/launch.json` aligned. `swift run present` lists pages or runs one by number, using `Sources/PresentationRunner/Present.swift`. `swift run check-presentation` verifies the manifest mapping, builds/tests the package, and runs every page. It uses the selected Xcode Swift on macOS and `swift` on Linux. Optional `SWIFT_BUILD_SYSTEM` and `SWIFT_BUILD_PATH` settings propagate to SwiftPM commands launched by the presentation.

All repository tooling must be Swift. `PresentationCheck` implements verification, `LinuxBinaryComparison` builds the two release variants, and `PresentationTools` shares page discovery and direct subprocess execution. Do not reintroduce Python or shell helper scripts. Captured process output uses separate temporary files to avoid pipe-buffer deadlocks and keep JSON separate from diagnostics.

The root package also contains the prepared `TalkKit`, `swift-talk`, `swift-talk-server`, `swift-talk-client`, and `TalkKitTests` targets. Keep the Hummingbird router and Argument Parser client small enough to explain on stage, and align the shared Codable models with the outline.

Explain `CreateUserRequest` and the ID-bearing `UserRecord` within the client/server demo, where their roles are visible. Do not add a standalone request/response-model page without that context. Page 033 begins access control and modules; page 040 is the Linux demo.

Each page is independently runnable on macOS and Ubuntu. Keep projected code concise, use ordinary comments, and introduce new code before supporting declarations. Async pages call `await demo()` or `try await demo()` at the top level in `main.swift`; never add PlaygroundSupport or semaphore-based entry points. The HTML result-builder page shows its call site before implementation.

## Page naming and testing examples

Use recognizable Swift terminology for folder names and headings. Page 031 runs a real Argument Parser command with name and JSON arguments; page 033 imports the real `TalkKit` module. Pages 034–035 invoke package inspection; pages 036–039 invoke filtered `swift test` commands using `PresentationTools.runSwift`. Keep Testing imports/macros inside test targets, with clearly labeled excerpts in the presentation. The subprocess helper inherits terminal streams, uses the source checkout as its working directory, and propagates test failure exit status. Page 038 includes three repetitions. Page 037 describes editing and restoring an expectation; never leave an intentional failure in checked-in tests.

Page 018 demonstrates `extension Collection where Element: Hashable` and the WWDC-style `uniqued()` implementation. Its `Set` conversion does not preserve input order; sorting only makes output predictable.

Pages 026–028 import one shared implementation from `Sources/EmojiSupport/EmojiServer.swift`. Preserve the simple animal sequence, decreasing delays, and presenter-controlled print statements. Do not add a start barrier or waiter continuations. Four callers on pages 026–027 may start fewer than four server requests depending on scheduling. Page 026 permits overwrites; page 027 rechecks after awaiting and keeps the first stored response. Use a fresh cache for each run.

Page 028 stores a `Task<String, Error>` per URL before suspension. The task manages its waiters and retains the completed result. Only its creator removes failures for retry; a caller's cancellation does not cancel the shared task. Four callers make one request. The package’s separate `UserCache` remains the shared-model regression example.

Page 032 introduces macros with `@Observable` and a console-only `Observation` example. Keep it runnable on Linux without SwiftUI. `withObservationTracking` watches accessed properties and calls `onChange` once, before the first relevant mutation. Demonstrate an unread property's mutation and a second name mutation without additional callbacks. Observation does not supply actor isolation. Distinguish macros from property wrappers despite their shared `@` spelling; revisit `@Test`, `#expect`, and `#require` in the testing pages.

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
- Run `swift run compare-linux-binaries` on Linux when changing the binary-size demonstration.
- Run `swift run check-presentation` after changing the presentation or its package wiring. It builds and runs all 40 executables and tests. Use the same check with an official Swift Linux toolchain for portability changes. Keep intentional compiler errors commented out so the full package builds.

## Local build verification

On 2026-09-21, the UTM Ubuntu VM reproduced `.build/repositories already exists in file system` while building on the shared source mount, despite `.build` being invisible from host and guest. Moving build storage to `/home/jolly/.cache/swift-talk-build` allowed `present --help` and page 26 to build and run. `SWIFT_BUILD_PATH` alone does not redirect the initial SwiftPM command; `SWIFTPM_BUILD_DIR` does in the installed Swift 6.4 toolchain. Both variables are saved in the dedicated guest's `~/.bashrc`, and its VS Code user settings use the same local path. Fresh login-shell verification passed. See `docs/ubuntu-demo-machine.md`; do not put the guest's absolute path in shared VS Code settings. The underlying mount inconsistency has not been diagnosed.

The official `swift:6.4` image checked on 2026-09-20 includes `ldd` but omits the `file` package. Binary inspection in `compare-linux-binaries` is best effort: a missing inspection utility must not abort the completed builds, size report, remaining inspections, or artifact-path report. The missing-`file` failure was reproduced in that image, then the corrected comparison completed successfully and `ldd` confirmed that only the dynamic variant depended on Swift runtime shared libraries.

On 2026-09-20, local Swiftly configuration selected Swift 6.3.0, independently of the selected Xcode 27.2 beta toolchain (Swift 6.4). The shell aliases `swiftlinux` and `swiftonlinux` use `swiftcontainer`, mounting the current directory at `/home` in `swift:6.4`; plain `swift` does not invoke that container. Verify the caller's shell selection when diagnosing version mismatches: the agent shell can have a different PATH. The Linux comparison does not automatically start a container; README.md documents the explicit invocation with separate persistent Linux build paths.

On 2026-09-20, the default SwiftPM `swiftbuild` engine failed to sign generated SwiftNIO bundles under this Documents checkout because Finder metadata was attached to them. Removing the two bundles’ `com.apple.FinderInfo` attributes did not survive the next build. `xcrun swift build --build-system native`, `xcrun swift test --build-system native`, and `xcrun swift run --build-system native swift-talk` passed, including all six tests and the four cases of the parameterized greeting test. The parameterized test also passed with three repetitions, and the intentional failure/correction example was verified in a temporary package. This is a temporary local verification fallback: SwiftPM marks the native engine deprecated. Keep the ordinary Ubuntu commands in the presentation, and do not disable signing or change package sources to mask this local metadata issue.

The original 40-page executable migration was verified on macOS and in the official `swift:6.4` Ubuntu 26.04 ARM64 image: all executables, six package tests (including four parameterized cases), CLI argument parsing, and the original `swift-talk` passed. A separate intentionally failing fixture verified that the test-failure page (now 037) propagates the test runner’s nonzero status.

The Swift-only tools were verified on macOS and official Swift 6.4 Ubuntu ARM64 before adding Observation: `check-presentation` passed the original 40 pages, the package tests, and launcher checks. Four subprocess regression tests cover large output, argument forwarding, failure status, and timeout termination. `compare-linux-binaries` built both release variants on Linux; both ran with identical output, and `ldd` confirmed that only the dynamic variant depended on Swift runtime shared libraries.

After adding the macros/Observation page on 2026-09-20, all 41 pages, package tests, launcher checks, and `swift-talk` passed with Xcode Swift 6.4 and the native build engine in `/private/tmp/swift-observation-verification`. The original checkout build stalled in `dsymutil` while CoreFoundation opened a directory; the temporary source copy avoided that stall. The final Observation page also ran directly with Swift 6 strict concurrency. Page folders, index links, and VS Code launch configurations were checked for agreement. Linux revalidation remains pending: container launches stalled before Swift started, both with the default initialization image fetch and with the cached 0.42.0 initialization image. Do not describe the new page as runtime-tested on Linux yet.

After removing the standalone request/response-model page on 2026-09-20, `check-presentation` passed all 40 current executables, package tests, launcher checks, and `swift-talk` in `/private/tmp/swift-observation-verification` with Xcode Swift 6.4 and the native build engine. Page folders, headings, index links, and VS Code launch configurations also agree. This revalidation was macOS-only.

Later on 2026-09-20, after fixing missing inspection tools in `compare-linux-binaries`, the complete `check-presentation` passed in the official `swift:6.4` Linux ARM64 image: all 40 current pages (including Observation), package tests, launcher checks, and `swift-talk`. This supersedes the pending Linux revalidation above. Use `container run --memory 8G` for the full build; the default-resource container's build was killed with status 137 while compiling dependencies. Verification used `SWIFT_BUILD_PATH=/home/.build/linux-launcher` and the matching outer `--scratch-path`; comparison artifacts are in `.build/linux-size/comparison`.

## Future rendering

If this outline becomes a Marp deck, keep the Markdown source as the source of truth, separate slides with `---`, and render with HTML enabled when structural HTML is used. Inspect every rendered slide for overflow and unreadably small text.
