# Swift: one language for the whole stack

Presentation structure and speaker notes for programmers coming from other languages.

## Talk profile

- **Audience:** programmers who already know at least one other language; no prior Swift or Apple-platform experience assumed.
- **Goal:** give the audience a useful mental model of Swift and enough concrete examples to decide where it fits in their own work.
- **Suggested length:** 60–75 minutes, including a short live-coding segment and questions.
- **Central message:** Swift starts with approachable, readable syntax, then scales into a type-safe systems language for applications, services, command-line tools, WebAssembly, and increasingly constrained or embedded targets.
- **Teaching method:** begin with immediate feedback in Swift Playground on macOS, then move the same code into a SwiftPM project in VS Code on Ubuntu. The audience sees both the language and the development environments in action.

## Running order

1. Why another programming language?
2. First contact in Swift Playground: expressions, types, and compiler feedback
3. Value types and controlled mutation
4. Errors, optionals, enums, and safety
5. Code organization with modules and Swift Package Manager
6. Classes and reference semantics
7. Protocols, generics, extensions, and collection algorithms
8. The environment change: open the package in VS Code on Ubuntu
9. Concurrency: tasks, actors, and what can change across `await`
10. Extensibility and progressive disclosure
11. Native performance, Linux deployment, and binary size
12. Platforms, interoperability, and real projects
13. Open development, trade-offs, and takeaways

## Demonstration arc: two environments, one codebase

The talk should not introduce Swift only through finished slides. Let the audience watch the language respond to code, mistakes, and changes.

### Part one: Swift Playground on macOS

