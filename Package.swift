// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "SwiftLanguageDemo",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .library(name: "TalkKit", targets: ["TalkKit"]),
        .executable(name: "swift-talk", targets: ["SwiftTalk"]),
    ],
    targets: [
        .target(name: "TalkKit"),
        .executableTarget(
            name: "SwiftTalk",
            dependencies: ["TalkKit"]
        ),
        .testTarget(
            name: "TalkKitTests",
            dependencies: ["TalkKit"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
