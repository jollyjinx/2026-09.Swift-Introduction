# Swift: one language for the whole stack

Presentation structure and speaker notes for programmers coming from other languages.

## Talk profile

- **Audience:** programmers who already know at least one other language; no prior Swift or Apple-platform experience assumed.
- **Goal:** give the audience a useful mental model of Swift and enough concrete examples to decide where it fits in their own work.
- **Suggested length:** 60–75 minutes, including a short live-coding segment and questions.
- **Central message:** Swift starts with approachable, readable syntax, then scales into a type-safe systems language for applications, services, command-line tools, WebAssembly, and increasingly constrained or embedded targets.

## Running order

1. Why another programming language?
2. Swift in one page
3. Safety as a language design choice
4. Value semantics, copy-on-write, and ownership
5. Progressive disclosure: simple code first, powerful code when needed
6. Concurrency without sharing mutable state by default
7. Native performance and deployment
8. One language across many targets
9. Interoperability and the existing ecosystem
10. Real projects: from a tiny static binary to distributed services
11. How Swift is developed in the open
12. Trade-offs, decision guide, and takeaways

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

## 2. Swift in one page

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

---

## 3. Safety as a language design choice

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

## 4. Value semantics, copy-on-write, and ownership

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

## 5. Progressive disclosure: simple first, powerful later

### The learning curve is layered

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

### A small external-board demonstration

The important distinction is:

- **Firmware logic:** easy — a minimal LED blink can be roughly 10 lines of Swift.
- **Embedded build system:** medium to difficult — the board still needs a compiler target, startup code, linker configuration, SDK/HAL, and a way to create and flash the firmware image.
- **Reliable live demo:** easy only after the toolchain and board have been prepared and tested in advance.

Also, “Arduino board” does not identify one processor. A classic Arduino Uno/Nano uses an 8-bit AVR; other Arduino-branded boards use RP2040, STM32, or ESP32 chips. The MCU and its SDK determine whether Embedded Swift is a practical target.

### Recommended first board: Raspberry Pi Pico or Pico 2

For this presentation, use a Raspberry Pi Pico/Pico 2 with its onboard LED:

- Swift maintains an official `rpi-pico-blink-sdk` example.
- The example integrates Swift with the existing Pico C SDK through a bridging header.
- The Swift code calls the SDK’s GPIO functions, while CMake and the Pico SDK handle the firmware image and linker setup.
- The built `.uf2` file can be copied to the board’s USB mass-storage volume after entering BOOTSEL mode.
- The demo is visually immediate: edit the delay or blink pattern, rebuild, copy the UF2, and the board changes behavior.

Minimal firmware logic, simplified from the official example:

```swift
@main
struct Main {
    static func main() {
        let led = UInt32(PICO_DEFAULT_LED_PIN)
        gpio_init(led)
        gpio_set_dir(led, true)

        while true {
            gpio_put(led, true)
            sleep_ms(250)
            gpio_put(led, false)
            sleep_ms(250)
        }
    }
}
```

The audience should see that the Swift source is small, but also that the GPIO functions come from the C SDK. This demonstrates both Embedded Swift and Swift’s ability to reuse an existing embedded platform rather than pretending that the SDK disappears.

### Prepared build and flash sequence

The first setup requires a recent nightly Swift toolchain with Embedded Swift support, the Pico SDK, CMake/Ninja, and an Arm or RISC-V embedded toolchain. Prepare these before the talk and verify that the vendor’s ordinary C blink example works first.

The repeatable demo loop is:

```sh
cd swift-embedded-examples/rpi-pico-blink-sdk
export PICO_BOARD=pico
export PICO_SDK_PATH=/path/to/pico-sdk
export PICO_TOOLCHAIN_PATH=/path/to/arm-none-eabi-toolchain
cmake -B build -G Ninja .
cmake --build build
cp build/swift-blinky.uf2 /Volumes/RP2040
```

