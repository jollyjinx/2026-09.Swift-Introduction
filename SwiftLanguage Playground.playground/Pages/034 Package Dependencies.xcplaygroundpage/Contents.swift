/*:
# 34 — Package Dependencies

Declare a package dependency, then connect its product to the target that uses it.

Excerpts from `Package.swift`:

```swift
dependencies: [
    .package(
        url: "https://github.com/apple/swift-argument-parser.git",
        from: "1.8.2"
    ),
],
```

```swift
.executableTarget(
    name: "SwiftTalkClient",
    dependencies: [
        "TalkKit",
        .product(name: "ArgumentParser", package: "swift-argument-parser"),
    ]
)
```

`from:` sets the lower bound of a compatible version range.
`Package.resolved` records the selected dependency revisions.
The server similarly depends on Hummingbird and its router product.
*/

print("swift package resolve")

//: [Previous](@previous)
//: [Next: Swift Testing](@next)
