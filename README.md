# Swift: a language for the whole stack

Presentation notes for introducing Swift to programmers who already use other languages.

The current source is [`swift-language-presentation.md`](swift-language-presentation.md). It is an outline and content plan first; the visual slide deck can be added after the structure has been reviewed.

The talk connects Swift’s safety, value semantics, concurrency model, native performance, interoperability, and platform reach with practical examples from Apple and Patrick’s own server, embedded-adjacent, networking, and automation projects.

## Xcode playground

Open [`SwiftLanguage Playground.playground`](SwiftLanguage%20Playground.playground) for the first half of the talk. Its 27 independently runnable pages follow a presentation-sized version of the Swift Language Guide’s progression: fundamentals, modeling, abstraction, memory, ownership, and concurrency. The final page cues the switch to the Ubuntu SwiftPM project.

## Live demo package

The repository is also a Swift Package Manager project containing the same `User` model used in the playground part of the talk. It has a reusable library target, a small executable, and tests, including a deterministic actor-reentrancy example.

```bash
swift build
swift test
swift run swift-talk
```

On Linux, compare an ordinary release build with one that statically links the Swift standard library:

```bash
./scripts/compare-linux-binaries.sh
```

The second executable still uses ordinary Linux system libraries; `--static-swift-stdlib` does not promise a completely static ELF.

The reproducible UTM/Ubuntu setup and pre-talk checklist are documented in [`docs/ubuntu-demo-machine.md`](docs/ubuntu-demo-machine.md).