For a talk, keep one board already running, a known-good checkout, and a fallback prebuilt UF2. Do not spend the live presentation installing a nightly compiler or troubleshooting a board’s bootloader.

### What about ESP32 and Arduino?

| Board family | Minimal demo difficulty | Recommendation |
|---|---:|---|
| Raspberry Pi Pico / Pico 2 | Firmware 2/5; setup 3/5 | Best first live demo |
| ESP32-C3 / C6 / P4 | Firmware 2/5; setup 4/5 | Good second demo; use the ESP-IDF example and a RISC-V board |
| ESP32-S2 / S3 / original Xtensa ESP32 | Not currently a normal Embedded Swift target | Avoid for this talk |
| Classic Arduino Uno/Nano AVR | No straightforward current Embedded Swift path | Avoid as the first target |
| STM32 development board | Firmware 3/5; setup 4/5 | Good for a deeper bare-metal or MMIO talk |

Current Embedded Swift documentation identifies RISC-V ESP32 variants such as ESP32-C3, C6, and P4 as supported, while Xtensa-based ESP32 variants are not. The official ESP32 blink example also requires setting up ESP-IDF and uses `idf.py`, so it is a little more operationally involved than the Pico example.

If an Arduino-branded board contains an RP2040 or supported RISC-V ESP32, it may be usable as that underlying target, but the workflow is still the Embedded Swift/SDK workflow rather than an ordinary Arduino IDE sketch.

### Suggested progression for the demo

1. Blink the onboard LED using the vendor C SDK called from Swift.
2. Change the timing and rebuild the UF2 during the talk.
3. Add a Swift `enum` for `off`, `on`, and `error` patterns.
4. If time permits, add a button input or serial output.
5. Explain that the same Swift domain logic can be tested on macOS/Linux, while the thin GPIO boundary is target-specific.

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

1. Write and run a tiny Swift command-line program.
2. Add an enum or optional and let the compiler expose an invalid state.
3. Add a small actor and call it with `async`/`await`.
4. Show the naive image-cache actor, interleave two calls, and add the post-`await` cache check.
5. Show a SwiftPM package with library, executable, and tests.
6. Build and inspect the `hetzner-dyndns-cgi` Linux binaries with `--static-swift-stdlib`, `file`, and `ldd`.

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

### Cross-platform and embedded

- [Swift SDK for Android](https://www.swift.org/documentation/articles/swift-sdk-for-android-getting-started.html)
- [Swift SDKs for WebAssembly](https://www.swift.org/documentation/articles/wasm-getting-started.html)
- [Embedded Swift](https://www.swift.org/embedded/)
- [Embedded Swift documentation](https://docs.swift.org/embedded/documentation/embedded/)
- [SwiftPM platform declarations](https://docs.swift.org/swiftpm/documentation/packagedescription/platform/)
- [Official Embedded Swift examples](https://github.com/swiftlang/swift-embedded-examples)
- [Raspberry Pi Pico SDK blink example](https://github.com/swiftlang/swift-embedded-examples/tree/main/rpi-pico-blink-sdk)
- [ESP32-C6 blink example](https://github.com/swiftlang/swift-embedded-examples/tree/main/esp32-led-blink-sdk)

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
- [ ] Select and obtain a Raspberry Pi Pico/Pico 2 board for the embedded demo.
- [ ] Prepare a nightly Embedded Swift toolchain, Pico SDK, CMake/Ninja, and embedded compiler before the event.
- [ ] Verify the C blink example, Swift blink build, UF2 flashing, and a prebuilt fallback image.
- [ ] Capture current release/toolchain versions immediately before preparing slides.
- [ ] Verify current Android, WebAssembly, embedded, Java, and C++ interoperability status.
- [ ] Add diagrams for value semantics/CoW, actor isolation, and the platform map.
- [ ] Add benchmark numbers only after measuring a representative workload.