Open the prepared playground and grow from expressions into a small `User` model one concept at a time. Keep each example small enough that its result is immediately visible. The progression is a presentation-sized adaptation of [The Swift Programming Language — Language Guide](https://docs.swift.org/latest/documentation/the-swift-programming-language/): fundamentals first, then modeling, abstraction, memory, and concurrency.

Use the playground’s completion, diagnostics, result display, and console as part of the explanation. Deliberately trigger two or three useful compiler errors. The audience should see that the compiler participates in the design process.

Prepare each stage as a separate playground page or checkpoint. Live typing should demonstrate the tool without making the talk depend on flawless typing.

The prepared `SwiftLanguage Playground.playground` uses this page order:

1. First contact and immediate feedback
2. Immutable and mutable bindings; integer and floating-point families; `Bool`, `String`, `Character`; explicit conversion; and tuples
3. Optionals, unwrapping, and defaults
4. Operators, closed ranges, half-open ranges, and pattern matching
5. Unicode-correct strings and characters
6. Arrays, sets, and dictionaries
7. Control flow and `switch` patterns
8. Functions, argument labels, defaults, and tuple results
9. Closures and collection transformations
10. Enumerations, associated values, and exhaustive switching
11. Struct values and class identities
12. Stored and computed properties, plus mutating methods
13. Initialization, normalization, invariants, and failable initializers
14. Class inheritance, designated initialization, and convenience initialization
15. Optional chaining
16. Typed errors, pattern-matched recovery, and `defer`
17. Extensions
18. Protocols, protocol extensions, `some`, and `any`
19. Generic functions, containers, constraints, and subscripts
20. Collection value semantics and copy-on-write
21. Automatic Reference Counting, `weak`, and `deinit`
22. Borrowing, exclusive `inout` mutation, and the path toward `Span`
23. Structured concurrency with tasks, `async`, `await`, and `async let`
24. Actor isolation and `Sendable`
25. Actor reentrancy: observe the stale cache overwrite across `await`
26. Re-check actor state after suspension before committing a result
27. Typed regex literals, functional builders, and converted captures
28. `Codable` with `JSONEncoder` and `JSONDecoder`
29. Result builders and a small DSL, leading into Hummingbird’s route builder
30. The switch to Ubuntu, SwiftPM, Argument Parser, and the Hummingbird demo

The pages are intentionally finer-grained than slides. Skip pages when time is short; do not merge unrelated concepts into a page merely to reduce the page count.

### Part two: VS Code on Ubuntu

Move from experimentation to a normal project without changing the language or rewriting the model:

1. Open a prepared SwiftPM package containing the same `User` type.
2. Show `Package.swift`, the library, three executable products, test target, and pinned package dependencies.
3. Use the Swift extension’s completion, navigation, diagnostics, test integration, and debugger.
4. Run `swift build`, `swift test`, and `swift run swift-talk` in the integrated terminal.
5. Show the generated help from `swift-talk-client --help` and point out `@Option`, `@Flag`, and `@Argument`.
6. Start `swift-talk-server`, then list and create users with the dedicated client.
7. Point from Hummingbird’s result-builder route DSL to the shared Codable models and the `UserStore` actor.
8. Contrast the actor’s atomic create operation with the reentrant cache method that suspends at `await`.
9. Finish with the Linux release build and the static-versus-dynamic binary-size comparison.

The transition makes two points without a separate argument: Swift development does not require Xcode, and SwiftPM gives the Apple and Linux environments the same project boundary.

Use one model across both environments so the tool switch does not reset the audience’s mental context. The language should become more powerful as the example grows, while the domain remains familiar.

---

## 1. Why another programming language?

### Opening question

> What would you choose if you wanted the readability of a high-level language, the safety of a modern type system, and the deployment model of a native systems language?

### Establish the comparison frame

- For a C/C++ programmer: familiar control over data representation and native binaries, with more protection from common memory errors.
- For a Java/Kotlin programmer: optionals, protocols, value types, and native deployment instead of a mandatory garbage-collected virtual machine.
- For a Go programmer: simple executable deployment and approachable concurrency, with a richer type system and more expressive value modeling.
- For a Rust programmer: compile-time safety and performance are familiar goals; Swift reaches them with a different ownership and ergonomics trade-off.
- For a Python programmer: concise syntax and interactive development remain available, while the compiler and type system can provide much stronger guarantees.

### Swift’s origin and direction

- Introduced by Apple in 2014, then open-sourced in 2015.
- Started strongly associated with Apple platforms.
- Has grown into a general-purpose language for client applications, servers, command-line tools, WebAssembly, and embedded experimentation.
- It is still actively evolving: language proposals are discussed publicly through Swift Evolution.

Speaker note: avoid presenting Swift as “just the new Objective-C” or “only an iOS language.” The interesting question is how far one language can travel while keeping its safety and performance model coherent.

---

## 2. First contact in Swift Playground

### Begin with the development environment

Open Swift Playground on macOS before showing the syntax summary. Start with a blank playground, enlarge the editor and result areas for the projector, and run one expression. Then introduce the `User` model below through several small edits.

The purpose of this segment is to make the feedback loop visible:

- code completion while entering an API;
- inferred types and inline results;
- diagnostics at the line that violates a rule;
- the console for ordinary program output;
- rerunning the playground after a small change.

Speaker note: Apple’s WWDC24 session “A Swift Tour” uses a useful progression from values to errors, code organization, classes, protocols, concurrency, and extensibility. Follow that progression, but use Swift Playground for the exploratory first half and VS Code on Ubuntu for the package and server half.

### A small example

```swift
struct User: Codable, Sendable {
    let name: String
    let email: String?
}

func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }

    return "Hello, \(user.name) <\(email)>."
}
```

### What to point out

- Type inference keeps ordinary code short without making types disappear.
- `struct` gives a value type by default.
- `String?` makes the absence of an email explicit in the type.
- `guard` makes the failure path visible and leaves the success path unindented.
- `Codable` and `Sendable` express capabilities and concurrency intent through protocols.
- The same basic syntax can appear in an app, a server, a CLI, or a test target.

### Syntax tour

- `let` for immutable bindings; `var` for mutable bindings.
- Functions have labeled parameters by default, making call sites readable.
- Enums can carry data and support exhaustive pattern matching.
- Closures, extensions, generics, protocols, and error handling are part of the normal language rather than separate frameworks.

### Tuples: several values without inventing a type

```swift
func splitName(_ fullName: String) -> (first: String, last: String?) {
    let parts = fullName.split(separator: " ", maxSplits: 1).map(String.init)
    return (parts[0], parts.count > 1 ? parts[1] : nil)
}

let name = splitName("Grace Hopper")
print(name.first)

let (first, last) = name
```

- Tuple elements may be named and destructured.
- They are useful for small, local groupings and multiple return values.
- Use a struct when the value has lasting domain meaning, invariants, or behavior.

### Regex: parsing with typed captures

```swift
import RegexBuilder

enum TimeUnit: String {
    case milliseconds = "ms"
    case seconds = "s"
}

let measurement = Regex {
    TryCapture {
        OneOrMore(.digit)
    } transform: { Int($0) }

    ZeroOrMore(.whitespace)

    TryCapture {
        ChoiceOf { "ms"; "s" }
    } transform: { TimeUnit(rawValue: String($0)) }
}

if let match = "250 ms".wholeMatch(of: measurement) {
    let value: Int = match.output.1
    let unit: TimeUnit = match.output.2
    print(value, unit)
}
```

- First show the concise literal `/\d+/` with `matches(of:)` to find every occurrence.
- Then build the structured pattern with the functional `RegexBuilder` DSL.
- `TryCapture` performs validation and conversion while matching. A failed `Int` or `TimeUnit` conversion means the pattern does not match.
- The successful match contains an `Int` and `TimeUnit`, not two unvalidated strings; the explicit declarations above make that compile-time result visible.
- `wholeMatch(of:)` requires the entire input to conform, while `firstMatch(of:)` searches within larger text.

### `Codable` is not JSON

```swift
let user = User(name: "Ada", email: "ada@example.com")

let data = try JSONEncoder().encode(user)
let copy = try JSONDecoder().decode(User.self, from: data)
```

- `Codable` is the combination of `Encodable` and `Decodable`; it describes how a type participates in keyed or unkeyed encoding.
- JSON appears only because this example chooses `JSONEncoder` and `JSONDecoder`.
- The same model can use a property-list encoder or a third-party format without becoming a new model type.
- In the later server demo, the client and Hummingbird agree to represent these shared `Codable` values as JSON over HTTP.

### Result builders: ordinary syntax shaped into a DSL

```swift
let webpage = HTML {
    Head {
        Title("Swift for the whole stack")
    }

    Body {
        Heading1("Swift for the whole stack")
        Paragraph("One language, several environments.")

        UnorderedList {
            ListItem("macOS")
            ListItem("Linux")
        }
    }
}
```

- A result builder transforms the statements in a closure into a value.
- It enables Swift-native DSLs while preserving completion, types, and compiler diagnostics.
- SwiftUI view declarations and Hummingbird route declarations are practical examples.
- Begin with only the webpage declaration visible and run it to print the generated HTML.
- Ask what the syntax resembles, then scroll down to reveal `HTMLNode`, `Element`, and `@resultBuilder enum HTMLBuilder`.
- The builder’s `buildExpression`, `buildBlock`, and `buildOptional` methods explain expressions, multiple children, and `if` respectively.
- Later, reveal Hummingbird’s real `RouterBuilder` in Ubuntu and connect it back to the same language mechanism.

Speaker note: this reveal follows the teaching style of Apple’s WWDC21 session [Write a DSL in Swift using result builders](https://developer.apple.com/videos/play/wwdc2021/10253/): show the declarative call site first, then uncover the result-builder transformation that supports it.

---

## 3. Value semantics, copy-on-write, and ownership

### Arrays and dictionaries are value types

```swift
var original = ["modbus", "mqtt"]
var copy = original
copy.append("swift")

// original: ["modbus", "mqtt"]
// copy:     ["modbus", "mqtt", "swift"]
```

- Assignment communicates independent values.
- Mutation does not unexpectedly mutate another variable that received a copy.
- Arrays, dictionaries, strings, and many standard-library collections use copy-on-write (CoW).
- CoW avoids copying the storage until a mutation requires a unique buffer.

### Why this matters to programmers from reference-oriented languages

- Many APIs can pass data without defensive copying in user code.
- Immutable values are easier to reason about across layers and tasks.
- The language can offer value semantics without making every assignment expensive.

### The advanced end of the model

- Borrowing and consuming parameters make ownership and lifetime more explicit.
- `Span`-style views and non-owning access can reduce copies in performance-sensitive code.
- These features are evolving; present them as the direction of the language and verify the exact Swift version used for the talk.

Speaker note: this is a good place to explain that Swift is neither “everything is a pointer” nor “everything is copied immediately.” The source-level model is value-oriented; the implementation can optimize storage.

---

## 4. Errors, optionals, enums, and safety

### Safety is broader than “no crashes”

- No implicit conversion between unrelated numeric types.
- Optionals make “a value may be absent” explicit.
- `enum` and pattern matching model finite states directly.
- `Result` and `throws` make failure part of an API’s shape.
- Definite initialization catches uninitialized stored properties.
- Array and string APIs are bounds-checked.
- Access control, immutable bindings, and exhaustive switches constrain accidental states.
- Strict concurrency checking can turn data-race risks into compiler diagnostics.

### Optional values: compare the mental model

```swift
let port: Int? = configuration["port"]

if let port {
    startServer(on: port)
} else {
    startServer(on: 8080)
}
```

Contrast this with a nullable reference, a sentinel value, a thrown configuration error, or a Python dictionary lookup. The point is not that Swift has the only solution; it is that the absence is visible and composable.

### Enums model the state machine

```swift
enum ConnectionState: Sendable {
    case disconnected
    case connecting
    case connected(lastMessage: Date)
    case failed(ErrorMessage)
}
```

Demo idea: add a new state and show the compiler finding every switch that must be reconsidered.

### What Swift does not promise

- Unsafe code is still possible and necessary at some system boundaries.
- Compile-time safety does not prove business logic correct.
- Reference cycles, blocking I/O, excessive allocation, and bad protocols are still possible.
- Use tests, profiling, static analysis, and code review alongside the type system.

---

## 5. From a concrete model to packages and abstractions

### Progressive disclosure

1. Variables, functions, conditions, loops, and collections look familiar.
2. Structs, enums, optionals, errors, and protocols model real application domains.
3. Generics, associated types, result builders, macros, and extensions support reusable libraries.
4. Actors, strict concurrency, ownership features, low-level interop, and custom executors address demanding systems.

### A practical example of the layers

Start with:

```swift
func total(_ values: [Int]) -> Int {
    values.reduce(0, +)
}
```

Then generalize only when the problem asks for it:

```swift
func total<Value: AdditiveArithmetic>(_ values: [Value]) -> Value {
    values.reduce(.zero, +)
}
```

Teaching point: Swift lets a beginner write the first version, while the same language provides a path to highly reusable and specialized code.

### Code organization checkpoint

Move the `User` model from the playground into a Swift package only after the audience understands the concrete code.

- A module contains source files that build together.
- A package distributes one or more modules and records their dependencies.
- Use a library target for the model, an executable target for the client or server, and a test target for behavior.
- Swift Package Manager provides the common command-line workflow on macOS and Linux.

This is the first view of `Package.swift`. Return to the manifest later when discussing dependencies, resources, plugins, and release builds.

### Classes after value types

Introduce classes as the tool for identity and shared mutable state, after structs have established Swift’s value-oriented default.

- Assignment of a class instance shares a reference rather than an independent value.
- Automatic Reference Counting manages object lifetime without a tracing garbage collector.
- `weak` references break ownership cycles and therefore become optional.
- Inheritance exists, but protocols provide the more general abstraction mechanism used throughout Swift.

Use a simple `UserStore` class as the bridge to the later server example. Do not add concurrency yet. First establish why shared state sometimes needs identity.

### Protocols, extensions, and collection algorithms

Add a small protocol to code the audience already understands, then provide the conformance in an extension. Use `map`, `filter`, or `reduce` on the user collection before generalizing an algorithm with a generic constraint.

The sequence matters: concrete code first, reusable abstraction second. The audience sees the problem that the protocol or generic solves before meeting the syntax.

### Environment transition: VS Code on Ubuntu

Open the same example as a SwiftPM project in VS Code on Ubuntu. This is the moment when the talk changes from language exploration to project development.

Show the audience:

- the repository tree and `Package.swift`;
- SourceKit-LSP completion, navigation, and diagnostics through the official Swift extension;
- the test explorer and one breakpoint in the debugger;
- the integrated terminal running the same `swift build`, `swift test`, and `swift run` commands that work in CI;
- that the package contains ordinary files and does not depend on an Xcode project.

Keep a terminal-only backup ready. The important point is the portable SwiftPM workflow, while the editor demonstrates that Linux development still has completion, diagnostics, testing, and debugging support.

---

## 6. Concurrency without shared mutable state by default

### The problem

- Threads are easy to start and hard to reason about when state is shared.
- Locks, queues, callbacks, and “which thread owns this?” rules create accidental complexity.
- Data races are often intermittent and difficult to reproduce.

### Swift’s model

- `async`/`await` makes asynchronous control flow read like sequential code.
- Tasks provide structured units of asynchronous work.
- Actors isolate mutable state and serialize access to it.
- `Sendable` communicates which values may safely cross concurrency boundaries.
- Swift 6 language mode and strict concurrency checking move many race conditions into compile-time diagnostics.

```swift
actor Counter {
    private var value = 0

    func increment() {
        value += 1
    }

    func currentValue() -> Int {
        value
    }
}
```

### The difficult part: `await` means the world may have changed

Actors protect their isolated state from simultaneous access, but they do not make an entire asynchronous method an indivisible transaction.

- Synchronous code running on an actor runs to completion before another task can enter that actor.
- At every `await`, the task may suspend and the actor may run another task.
- When the original task resumes, the actor’s state may no longer match the assumptions made before the suspension.
- This is actor reentrancy: it prevents blocking and deadlock, but it requires deliberate state-machine design.

### Cache example: no data race, but still a logic bug

The naive image cache looks reasonable:

```swift
actor ImageCache {
    private var values: [URL: Data] = [:]

    func image(from url: URL) async throws -> Data {
        if let cached = values[url] {
            return cached
        }

        let downloaded = try await download(url)

        // Another task may have filled the cache while we were suspended.
        values[url] = downloaded
        return downloaded
    }
}
```

Two tasks can both observe a cache miss, both download the same URL, and then resume one after the other. The actor prevents the dictionary from being corrupted, but the later result can overwrite the earlier one. That is a logical race, not a low-level data race.

The smallest correction is to check the invariant again after the suspension:

```swift
let downloaded = try await download(url)

if let cached = values[url] {
    return cached
}

values[url] = downloaded
return downloaded
```

For a production cache, a better design may store an in-flight `Task` per URL so concurrent callers share one download. That design still needs explicit rules for cancellation, failures, expiry, and invalidation.

### The memorable rule

> `await` is not just “wait for a result.” It is a potential suspension point after which the world—and your actor’s state—may have changed.

Ask after every `await`:

- Which state did I inspect before suspending?
- Is that state still valid when I resume?
- Could another task have fulfilled, invalidated, replaced, or cancelled the work?
- Should I re-check, use a version/token, or represent the operation as an explicit state machine?

Reference the Apple session [Protect mutable state with Swift actors](https://developer.apple.com/videos/play/wwdc2021/10133/) and jump to approximately 9:02 for the image-cache example, 11:50 for the correction, and 12:08 for the reentrancy design guidance.

### Explain the trade-off

- Actors are not magic parallelism; they are an isolation boundary.
- An actor can still perform slow work or create logical deadlocks through bad design.
- `await` marks a possible suspension point and forces the caller to acknowledge it.
- Some low-level APIs still need careful synchronization and unsafe interop.

### Personal example

Use `scannerserver` to show actors in a real Linux-first service: scanner sessions, discovery, pairing, OCR jobs, and runtime coordination each have explicit ownership boundaries.

---

## 7. Native performance and deployment

### Why Swift can be fast

- Compiles to native machine code through LLVM.
- No mandatory JVM or JavaScript runtime for ordinary native executables.
- Deterministic reference counting and value semantics make memory behavior more explicit than tracing garbage collection.
- Generics and protocols can be specialized and optimized.
- Static linking is practical for small command-line and server binaries.
- The language exposes low-level integer types, pointers, SIMD, atomics, and C interfaces when needed.

### Make the claim carefully

- Swift can match or exceed C/C++ on suitable workloads, especially when abstractions specialize well and memory behavior is favorable.
- It is not automatically faster than C or C++.
- Benchmark the actual workload, compiler mode, allocator, I/O, and deployment target.
- The useful claim is “high-level code with a credible path to native performance,” not “Swift always wins.”

### My deployment example

`/Users/jolly/GitHub/hetzner-dyndns-cgi`:

- SwiftPM library plus a thin CGI executable.
- Builds Linux `amd64` and `arm64` release binaries using a containerized toolchain.
- The resulting Linux binaries include the Swift standard library and can be copied to a hoster without deploying a full Swift runtime.
- The same package contains reusable library logic, an executable, and tests.

### Live demo: build a Linux release binary

Use the project’s existing release script so the audience sees a real deployment path rather than a toy benchmark:

```sh
cd /Users/jolly/GitHub/hetzner-dyndns-cgi
./build-linux-static.sh
```

The script builds both architectures in Swift Linux containers. The essential command inside the container is:

```sh
swift build \
    -c release \
    --static-swift-stdlib \
    --jobs 1 \
    --scratch-path /tmp/hetzner-dyndns-build-amd64
```

Then it strips the executable and produces architecture-specific artifacts:

```text
hetzner-dyndns.amd64
hetzner-dyndns.arm64
```

Verify what was produced before deploying it:

```sh
file hetzner-dyndns.amd64
ldd hetzner-dyndns.amd64 || true
```

Explain the terminology precisely:

- `--static-swift-stdlib` statically links Swift’s standard library into the executable.
- This removes the need to install a matching Swift runtime on the hoster.
- It does **not** automatically guarantee that every system library is statically linked.
- `ldd` shows whether the binary still depends on shared libraries such as glibc.
- A completely static Linux ELF requires a compatible static system-library/toolchain setup, commonly involving musl, and every dependency must support that deployment model.

For the talk, the key deployment story is: compile in a reproducible Linux environment, inspect the resulting native ELF, copy the correct architecture to `cgi-bin`, and run it without installing Swift on the server.

Demo idea: show `swift build -c release`, run `file` and `ldd`, then compare the deployment shape with a JVM application or a Python service plus virtual environment.

### Binary size: static does not mean “the language is 50 MB”

The prepared talk package provides a small, repeatable live comparison. On the Ubuntu 24.04 ARM64 demo VM with Swift 6.4, its unstripped release executable measured **127 KB** with the normal dynamic Swift runtime and **9.6 MB** with `--static-swift-stdlib`. Both variants still linked dynamically against glibc and the usual C++/math support libraries. Run the checked-in comparison with:

```sh
./scripts/compare-linux-binaries.sh
```

This is the direct answer to “how small is it when libc remains dynamic?”: for this small concurrency-using program, roughly 10 MB when Swift is embedded but libc is shared, or roughly 127 KB when Swift is shared too. Exact numbers vary with Swift release, architecture, imports, optimization, stripping, and which APIs the program actually uses.

Measure the same program in three different deployment shapes. These numbers were collected from the `hetzner-dyndns-cgi` package with Swift 6.2.1 on Linux; all executables were stripped:

| Build | Executable size | What it means |
|---|---:|---|
| Minimal Swift Hello World with `--static-swift-stdlib` | ~5.9 MB | The Swift runtime alone does not require a 50 MB application. |
| `hetzner-dyndns` with `--static-swift-stdlib` | ~57 MB | The executable includes substantial Swift runtime, Foundation, networking, curl, TLS, and related code. |
| Dynamically linked `hetzner-dyndns` | ~147 KB | The executable is tiny, but it requires compatible Swift, Foundation, curl, TLS, and system `.so` libraries on the host. |

The current release script uses `--static-swift-stdlib`. Despite the script’s historical “static” name, `file` and `ldd` show that these artifacts are not completely static Linux ELF files: system and Foundation-related libraries remain dynamically linked. The 50–60 MB size is therefore mostly the cost of embedding the Swift and Foundation/networking stack, not libc.

Use this comparison to explain the deployment trade-off:

- **Dynamic linking:** smallest executable; the host or an accompanying library bundle must provide matching shared libraries.
- **Static Swift runtime:** convenient single-file deployment without installing Swift on the host; substantially larger executable.
- **Fully static Linux:** requires a compatible static toolchain and dependencies, commonly using musl; it improves portability but is not automatically smaller.

The size-oriented compiler setting is worth showing, but do not promise a large reduction. `-Osize` changed this service by only about 4 KB because the linked runtime and networking dependencies dominate its size. For a genuinely smaller artifact, change the dependency stack—especially Foundation networking—or accept shared-library deployment. Compressing the file only reduces transfer/storage size; it does not reduce the uncompressed executable size at runtime.

Suggested live comparison:

```sh
# Static Swift standard library
swift build -c release --static-swift-stdlib

# Dynamic Swift/Foundation/runtime comparison
swift build -c release

file .build/release/hetzner-dyndns
ldd .build/release/hetzner-dyndns
```

Reference: [Swift optimization tips](https://github.com/swiftlang/swift/blob/main/docs/OptimizationTips.rst), [Swift Static Linux SDK](https://www.swift.org/documentation/articles/static-linux-getting-started.html), and [Swift Core Libraries](https://www.swift.org/documentation/core-libraries/).

---

## 8. One language across many targets

### The practical target map

| Target | What to say | Status to communicate |
|---|---|---|
| iOS, macOS, watchOS, tvOS, visionOS | First-class Apple-platform integration and frameworks | Production |
| Linux | Server, CLI, containers, and SwiftPM packages | Production; platform support varies by distribution |
| Windows | Swift compiler, debugger, and SwiftPM support are available | Production support with platform-specific caveats |
| Android | Official Swift SDK enables cross-compilation and Android application development | Active and developing |
| FreeBSD / OpenBSD | SwiftPM has platform declarations and community ports/efforts exist | Verify toolchain/runtime status for the exact release |
| WebAssembly / WASI | Swift SDKs can build Wasm modules for portable runtimes | Active; current toolchain and host limitations apply |
| Embedded / bare metal | Embedded Swift targets small binaries and supports C/C++ SDK integration | Experimental subset; boards include Pico, STM32, ESP32, and nRF52840 examples |

### The important qualification

“Supports a platform” can mean different things:

- the compiler runs there;
- a program can be deployed there;
- SwiftPM works there;
- the standard library is complete;
- a framework ecosystem exists;
- a community port works for a specific release.

Always show the current Swift.org platform matrix rather than presenting one flat list of identical support levels.

### Full-stack story

- UI and device applications on Apple platforms.
- Network services and APIs on Linux.
- Command-line tools and scheduled jobs.
- Static binaries for constrained hosting environments.
- Shared domain models and protocol code across targets.
- WebAssembly and embedded targets where the runtime and SDK support the needed features.

---

## 9. Interoperability and the existing ecosystem

### Swift Package Manager: the project boundary

Swift Package Manager (SwiftPM) is not only a dependency downloader. It is the standard project and build model for Swift libraries, executables, tests, plugins, resources, and many command-line/server applications.

Show the audience the shape of a package manifest:

```swift
let package = Package(
    name: "Example",
    products: [
        .library(name: "ExampleCore", targets: ["ExampleCore"]),
        .executable(name: "example", targets: ["example"]),
    ],
    targets: [
        .target(name: "ExampleCore"),
        .executableTarget(name: "example", dependencies: ["ExampleCore"]),
        .testTarget(name: "ExampleCoreTests", dependencies: ["ExampleCore"]),
    ]
)
```

### What the manifest describes

- **Products:** what other packages or users consume: libraries and executables.
- **Targets:** compilation units with clear dependencies; a package can contain several libraries, tools, and test targets.
- **Dependencies:** versioned packages, often fetched from Git repositories.
- **Platforms:** supported deployment targets and minimum versions.
- **Resources:** JSON, images, templates, certificates, or other data bundled with a target.
- **Plugins and build settings:** code generation, formatting, linting, documentation, and target-specific compiler settings.

### The command-line workflow

```sh
swift package init --type executable
swift package resolve
swift build
swift test
swift run
swift build -c release --product example
```

Important teaching points:

- SwiftPM works from the command line and in CI; Xcode is useful but not required for package-based development.
- The same commands work on macOS and Linux, subject to the package’s declared platform support and dependencies.
- `Package.resolved` can record dependency revisions for reproducible application builds.
- The package boundary is also the unit used by the static Linux release build shown earlier.

### Typed command lines with Argument Parser

The dedicated HTTP client uses Apple’s Argument Parser package instead of manually indexing `CommandLine.arguments`:

```swift
@main
struct SwiftTalkClient: AsyncParsableCommand {
    @Option(name: .shortAndLong)
    var server = "http://127.0.0.1:8080"

    @Option var email: String?
    @Flag var json = false
    @Argument var name: String?

    mutating func run() async throws {
        // List users, or POST a new user when a name was supplied.
    }
}
```

Run `swift-talk-client --help` before opening the implementation. The generated usage text makes the payoff visible first: declarations supply parsing, validation, help, and shell-friendly error reporting. The client also demonstrates portable Foundation networking by conditionally importing `FoundationNetworking` on Linux.

### Hummingbird: result-builder routes and actor-owned state

```swift
let store = UserStore(seed: sampleUsers)

let router = RouterBuilder(context: BasicRouterRequestContext.self) {
    Get("/users") { _, _ in
        await store.allUsers()
    }

    Post("/users") { request, context -> Response in
        let input = try await request.decode(
            as: CreateUserRequest.self,
            context: context
        )
        let user = await store.create(input)
        return try context.responseEncoder.encode(
            user,
            from: request,
            context: context
        )
    }
}
```

This combines several earlier ideas in one small real program:

- `RouterBuilder` turns route declarations into Hummingbird’s typed router.
- Shared `Codable & Sendable` request and response values cross the client/server and concurrency boundaries.
- Concurrent handlers call a `UserStore` actor rather than mutating a shared dictionary directly.
- `create` contains no suspension point, so assigning an ID and inserting the user form one actor-isolated operation.
- Contrast that with the cache example: once an actor method itself reaches `await`, it must reconsider assumptions before committing state.

### SwiftPM in my projects

- `hetzner-dyndns-cgi`: library, CGI executable, and tests in one package.
- `modbus2mqtt`: reusable Modbus/MQTT library plus executable and container release builds.
- `sma2mqtt`: executable, library, resources, tests, and networking dependencies.
- `scannerserver`: multiple executables, a reusable core target, resources, tests, and Linux-first deployment.

This is the bridge from language features to engineering practice: the compiler checks the code, while SwiftPM describes how the code is assembled, tested, reused, and shipped.

### C and C++

- C interoperability is a core strength: headers can be imported into Swift modules.
- Swift can call POSIX APIs, system libraries, vendor SDKs, and existing C libraries.
- C++ interoperability is being expanded; check the exact toolchain and library boundary before promising seamless use of arbitrary C++.
- Embedded Swift is designed to integrate with C/C++ SDKs and drivers.

### Java and Kotlin

- Java interoperability is an active area of Swift development, including tooling for calling Java from Swift.
- Kotlin/Android integration has multiple layers: Swift can target Android, while Kotlin remains the native language for much of the Android ecosystem.
- Treat this as an integration opportunity, not as a claim that Swift replaces the Java/Kotlin toolchain everywhere.

### Swift package ecosystem and tooling

- Xcode is important on Apple platforms, but SwiftPM projects can be built from the command line and on Linux/Windows.
- SwiftNIO, Hummingbird, Vapor, ArgumentParser, logging, database, MQTT, and HTTP packages support server and systems work.
- SourceKit-LSP provides editor integration outside Xcode.

---

## 10. Real projects and demonstrations

### Apple: production beyond apps

- Apple’s Password Monitoring service was rewritten from Java to Swift.
- Apple reports multiple billions of requests per day, a 40% throughput increase, lower memory requirements, and improved scalability.
- This is a useful server-side case study, not proof that every rewrite should be in Swift.
- Keep APNs separate: APNs is a service Swift applications can call, and Swift has server-side APNs libraries; the Java-to-Swift migration example is Password Monitoring.

### My projects

#### `hetzner-dyndns-cgi`

- Tiny Linux CGI/static-binary deployment.
- Shows Swift outside GUI development and demonstrates library/executable/test separation.
- Talks to the Hetzner Cloud DNS API and preserves a small operational footprint.

#### `modbus2mqtt`

- Bidirectional Modbus TCP/RTU to MQTT bridge.
- Typed values, JSON device definitions, retry behavior, Linux `amd64`/`arm64` containers.
- Good example for protocols, Codable models, error handling, and long-running services.

#### `sma2mqtt`

- Discovers SMA solar devices using multicast, HTTP bootstrap, UDP polling, metadata, and MQTT publication.
- Good example for networking, binary protocols, resources, actors, and package dependencies.

#### `scannerserver`

- Linux-first Swift service for ScanSnap acquisition, PDF assembly, OCR orchestration, and web control.
- Uses actors for long-lived runtime state and interoperates with native external tools.
- Good example of a substantial service that is not an Apple GUI application.

### Suggested live demo sequence

#### Act one: Swift Playground on macOS

1. Run an expression and show the result display.
2. Introduce `var` and `let`, then trigger a mutation diagnostic.
3. Build the `User` struct and demonstrate value semantics with a copied array.
4. Add an error enum, `throws`, and `do`/`catch`.
5. Use a dictionary lookup to introduce optionals and `if let`.
6. Add a protocol and extension after the concrete code is understood.

#### Act two: VS Code on Ubuntu

1. Open the prepared SwiftPM version of the same model.
2. Show the library, three executable products, tests, and pinned dependencies in `Package.swift`.
3. Build, test, run, and stop once at a breakpoint.
4. Run `swift-talk-client --help` to reveal the CLI generated from `@Option`, `@Flag`, and `@Argument`.
5. Start `swift-talk-server`; use the dedicated client to list users, add one, and print the JSON response.
6. Trace one request through the Hummingbird route DSL, shared `Codable` model, and `UserStore` actor.
7. Contrast the actor’s synchronous `create` operation with the reentrant cache method that suspends at `await`.
8. Build and inspect the `hetzner-dyndns-cgi` Linux binaries with `--static-swift-stdlib`, `file`, and `ldd`.

Keep prepared checkpoints for both acts. If live editing fails, switch to the next checkpoint and continue the explanation without changing examples.

---

## 11. Open development and active evolution

### Swift is developed in public

- The compiler, standard library, SwiftPM, SourceKit-LSP, and many libraries are open source.
- Swift Evolution proposals are discussed, revised, reviewed, accepted, implemented, and tracked publicly.
- The process gives programmers a place to understand why a feature exists, not only how to use it.

### What active development means for users

- New language modes can strengthen safety, especially around concurrency and ownership.
- Platform support can improve quickly but may be uneven across hosts and deployment targets.
- APIs and proposal details can change between toolchain versions.
- Pin toolchains and dependencies for production builds; read migration notes when upgrading.

### Good places to look

- Swift language book and API documentation.
- Swift Evolution proposals.
- Swift forums and the Server Work Group.
- Package repositories and their CI matrices.

---

## 12. Trade-offs and decision guide

### Swift is a good fit when

- You want one language across Apple clients and Linux services.
- Native deployment, memory footprint, and startup time matter.
- You want strong compile-time modeling without giving up approachable syntax.
- You need C integration or a gradual path from existing system libraries.
- You are willing to track an active language and package ecosystem.

### Look carefully before choosing Swift when

- Your target platform has no maintained Swift toolchain or runtime.
- You depend on a very mature ecosystem that exists only for another language.
- Your organization cannot support compiler/toolchain upgrades.
- Your team needs a specific JVM, .NET, Python, or JavaScript framework with no credible Swift equivalent.
- You need stable embedded support today and the required Embedded Swift feature is still experimental.

### The honest summary

Swift is not “easy Rust,” “native Kotlin,” or “modern C++.” It has its own balance:

- strong safety defaults;
- expressive value-oriented modeling;
- native performance and deployment;
- structured concurrency;
- excellent Apple integration;
- increasingly credible server, cross-platform, WebAssembly, and embedded paths.

---

## 13. Closing takeaways

1. Swift is no longer only an Apple application language.
2. Safety is distributed through the type system, value semantics, error handling, and concurrency model.
3. Arrays and dictionaries behave as values while CoW keeps normal code efficient.
4. Actors, `Sendable`, borrowing, and spans show how the language scales toward systems work.
5. Swift can produce small native binaries and integrate with C/C++ and other ecosystems.
6. Platform support is broad but not uniform; distinguish production, community, and experimental support.
7. The best way to evaluate Swift is to build a small real project and measure its deployment and maintenance costs.

### Final question

> Which part of your current stack would benefit most from a language that keeps the convenience of application development while staying close to the machine?

---

## References to turn into slide links

### Swift project and language

- [About Swift](https://www.swift.org/about/)
- [Swift platform support](https://www.swift.org/platform-support/)
- [Swift Evolution](https://www.swift.org/swift-evolution/)
- [Swift documentation](https://www.swift.org/documentation/)
- [Swift Package Manager documentation](https://www.swift.org/documentation/package-manager/)
- [Swift Package Manager repository](https://github.com/swiftlang/swift-package-manager)
- [Swift Argument Parser](https://github.com/apple/swift-argument-parser)
- [Hummingbird](https://github.com/hummingbird-project/hummingbird)
- [A Swift Tour: Explore Swift’s features and design — WWDC24](https://developer.apple.com/videos/play/wwdc2024/10184/)
- [Write a DSL in Swift using result builders — WWDC21](https://developer.apple.com/videos/play/wwdc2021/10253/)
- [Swift Playground](https://developer.apple.com/swift-playground/)
- [Configuring VS Code for Swift development](https://www.swift.org/documentation/articles/getting-started-with-vscode-swift.html)
- [Official Swift extension for Visual Studio Code](https://marketplace.visualstudio.com/items?itemName=swiftlang.swift-vscode)

### Cross-platform and embedded

- [Swift SDK for Android](https://www.swift.org/documentation/articles/swift-sdk-for-android-getting-started.html)
- [Swift SDKs for WebAssembly](https://www.swift.org/documentation/articles/wasm-getting-started.html)
- [Embedded Swift](https://www.swift.org/embedded/)
- [Embedded Swift documentation](https://docs.swift.org/embedded/documentation/embedded/)
- [SwiftPM platform declarations](https://docs.swift.org/swiftpm/documentation/packagedescription/platform/)

### Concurrency and interoperability

- [Swift Concurrency documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/)
- [Protect mutable state with Swift actors — WWDC21](https://developer.apple.com/videos/play/wwdc2021/10133/)
- [Swift C++ interoperability](https://www.swift.org/documentation/cxx-interop/)
- [Swift Java interoperability](https://www.swift.org/documentation/articles/swift-java-interoperability.html)
- [SwiftNIO](https://github.com/apple/swift-nio)

### Production examples

- [Apple: migrating Password Monitoring from Java to Swift](https://www.swift.org/blog/swift-at-apple-migrating-the-password-monitoring-service-from-java/)
- [Apple: What’s new in Swift, WWDC25](https://developer.apple.com/videos/play/wwdc2025/245/)
- [Apple: setting up a remote notification server](https://developer.apple.com/documentation/usernotifications/setting-up-a-remote-notification-server)
- [Things Cloud on Swift server support](https://www.swift.org/blog/how-swifts-server-support-powers-things-cloud/)

### Personal project examples

- [`hetzner-dyndns-cgi`](https://github.com/jollyjinx/hetzner-dyndns-cgi)
- [`modbus2mqtt`](https://github.com/jollyjinx/modbus2mqtt)
- [`scannerserver`](https://github.com/jollyjinx/scannerserver)
- [`sma2mqtt`](https://github.com/jollyjinx/sma2mqtt)

## Preparation checklist for the next iteration

- [ ] Decide the exact talk duration and event context.
- [ ] Decide whether the next artifact should be Marp Markdown, PowerPoint, or another format.
- [ ] Choose one audience-facing live demo and one backup demo.
- [ ] Decide whether to demonstrate the existing `container`-based dual-architecture script or a shorter single-architecture command.
- [ ] Choose one `Package.swift` manifest to show and pre-resolve its dependencies before the talk.
- [x] Prepare the Swift Playground pages or checkpoints for values, errors, optionals, and protocols.
- [x] Add playground pages for tuples, regexes, Codable with JSON, and result-builder DSLs.
- [x] Prepare the Argument Parser client and actor-backed Hummingbird server.
- [x] Build the complete server/client package and run its five tests with the official Swift 6.4 Linux ARM64 toolchain.
- [ ] Prepare the matching SwiftPM package on the Ubuntu demo machine and verify the official Swift extension, debugger, and test explorer.
- [ ] Increase editor, result, terminal, and diagnostic text sizes for the projector.
- [ ] Keep terminal-only commands and completed source checkpoints ready as live-demo fallbacks.
- [ ] Capture current release/toolchain versions immediately before preparing slides.
- [ ] Verify current Android, WebAssembly, embedded, Java, and C++ interoperability status.
- [ ] Add diagrams for value semantics/CoW, actor isolation, and the platform map.
- [ ] Add benchmark numbers only after measuring a representative workload.
