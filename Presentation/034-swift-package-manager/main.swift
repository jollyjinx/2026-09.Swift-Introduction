/*
# 34 — Swift Package Manager

SwiftPM builds libraries, executables, and tests from ordinary directories.

```text
Package.swift
Presentation/
  001-strings-and-interpolation/
  ...
Sources/
  TalkKit/
  SwiftTalk/
  SwiftTalkServer/
  SwiftTalkClient/
Tests/
  TalkKitTests/
```

A **target** builds a module or test suite. A **product** exposes a library or executable.
This excerpt connects the shared model, the CLI, and the tests:

```swift
products: [
    .library(name: "TalkKit", targets: ["TalkKit"]),
    .executable(name: "swift-talk", targets: ["SwiftTalk"]),
],
targets: [
    .target(name: "TalkKit"),
    .executableTarget(name: "SwiftTalk", dependencies: ["TalkKit"]),
    .testTarget(name: "TalkKitTests", dependencies: ["TalkKit"]),
]
```

The actual `Package.swift` also declares the numbered presentation executables, server, client, and their dependencies.
`import TalkKit` uses the library module.
*/

import PresentationTools

try runSwift(["package", "describe"])
