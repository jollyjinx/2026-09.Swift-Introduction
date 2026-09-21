# Swift: one language for the whole stack

Presentation structure and speaker notes for programmers coming from other languages.

## Talk profile

- **Audience:** programmers who already know at least one other language, with no Swift or Apple-platform experience assumed.
- **Goal:** let the audience read a small Swift program and understand why its language features appear.
- **Length:** 64 minutes of prepared material plus 3–11 minutes for questions or selected detours.
- **Through-line:** grow a `User` value into a model shared by a command-line client and a Linux HTTP service.
- **Environments:** present the numbered SwiftPM executables in Xcode or VS Code on macOS or Ubuntu; finish with the client/server demo in the same package.

## Teaching reference and diagnosis

The reference is [A Swift Tour: Explore Swift’s features and design, WWDC24](https://developer.apple.com/videos/play/wwdc2024/10184/). Its chapter sequence runs from values (1:32), through errors and optionals (4:26), organization (9:47), classes (11:58), protocols (14:06), concurrency (18:33), and extensibility (23:13). The supplied YouTube timestamp, 1:26, sits just before the value-type introduction. This review used Apple’s transcript and code examples for that same session.

My reading of its teaching technique: keep a recognizable application in view, expose a limitation, make a small change, and show the consequence. Use that technique as the anchor for our own presentation, retaining the user-directory example, personal projects, and Linux demo. The order below adapts it to the language-example-to-client/server transition.

The previous outline weakened that progression in four places:

- The first `User` declaration already required structs, optional types, protocols, and concurrency terminology. Its greeting also required function syntax and `guard let`.
- “First contact” continued straight into tuples, typed regex captures, JSON encoding, and a result-builder DSL.
- The running order, numbered chapters, executable inventory, and later demo sequence described different routes through the material.
- The examples kept changing domains: users, a connection state machine, a numeric total, a counter, an image cache, and HTML.

The presentation lives in one Swift package with 40 numbered executable targets under `Presentation/`, with one consecutive route. The numbered sections below explain that route. Deeper examples are placed beside their prerequisites in the same package; the Markdown appendices are preparation notes. The WWDC talk anchors the teaching method rather than prescribing our exact chapter list or examples.

## Running order and disclosure contract

| Section | Audience’s next question | New idea | Minutes |
|---|---|---|---:|
| 1 | What are we building? | A user directory and two environments | 2 |
| 2 | What does ordinary Swift look like? | Bindings, inferred types, interpolation | 4 |
| 3 | How do I group and use the data? | Structs, arrays, functions, a loop | 6 |
| 4 | What if data is missing or invalid? | Optionals, then enums and throwing functions | 6 |
| 5 | What if two callers need the same state? | Class identity and explicit initialization | 4 |
| 6 | How can this code serve more than one type? | Protocols, extensions, one generic, Codable | 7 |
| 7 | What if requests overlap? | Tasks, suspension, actors, Sendable | 7 |
| 8 | How do libraries make this expressive? | Result builders, property wrappers, macros and Observation | 6 |
| 9 | Can we build and test the same ideas on Linux? | SwiftPM, Swift Testing, the prepared server and client | 15 |
| 10 | What does shipping it involve? | Native deployment and one measured comparison | 4 |
| 11 | Where would I use it? | Personal examples, limits, and takeaways | 3 |

For each reveal: state the need, show the smallest code change, predict the result, then run it. Keep the previous checkpoint available. Present completed code only after its pieces have been introduced.

Use at most one substantial new language idea per reveal. A section may contain several reveals, but they should not appear on screen together for the first time. Introduce normal functions before closure shorthand, ordinary errors before typed throws, a concrete conformance before a generic constraint, and actor isolation before reentrancy.

Some standard-library names necessarily arrive before their full machinery: explain `: Error` as “this enum can be thrown” in section 4, then revisit the conformance syntax in section 6. That is the one explicit early protocol preview. Keep `Codable`, `Sendable`, `some`, and `any` out of the opening declaration.

For a 60-minute slot, shorten the deeper explanations of ARC, ownership, and reentrancy by seven minutes and keep three minutes for questions. For 75 minutes, add at most three minutes of depth and retain eight minutes for questions. Keep the SwiftPM and testing sequence: it shows how the examples become maintainable code.

---

## 1. The destination: a small user directory

Say what the audience will build before naming language features:

> We’ll represent a user, handle missing information, share the data between requests, and run a client and server on Linux.

Show a small diagram or terminal screenshot with `client → HTTP server → user directory`. Keep source code hidden for this preview. The successful request gives the audience a destination without requiring them to read the finished application.

Give Swift’s origin in one sentence: introduced by Apple in 2014, open-sourced in 2015. Save the platform matrix and comparisons with other languages until there is code to compare.

**Transition:** “Start with just the name we want to display.”

---

## 2. A value, a name, and immediate feedback

Open `Presentation/001-strings-and-interpolation/main.swift` at projector size and run `swift run 001-strings-and-interpolation`. Reveal these lines separately:

```swift
let name = "Ada"
print(name)
print("Hello, \(name).")
```

Explain `let`, then inferred `String`, then interpolation. The first screen has no user-defined type, annotations, or imports.

Next, use an integer to make assignment and mutation visible:

```swift
var count = 1
let savedCount = count
count += 1
print(count)       // 2
print(savedCount)  // 1
```

Temporarily attempt `savedCount += 1` and read the compiler diagnostic. Restore the runnable checkpoint immediately. Establish that `let` fixes a binding and `var` permits mutation; return to what that means for references in section 5.

Avoid a catalog of every numeric type, operator, or string API. The audience already knows how ordinary arithmetic works.

**Transition:** “A user will have more than a name. Let’s group the data.”

---

## 3. From individual values to a user

### Reveal 1: a struct

```swift
struct User {
    var name: String
}

var original = User(name: "Ada")
var copy = original
copy.name = "Grace"
print(original.name)  // Ada
print(copy.name)      // Grace
```

Introduce `struct`, a stored property, and construction. Then run the copy example. The temporary mutable property makes the effect observable; freeze the model once we reach the final data shape in section 4.

### Reveal 2: a collection of values

```swift
var users = [original]
var otherUsers = users
otherUsers.append(copy)
print(users.count)       // 1
print(otherUsers.count)  // 2
```

The same independent-value behavior applies to the array. Mention that copy-on-write can share backing storage until mutation requires separation, then return to observable behavior. Borrowing, `inout`, noncopyable values, and `Span` belong in a later performance discussion.

### Reveal 3: a named operation

```swift
func greeting(for user: User) -> String {
    return "Hello, \(user.name)."
}

for user in otherUsers {
    print(greeting(for: user))
}
```

Explain the parameter type, return type, and the `for:` call-site label. The loop makes use of the collection without requiring closures yet.

**Transition:** “Some users have an email address, and some do not. How do we represent that honestly?”

---

## 4. Missing information and rejected input

### Reveal 1: an optional property

Replace the previous struct with this next checkpoint:

```swift
struct User {
    let name: String
    let email: String?
}

let ada = User(name: "Ada", email: "ada@example.com")
let grace = User(name: "Grace", email: nil)
```

Make the stored fields immutable now that we use each `User` as a data value. Explain `String?` as either a string or absence. First show `if let` on its own:

```swift
if let email = ada.email {
    print(email)
} else {
    print("No email address")
}
```

Then replace `greeting(for:)` with the version used in `TalkKit`:

```swift
func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }

    return "Hello, \(user.name) <\(email)>."
}
```

`guard` is now a change in control flow around a familiar optional. Run the greeting for both users. Optional chaining and `??` can wait for a concrete call site that needs them.

### Reveal 2: a lookup that may find nothing

```swift
let usersByName = ["Ada": ada, "Grace": grace]
let found = usersByName["Margaret"]

if let user = found {
    print(greeting(for: user))
} else {
    print("User not found")
}
```

Introduce dictionary key/value syntax here. Its optional lookup result reuses the idea just learned. No new error mechanism is needed to represent an ordinary missing entry.

### Reveal 3: an operation that can reject input

A separate construction helper provides a small error-handling exercise:

```swift
enum UserInputError: Error {
    case emptyName
}

func makeUser(name: String, email: String?) throws -> User {
    guard !name.isEmpty else {
        throw UserInputError.emptyName
    }
    return User(name: name, email: email)
}
```

Reveal the enum first, then `throw` and `throws`, then the caller:

```swift
do {
    let user = try makeUser(name: "", email: nil)
    print(greeting(for: user))
} catch {
    print("Could not create user:", error)
}
```

The distinction is the API’s meaning: an optional lookup can produce no value, while a throwing operation reports why it failed. Both require the caller to account for the outcome. Associated error values and exhaustive `switch` recovery are optional expansions after this works.

**Presenter boundary:** `makeUser` is a teaching exercise in this outline. The checked-in service currently uses its own request model and does not enforce this helper’s validation rule. Do not claim the server rejects empty names unless that behavior is separately implemented and tested.

**Transition:** “We can pass independent user values around. The service also needs one directory that multiple callers can update.”

---

## 5. Shared identity has a different meaning

Keep the familiar `User` model and introduce a synchronous store sketch:

```swift
final class UserStore {
    private var users: [User]

    init(seed: [User]) {
        users = seed
    }

    func add(_ user: User) {
        users.append(user)
    }

    func allUsers() -> [User] {
        return users
    }
}

let store = UserStore(seed: [ada])
let sameStore = store
sameStore.add(grace)
print(store.allUsers().count)  // 2
print(store === sameStore)    // true
```

Reveal the class and initializer before the aliasing example. Explain `private` at the property it protects and `final` briefly as preventing subclassing. A `let` reference keeps the same object but does not freeze that object’s mutable properties.

Give ARC one sentence: references keep an instance alive, and releasing references allows reclamation when no strong ownership remains. Weak references, retain cycles, inheritance, and convenience initializers are optional follow-ups.

This is a single-caller teaching sketch. In section 7 the same store becomes an actor. The package’s store adds IDs and request/response types later.

**Transition:** “Our types are concrete so far. Now let’s describe a capability that more than one type can offer.”

---

## 6. Capabilities, reuse, and a format for the wire

### Reveal 1: a protocol attached to existing code

```swift
protocol Named {
    var name: String { get }
}

extension User: Named {}
```

Explain the requirement before showing the conformance. `extension` adds a capability to the existing declaration. Connect this syntax to the earlier `UserInputError: Error`.

### Reveal 2: a second concrete need, then a generic

A client submits a request to create a user. Show the small request type that also exists in `TalkKit`:

```swift
struct CreateUserRequest {
    let name: String
    let email: String?
}

extension CreateUserRequest: Named {}
```

Both users and requests need a display label. First show a concrete `label(for user: User)` returning `user.name`. Then replace it with:

```swift
func label<Value: Named>(for value: Value) -> String {
    return value.name
}

print(label(for: ada))
print(label(for: CreateUserRequest(name: "Margaret", email: nil)))
```

The generic constraint earns its place because two concrete types now use the same operation. Keep `some`, `any`, associated types, conditional conformances, and generic containers in the appendix. `Named` and `label` are teaching helpers, not an extra abstraction required by the service.

### Reveal 3: a constrained collection extension

Executable page 018 adds the WWDC-style `uniqued()` method to `Collection` after the audience has met protocols and generic constraints. Start with repeated user names and the need to remove duplicates:

```swift
extension Collection where Element: Hashable {
    func uniqued() -> [Element] {
        let unique = Set(self)
        return Array(unique)
    }
}

let names = ["Ada", "Grace", "Ada", "Margaret", "Grace"]
print(names.uniqued().sorted())
```

Explain the pieces in order: `Collection` is the protocol being extended; `Element` is its element type; `where Element: Hashable` makes the method available when the element type supports the hashing and equality needed by `Set`. The result is an array of the same element type. Run the same method on integer IDs to demonstrate reuse.

The conversion through `Set` does not preserve input order. The example sorts only for predictable output; `uniqued()` itself promises duplicate removal, not stable ordering. This extends the earlier protocol-conformance example into adding reusable behavior to standard-library collections.

### Reveal 4: a closure is an inline function

Return to a known user collection and the greeting function:

```swift
let greetings = [ada, grace].map { user in
    greeting(for: user)
}
print(greetings)
```

Relate this to the earlier loop and function. Name the closure parameter before optionally showing `$0`. Avoid introducing `map`, `filter`, `reduce`, generics, and shorthand in one expression.

### Further control over values

Executable page 020 shows borrowing and exclusive `inout` mutation after functions and collection operations are familiar. Use it when the audience wants to understand how value semantics supports more demanding code. It is a deeper view of the existing value model.

### Reveal 5: a standard capability with a practical payoff

Add serialization only after the audience knows what a conformance means:

```swift
import Foundation

extension User: Codable {}
```

In the same source file as the struct, Swift can synthesize this conformance from its stored properties. Then reveal the encoding call and run it:

```swift
let data = try JSONEncoder().encode(ada)
print(String(decoding: data, as: UTF8.self))
let decoded = try JSONDecoder().decode(User.self, from: data)
print(greeting(for: decoded))
```

Use the already introduced `do`/`catch` when demonstrating failure handling. Explain `User.self` as passing the type to the decoder. `Codable` combines `Encodable` and `Decodable`; the selected encoder determines the representation. JSON is the client/server agreement in our demo.

The package writes `Codable` directly on its model declarations. Show that these are two ways to express the same conformance, so the later file does not look like a different design.

**Transition:** “The wire format is ready. What happens when two requests touch the shared store at once?”

---

## 7. Requests can overlap

### Reveal 1: a task can suspend

Explain tasks as units of asynchronous work. Introduce `async` on a function and `await` at a call site as the possibility of suspension. An `await` does not itself promise a new thread or parallel execution. Use the prepared `demo()` function and its top-level `await` call in `main.swift`. The process remains alive until the awaited work completes.

### Reveal 2: the same store becomes an actor

Reopen the class from section 5. Two concurrent request handlers must not mutate its array without synchronization. Change `final class UserStore` to `actor UserStore`, leaving its methods synchronous internally.

Call it from the prepared async context:

```swift
await store.add(grace)
let users = await store.allUsers()
print(users.count)
```

Explain why calls across the isolation boundary now need `await`. The actor owns the mutable collection. Each method shown completes its isolated work without an internal suspension point.

### Reveal 3: values crossing the boundary

Add the checked conformance to our value model:

```swift
extension User: Sendable {}
```

Now `Sendable` has a purpose: these values can safely cross isolation boundaries. Our stored `String` and optional `String` values support that conformance. Keep the compiler’s concurrency checking enabled; never make the demonstration work by adding `@unchecked Sendable`.

The working checkpoint includes this explicit conformance before running the actor calls. An internal struct like this can also acquire implicit sendability from its stored properties, so do not rely on omitting the conformance to produce an error. For the live compiler demonstration, omit `await` from a cross-actor call, read the diagnostic, then restore it.

A short `async let` example can contrast overlapping child tasks with sequential awaits after the basic actor call is understood. Keep task groups, cancellation machinery, and executor details out of the main route.

### One limit to retain in the main talk

An actor prevents unsynchronized access to its isolated state. If an actor method itself suspends, other work can change that state before it resumes. State that limit in one sentence now; the four-caller emoji demonstration is available on pages 026–028, with preparation notes in Appendix B.

**Transition:** “The data and concurrency rules are in place. Libraries can now use those rules to offer compact APIs.”

---

## 8. Expressive APIs after ordinary code

### Reveal 1: a result-builder call site

Use executable page 029 for the small user-directory HTML declaration and generated output. Reveal its implementation further down the same page. Page 030 then applies result builders to typed regex captures. Explain that the library transforms the closure’s statements into a composed value. This is the one deliberate small example outside the user directory, chosen because the nested output is immediately visible.

Keep the implementation of `@resultBuilder`, the builder methods, and typed regex captures for optional discussion. In section 9, Hummingbird’s `RouterBuilder` provides the direct application to our service.

### Reveal 2: a property wrapper at its use site

Preview just these two stored properties from the prepared client:

```swift
@Flag var json = false
@Argument var name: String?
```

These declarations use Argument Parser. The annotations let the library supply parsing behavior for the familiar property types. Page 031 runs a small greeting command: show `--help`, pass a name, then add `--json`. The prepared HTTP client applies the same wrappers to network requests. Keep the wrapper implementation for optional library-author discussion.

### Reveal 3: a macro generates the repetitive code

The next need is to know when a shared user's name changes. Page 032 uses the `Observation` module:

```swift
import Observation

@Observable
final class UserProfile {
    var name = "Ada"
    var email: String?
}
```

`@Observable` is an attached macro: it generates Swift declarations and accessors at compile time, adding `Observable` conformance and property-access/change tracking. Expand the macro in the editor if useful. Compare this with syntax-tree macros in Rust; Swift macros work with parsed syntax, and their expansion is type-checked. This differs from C preprocessor text substitution. Using a supplied macro needs no custom macro target; writing one is an optional library-author topic.

### Reveal 4: observe a property without a UI framework

```swift
let user = UserProfile()

withObservationTracking {
    print("Name: \(user.name)")
} onChange: {
    print("The observed name is about to change")
}

user.email = "ada@example.com" // Was not read: no callback.
user.name = "Grace"            // Callback runs before the change.
print("Name: \(user.name)")
user.name = "Margaret"         // Register tracking again for another callback.
```

Tracking observes the properties accessed by the first closure. Its callback fires once, before the first relevant mutation; it is not a permanent subscription. Keep the callback's message independent of the new value. `@Observable` does not add actor isolation or make the model safe for concurrent mutation.

**Linux:** `Observation` and `@Observable` are part of the open-source Swift toolchain and work on Linux. This console example imports only `Observation`. SwiftUI is a separate Apple-platform framework that consumes Observation; Linux support for Observation does not imply SwiftUI support. Verify the runnable page with the talk's Swift 6.4 Linux toolchain.

Connect the spellings: an attached macro uses `@` (`@Observable`, later `@Test`); a freestanding macro uses `#` (later `#expect` and `#require`). An `@` alone does not identify a macro: `@Argument` is a property wrapper and `@MainActor` is an isolation attribute.

References: [Swift macros](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/macros/) and [SE-0395: Observation](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0395-observability.md).

**Transition:** “We have met the language constructs in the finished program. Let’s connect these examples to the complete client and server and run the same package on Linux.”

---

## 9. Swift Package Manager, Swift Testing, and the Linux demo

### Reveal 1: match the sketches to the prepared package

Open VS Code on Ubuntu and show the model before the whole repository. The pedagogical sketches above progressively approach these files; they are not a claim that every intermediate helper ships in the package.

| Familiar concept | Prepared implementation | Small addition to explain |
|---|---|---|
| `User` and `greeting(for:)` | `Sources/TalkKit/User.swift` | `public` exposes the library API; `Equatable` supports value comparisons in tests |
| A submission containing name and optional email | `CreateUserRequest` in `UserService.swift` | The same `Codable`, `Equatable`, and `Sendable` conformances |
| A user returned by the service | `UserRecord` in `UserService.swift` | A server-assigned integer ID; `Identifiable` describes that ID |
| One actor-owned directory | `UserStore` in `UserService.swift` | Records keyed by ID, an ID counter, and `create` rather than the sketch’s `add` |

Be explicit that `create` assigns an ID and inserts the record without suspending internally. Skip the convenience seed initializer’s `map`, key-path, and tuple details on first reading. They are implementation detail, not a fresh language chapter.

### Reveal 2: Swift Package Manager

Show the actual `Package.swift` and source tree once. A target builds a module, and the package connects the targets and external dependencies. `TalkKit` holds shared models, three executable targets use the library, and `TalkKitTests` verifies behavior. Introduce `public` versus the default `internal` only as needed to cross that module boundary.

Pages 034–035 show the directory layout, the target/product distinction, and the two steps for an external dependency: declare the package, then attach its product to the target that uses it. `Package.resolved` records selected revisions. Keep the short excerpts visible before opening the complete manifest on Ubuntu.

```sh
swift package describe
swift build
swift run swift-talk
```

### Reveal 3: Swift Testing and test iteration

Pages 036–039 show real examples from `Tests/TalkKitTests/TalkKitTests.swift`. Show the labeled test excerpt, then run the executable: it invokes the actual filtered `swift test` command. The implementation stays in the test target, and a failing test produces a failing process exit status.

1. Start with `greetingIncludesEmailWhenPresent`. Connect `@Test` (an attached macro) and `#expect` (a freestanding macro) to page 032, then run the selected test. `#expect` generates code that captures expression values for failure diagnostics.
2. Temporarily change the expected greeting to `"Hello, Ada."`. Rerun the test and inspect the actual/expected values in the failure. Restore `"Hello, Ada <ada@example.com>."` and rerun it successfully.
3. Open `greetingFormatsUsers`. `@Test(arguments:)` applies one test body to four paired inputs and expected outputs, covering present and absent email plus Unicode names. Add a row instead of copying the test body. Each case has separate diagnostics.
4. Contrast varying arguments with rerunning the same cases: use `--maximum-repetitions 3` to repeat the selected test run three times.
5. Show `createdUserCanBeReadBack`, an `async throws` test with its own actor. `try #require(users.first)` stops the test if its prerequisite is missing; subsequent `#expect` calls verify the record.

```sh
swift test --filter greetingIncludesEmailWhenPresent
swift test --filter greetingFormatsUsers
swift test --filter greetingFormatsUsers --maximum-repetitions 3
swift test --filter createdUserCanBeReadBack
swift test
```

Keep the checked-in tests passing. The deliberate failure is a temporary presenter edit to the expectation, not a production-code change. The actual test target contains the final examples, so the Ubuntu demo uses the same code as the presentation.

Reference: [Swift Testing](https://developer.apple.com/xcode/swift-testing), [parameterized tests](https://developer.apple.com/documentation/testing/parameterizedtesting), and [SwiftPM target definitions](https://developer.apple.com/documentation/packagedescription/target).

### Reveal 4: the client’s visible behavior

In two prepared terminals:

```sh
swift run swift-talk-client --help
swift run swift-talk-server
```

Then, with the server running, use the other terminal:

```sh
swift run swift-talk-client
swift run swift-talk-client Margaret --email margaret@example.com
swift run swift-talk-client --json
```

Open the client’s declaration after showing the help. `AsyncParsableCommand` supplies a framework entry point and `@main` selects it. Its `run() async throws` combines suspension and error propagation already introduced separately.

### Reveal 5: trace one create request

Follow a single request through the source instead of browsing every route:

1. The client encodes `CreateUserRequest` as JSON.
2. Hummingbird decodes it in the `Post("/users")` closure.
3. The handler awaits `store.create(input)` across the actor boundary.
4. The store assigns an ID and returns a `UserRecord`.
5. The handler encodes the response and the client displays it.

Now show the enclosing `RouterBuilder` with `Get` and `Post`. Identify the result-builder declaration, ordinary closures, `try`, `await`, and shared models as features the audience has already met.

Use [the server/client runbook](docs/server-client-demo.md) for operational commands and cross-machine fallback. The stage order comes from this outline. If live editing fails, switch to the completed checkpoint and continue with the same request.

**Transition:** “It runs on Linux. What do we actually ship?”

---

## 10. Native deployment, with a measured example

Run the prepared `swift run compare-linux-binaries` comparison, or show output captured from the same toolchain and machine if build time would break the flow. Explain the executable and its required shared libraries with `file` and `ldd`.

Use the already recorded talk-package measurements as historical evidence: on Ubuntu 24.04 ARM64 with Swift 6.4, the unstripped `swift-talk` release executable measured about 127 KB with the dynamic Swift runtime and 9.6 MB with `--static-swift-stdlib`. Label the toolchain and configuration and refresh the measurement for the event. These numbers describe `swift-talk`, not the Hummingbird server or every Swift program.

The audience should leave knowing the deployment trade-off: a small executable can rely on installed shared libraries; embedding Swift’s standard library increases its size and reduces that runtime dependency. System libraries can remain dynamic in either case.

Use `hetzner-dyndns-cgi` as a brief real deployment example. Keep its full build script, Foundation size discussion, `-Osize`, borrowing, and `Span` in the reference material. Do not open a second codebase during the main live sequence.

**Transition:** “This is the same shape as tools and services I already run.”

---

## 11. Where the example leads

Choose two personal examples for the closing three minutes. A useful pair is `modbus2mqtt` for typed networking data and `scannerserver` for a Linux service with actor-owned state. Keep `sma2mqtt`, `hetzner-dyndns-cgi`, and Apple’s Password Monitoring case study available in Appendix E.

Tie comparisons with familiar languages to the code just seen: independent struct/collection values, explicit absence and failure, checked capabilities, native executables, and isolated mutable state. Avoid replaying a feature inventory.

Close with three takeaways:

1. Start with concrete values and add language mechanisms when the problem needs them.
2. The type system makes important boundaries visible, including missing data, failure, and concurrent access.
3. The same model can travel from an interactive experiment to a client and Linux service.

Mention that deployment targets and library ecosystems differ in maturity. Consult the current Swift.org support matrix before displaying the optional platform table. Performance decisions need representative measurements; compiler checks still leave business logic to tests and review.

Final question: “Which small tool or service in your own stack would let you try this model?”

---

## Executable checkpoints

Open [`Package.swift`](Package.swift) in Xcode or the repository in VS Code. Follow the [numbered source index](Presentation/README.md). Each page has its own executable product and debugger configuration. Show its `main.swift` and run `swift run <number>-<feature>` or `swift run present <number>`. Introduce the need, reveal the code, predict the outcome, and run it. Familiar declarations appear under “Supporting Declarations.” Package inspection and test pages execute real SwiftPM commands.

| Story | Pages | Why the next feature appears |
|---|---|---|
| Values and modeling | 001–006 | A name becomes a struct, a collection, a function argument, and Unicode text |
| Missing information and failure | 007–012 | Email may be absent, a lookup may miss, and construction may reject input |
| Shared identity and lifetime | 013–014 | Callers share one mutable store; strong and weak references explain its lifetime |
| Capabilities and reuse | 015–021 | A request and user share a capability; constrained collection extensions remove duplicates, closures reuse behavior, ownership refines value handling, and Codable supplies a wire format |
| Concurrent requests | 022–028 | Suspension leads to actor isolation and Sendable, then child tasks, rechecking state, and sharing in-flight requests |
| Expressive libraries | 029–032 | HTML and regex builders, command-line property wrappers, and macros generating observable properties |
| Modules and packages | 033–035 | Access control, SwiftPM targets/products, and dependencies |
| Swift Testing | 036–039 | Assertions, failure diagnostics, parameterized cases, repetitions, and async tests |
| Linux demo | 040 | Build, test, and run the same package in Ubuntu |

All deeper material stays in this same package. Use ARC, ownership, reentrancy, and regex at the depth the audience and available time justify. The 64-minute timing above is the shorter version; allow the remaining time in a 75-minute slot for those deeper examples. This is one presentation, with no separate workbook to switch to.

Page 002 retains the numeric examples from the locally edited Types page, and page 005 retains its tuple examples. The Unicode, ARC, ownership, reentrancy, and regex material is consolidated from the original presentation beside its prerequisites. Duplicate introductory examples have been removed.

The async pages use top-level `await` without an Xcode-specific runner. Pages 026–028 import one `EmojiSupport` module. Page 029 presents its HTML declaration before revealing the implementation. Page 031 runs a real Argument Parser command with generated help and JSON output.

Introduce `CreateUserRequest` and `UserRecord` in the client/server demo where their roles are visible. Page 033 imports `TalkKit` and shows its public declarations as a library excerpt. Pages 034–039 run package inspection and real tests before the client/server handoff on page 040.

Run `swift run check-presentation` to build the package, run its tests, and execute all 40 pages on macOS or Ubuntu. Use `SWIFT_BUILD_SYSTEM=native` for the documented local Xcode beta fallback. The default Ubuntu commands need no build-system override.

Additional preparation:

- [x] Migrate the presentation to one Swift package with 40 consecutive executables.
- [ ] Rehearse the 64-minute main route once, timing sections 8 and 9 in particular.
- [ ] Keep two compiler demonstrations: mutation of a `let` value and a missing `await` at the actor boundary. Revert intentional errors after each reveal.
- [ ] Verify the Ubuntu editor, debugger, test explorer, and pre-resolved package dependencies.
- [ ] Keep completed checkpoints and a terminal-only fallback ready.
- [ ] Select optional detours before the talk instead of deciding to teach every feature live.
- [ ] Refresh platform status, dependency/toolchain versions, and binary measurements before rendering slides.
- [ ] Verify personal project README/package details before expanding those mentions into demonstrations.

---

## Appendix A. Optional syntax and expressive-library detours

These are reference demonstrations. They are not a continuation of “first contact.”

- Numeric families and explicit conversion: deepen page 002. Tuples follow functions on page 005, and Unicode follows on page 006. Ranges, sets, and pattern matching can be discussed as needed.
- Tuples: introduce after ordinary function results. Use a small literal tuple before parsing strings into tuple results.
- Associated enum values and exhaustive switches: extend the error exercise after basic throwing and catching works.
- Failable initialization, optional chaining, `defer`, and typed throws: deepen section 4 only when time permits.
- Inheritance, convenience initialization, `weak`, and `deinit`: deepen section 5 after identity is established.
- `some`, `any`, associated types, generic containers, and subscripts: deepen section 6 after one constrained function works.
- Borrowing, exclusive `inout` mutation, noncopyable values, and `Span`: connect to a measured ownership/performance need. Verify the exact feature and toolchain status before showing it.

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

## Appendix B. Actor reentrancy with an emoji request

Pages 026–027 use the WWDC image-downloader structure with a smaller payload: an animal emoji. `EmojiCache` caches one emoji per URL. Its awaited `EmojiServer.emoji(for:)` call stands in for an HTTP response and runs offline. All three pages import the shared `EmojiSupport` module. Each request to the animal endpoint returns another animal; the cache should keep the first stored response for that URL.

### The suspension point

```swift
actor EmojiCache {
    private var cache: [URL: String] = [:]
    private let server = EmojiServer()

    func emoji(for url: URL) async throws -> String {
        if let cached = cache[url] {
            return cached
        }

        let emoji = try await server.emoji(for: url)

        // Potential bug: the cache may have changed while suspended.
        cache[url] = emoji
        return emoji
    }
}
```

Show only the cache method first. All four calls request the same URL. They can each observe an empty cache before suspending. When they resume, each writes its response even if another call has already filled the cache.

### Four callers, overlapping requests

All three pages use the same simple `EmojiServer`. It selects an animal at the start of each request, then delays its response:

| Request arrival | Emoji | Response delay |
|---|---|---:|
| 1 | 🐭 | 300 ms |
| 2 | 🐻 | 100 ms |
| 3 | 🦁 | 0 ms |
| 4 | 🐧 | 0 ms |

There is no start barrier. The table describes successive server requests, not a promise that all four callers will start a request. A zero-delay response may fill the cache before the fourth caller enters, so request counts and returned animals can vary with scheduling.

Start four `async let` calls and await all four results. Request numbers in the output reflect arrival at `EmojiServer`, which need not match the lexical order of the `async let` declarations. The two zero-delay responses can finish in either order.

On page 026, inspect the returned emojis; enable the prepared print statements to follow requests and cache writes. Overlapping requests write their own responses even when another response has already filled the cache. With the intended delay ordering, the mouse response arrives last and overwrites the animal already stored. Actor isolation prevents a data race but does not preserve the assumption that the cache is still empty.

### The correction: recheck after awaiting

Page 027 keeps the same helper and four calls, adding only the recheck:

```swift
let emoji = try await server.emoji(for: url)

if let cached = cache[url] {
    return cached
}

cache[url] = emoji
return emoji
```

Now only the first response to populate the cache writes it. The other callers return that stored emoji, so the returned array contains **one distinct emoji**, with only one cache write. The winning animal depends on scheduling; the lesson is that all callers receive the same cached animal. Overlapping callers can still start redundant requests; coalescing in-flight requests is a separate design.

The package’s `UserCache` regression test still checks the same invariant: a value inserted while the loader was suspended must survive when that loader resumes. Keep the package’s user model and the emoji illustration distinct.

### Share the request before awaiting

Page 028, **Shared Tasks**, stores `[URL: Task<String, Error>]`. The first caller creates the task and stores it before suspending. Later callers find that task and await its `value`. The task manages its waiters, so the cache needs no explicit continuation list and no cache recheck after `await`.

```swift
actor EmojiCache {
    private var requests: [URL: Task<String, Error>] = [:]
    private let server = EmojiServer()

    func emoji(for url: URL) async throws -> String {
        if let request = requests[url] {
            return try await request.value
        }

        let request = Task {
            try await server.emoji(for: url)
        }
        requests[url] = request

        do {
            return try await request.value
        } catch {
            // Only the creator removes a failed request, allowing a retry.
            requests[url] = nil
            throw error
        }
    }
}

```

Run the same four calls: the server receives **one request**, and all four results are 🐭. Enable the prepared server’s print statements to show request counts. Later calls reuse the same result without another request. Completed successful tasks remain in the dictionary as cached results. Only the creating call removes a failed task; all existing waiters observe its error, and a later call can retry. Keeping cleanup in the creator avoids an old waiter accidentally removing a newer retry.

The server is identical on all three pages. Only the cache changes: storing the shared task reduces overlapping calls to one server request per URL. Different URLs have separate tasks.

This unstructured `Task` is deliberately owned by the cache and shared across callers. Cancelling an individual caller does not cancel the shared request or promptly stop that caller waiting. This small example has no eviction or invalidation API; those would require an explicit lifetime policy.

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

---

## Appendix C. Performance and binary-size evidence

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

Run the presentation package’s Swift comparison command on Ubuntu:

```sh
swift run compare-linux-binaries
```

The CGI project is a separate example of deploying for both architectures. Its essential SwiftPM build command inside the appropriate Linux toolchain is:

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
swift run compare-linux-binaries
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

## Appendix D. Platform reference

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

## Appendix E. Projects and interoperability reference

Retained project notes for selecting closing examples. Recheck the linked project sources before turning a note into a live demonstration.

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

## Appendix F. Evolution and decision guide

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

### Trade-offs and decision guide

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
