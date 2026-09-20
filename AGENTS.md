---
name: swift-language-presentation
description: Guidance for maintaining the Swift language presentation outline and future presentation artifacts.
---

# Swift language presentation

## Source of truth

Edit `swift-language-presentation.md`. It is the current source of truth for the talk structure, audience framing, examples, demonstrations, and references. Generated slide decks, PDFs, and images are release artifacts and should not replace the outline.

The repository root is also the prepared SwiftPM live demo. Keep the `TalkKit` library, `swift-talk`, `swift-talk-server`, `swift-talk-client`, and `TalkKitTests` targets small enough to explain on stage. `swift-talk-server` uses Hummingbird and a result-builder router; `swift-talk-client` uses Argument Parser and Foundation networking. The shared Codable models and actor examples should remain aligned with the snippets in the presentation outline.

`SwiftLanguage Playground.playground` is the Xcode presentation path. Keep each page independently runnable, concise enough to project, and limited to prompts rather than speaker prose. Preserve its Swift Language Guide-inspired progression and numbered page order, and end by moving the same model into the Ubuntu SwiftPM demo.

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
- Type-check every playground page after changing it. Keep intentional compiler errors commented out so the complete playground runs cleanly.

## Future rendering

If this outline becomes a Marp deck, keep the Markdown source as the source of truth, separate slides with `---`, and render with HTML enabled when structural HTML is used. Inspect every rendered slide for overflow and unreadably small text.
