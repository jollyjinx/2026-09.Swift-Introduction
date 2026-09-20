---
name: swift-language-presentation
description: Guidance for maintaining the Swift language presentation outline and future presentation artifacts.
---

# Swift language presentation

## Source of truth

Edit `swift-language-presentation.md`. It is the current source of truth for the talk structure, audience framing, examples, demonstrations, and references. Generated slide decks, PDFs, and images are release artifacts and should not replace the outline.

Use exactly one presentation playground: `SwiftLanguage Playground.playground`. Its 40 numbered pages form one forward sequence. Use WWDC24’s Swift Tour as an anchor for progressive disclosure, not as a template to reproduce or a reason to create separate teaching artifacts. Keep Patrick’s examples and Linux demonstration. Introduce a feature when the example creates a need for it, and place deeper material beside its prerequisites. Keep intermediate teaching sketches clearly distinguished from the prepared package, especially input validation and ID-bearing records.

The repository root is also the prepared SwiftPM live demo. Keep the `TalkKit` library, `swift-talk`, `swift-talk-server`, `swift-talk-client`, and `TalkKitTests` targets small enough to explain on stage. `swift-talk-server` uses Hummingbird and a result-builder router; `swift-talk-client` uses Argument Parser and Foundation networking. The shared Codable models and actor examples should remain aligned with the snippets in the presentation outline.

Keep each playground page independently runnable, concise enough to project, and limited to prompts rather than speaker prose. End the presentation by moving the model into the Ubuntu SwiftPM demo. Maintain the explicit page list in `contents.xcplayground` and the previous/next links. New code goes first; repeated declarations go below “Supporting Declarations.” Per-page `Sources` holds prepared async execution scaffolding. The HTML result-builder page reveals its implementation below its call site. The Argument Parser page is explicitly a package preview, not a playground dependency or replacement parser.

## Page naming and testing examples

Use recognizable Swift terminology for page filenames and headings: Protocols, Generics, Actors, Sendable, and Swift Package Manager. Write short declarative explanations instead of rhetorical questions or vague titles such as “A Capability.” Pages 034–035 present SwiftPM, pages 036–039 present Swift Testing, and page 040 begins the Ubuntu demo. Testing and manifest examples are clearly labeled package excerpts; the playground does not pretend to run the Swift Testing runner. Keep the test excerpts synchronized with `Tests/TalkKitTests/TalkKitTests.swift`, including parameterized cases. Intentional expectation failures are presentation steps and must never remain enabled in the checked-in tests.

Page 018 demonstrates `extension Collection where Element: Hashable` and the WWDC-style `uniqued()` implementation. Preserve the distinction between adding conformance and adding methods. Its `Set` conversion does not preserve input order; sorting in the demonstration only makes output predictable.

Pages 026–028 use identical copies of the simple offline `EmojiServer.emoji(for:)` helper in per-page Sources. Return 🐧, 🐭, 🐻, and 🦁 for successive requests, delaying responses by 200, 100, 0, and 0 ms. Do not add a start barrier or waiter continuations to the server. Pages 026–027 launch four callers, but the number of actual server requests depends on scheduling: a fast response can populate the cache before another caller starts. Page 026 demonstrates overlapping responses overwriting the cache; page 027 rechecks after awaiting and keeps the first stored response. Use a fresh cache for each demo run. The package’s separate `UserCache` remains the shared-model regression example.

Page 028 stores shared `Task<String, Error>` requests per URL before suspension. Successful completed tasks cache their result; only the creator removes failures to permit retry. The cache owns the shared task, so individual caller cancellation does not cancel it. Four callers make exactly one server request. Keep this distinct from page 027’s potentially redundant requests and post-await recheck.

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
- Run `python3 scripts/check-playgrounds.py` after changing playground pages. It checks that there is exactly one playground and type-checks all its pages in Swift 6 mode, including per-page Sources as separate modules. Keep intentional compiler errors commented out so the complete playground runs cleanly. Exercise changed examples to check their visible output; command-line async checks must await the demo entry point because the PlaygroundSupport runner requires Xcode’s host.

## Local build verification

On 2026-09-20, the default SwiftPM `swiftbuild` engine failed to sign generated SwiftNIO bundles under this Documents checkout because Finder metadata was attached to them. Removing the two bundles’ `com.apple.FinderInfo` attributes did not survive the next build. `xcrun swift build --build-system native`, `xcrun swift test --build-system native`, and `xcrun swift run --build-system native swift-talk` passed, including all six tests and the four cases of the parameterized greeting test. The parameterized test also passed with three repetitions, and the intentional failure/correction example was verified in a temporary package. This is a temporary local verification fallback: SwiftPM marks the native engine deprecated. Keep the ordinary Ubuntu commands in the presentation, and do not disable signing or change package sources to mask this local metadata issue.

## Future rendering

If this outline becomes a Marp deck, keep the Markdown source as the source of truth, separate slides with `---`, and render with HTML enabled when structural HTML is used. Inspect every rendered slide for overflow and unreadably small text.
