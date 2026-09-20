// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .unsafeFlags(["-strict-concurrency=complete"]),
]

let package = Package(
    name: "SwiftLanguageDemo",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .library(name: "TalkKit", targets: ["TalkKit"]),
        .executable(name: "swift-talk", targets: ["SwiftTalk"]),
        .executable(name: "swift-talk-server", targets: ["SwiftTalkServer"]),
        .executable(name: "swift-talk-client", targets: ["SwiftTalkClient"]),
    ],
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
            name: "TalkKitTests",
            dependencies: ["TalkKit"],
            swiftSettings: swiftSettings
        ),
    ],
    swiftLanguageModes: [.v6]
)
