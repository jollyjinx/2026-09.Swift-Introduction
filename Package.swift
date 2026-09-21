// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .unsafeFlags(["-strict-concurrency=complete"]),
]

// One independent executable per presentation page, in presentation order.
let presentationPages = [
    "001-strings-and-interpolation",
    "002-constants-variables-and-types",
    "003-structs-and-value-semantics",
    "004-arrays-and-copy-on-write",
    "005-functions-and-tuples",
    "006-unicode-strings",
    "007-optionals",
    "008-guard",
    "009-dictionaries",
    "010-enums-and-error",
    "011-throwing-functions",
    "012-error-handling",
    "013-classes-and-reference-semantics",
    "014-arc-and-weak-references",
    "015-protocols",
    "016-extensions-and-protocol-conformance",
    "017-generics",
    "018-collection-extensions",
    "019-closures-and-map",
    "020-borrowing-and-inout",
    "021-codable-and-json",
    "022-async-and-await",
    "023-actors",
    "024-sendable",
    "025-structured-concurrency",
    "026-actor-reentrancy",
    "027-actor-state-after-await",
    "028-shared-tasks",
    "029-result-builders",
    "030-regular-expressions",
    "031-property-wrappers-and-argument-parser",
    "032-macros-and-observation",
    "033-access-control-and-modules",
    "034-swift-package-manager",
    "035-package-dependencies",
    "036-swift-testing",
    "037-test-failures-and-iteration",
    "038-parameterized-tests",
    "039-async-tests-and-require",
    "040-linux-package-demo",
]

let presentationProducts: [Product] = presentationPages.map { page in
    .executable(name: page, targets: ["Page" + page.prefix(3)])
}

let presentationTargets: [Target] = presentationPages.map { page in
    let number = String(page.prefix(3))
    let dependencies: [Target.Dependency]
    switch number {
    case "026", "027", "028":
        dependencies = ["EmojiSupport"]
    case "031":
        dependencies = ["TalkKit", .product(name: "ArgumentParser", package: "swift-argument-parser")]
    case "033":
        dependencies = ["TalkKit"]
    case "034", "035", "036", "037", "038", "039":
        dependencies = ["PresentationTools"]
    default:
        dependencies = []
    }
    return .executableTarget(
        name: "Page" + number,
        dependencies: dependencies,
        path: "Presentation/" + page,
        swiftSettings: swiftSettings
    )
}

let package = Package(
    name: "SwiftLanguageDemo",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .executable(name: "check-presentation", targets: ["PresentationCheck"]),
        .executable(name: "compare-linux-binaries", targets: ["LinuxBinaryComparison"]),
        .executable(name: "present", targets: ["PresentationRunner"]),
        .library(name: "TalkKit", targets: ["TalkKit"]),
        .executable(name: "swift-talk", targets: ["SwiftTalk"]),
        .executable(name: "swift-talk-server", targets: ["SwiftTalkServer"]),
        .executable(name: "swift-talk-client", targets: ["SwiftTalkClient"]),
    ] + presentationProducts,
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-argument-parser.git",
            from: "1.8.2"
        ),
        .package(
            url: "https://github.com/hummingbird-project/hummingbird.git",
            from: "2.26.0"
        ),
    ],
    targets: [
        .executableTarget(
            name: "PresentationCheck",
            dependencies: ["PresentationTools", .product(name: "ArgumentParser", package: "swift-argument-parser")],
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "LinuxBinaryComparison",
            dependencies: ["PresentationTools", .product(name: "ArgumentParser", package: "swift-argument-parser")],
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "PresentationRunner",
            dependencies: [
                "PresentationTools",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
            swiftSettings: swiftSettings
        ),
        .target(name: "EmojiSupport", swiftSettings: swiftSettings),
        .target(name: "PresentationTools", swiftSettings: swiftSettings),
        .target(
            name: "TalkKit",
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "SwiftTalk",
            dependencies: ["TalkKit"],
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "SwiftTalkServer",
            dependencies: [
                "TalkKit",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "Hummingbird", package: "hummingbird"),
                .product(name: "HummingbirdRouter", package: "hummingbird"),
            ],
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "SwiftTalkClient",
            dependencies: [
                "TalkKit",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "PresentationToolsTests",
            dependencies: ["PresentationTools"],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "TalkKitTests",
            dependencies: ["TalkKit"],
            swiftSettings: swiftSettings
        ),
    ] + presentationTargets,
    swiftLanguageModes: [.v6]
)
