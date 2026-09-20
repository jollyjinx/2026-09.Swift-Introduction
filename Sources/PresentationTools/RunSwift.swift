import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Runs the real package command while keeping process plumbing out of the lesson.
public func runSwift(_ arguments: [String]) throws {
    let environment = ProcessInfo.processInfo.environment
    let sourceRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    let packageRoot = environment["SWIFT_PRESENTATION_ROOT"].map { URL(fileURLWithPath: $0) }
        ?? sourceRoot
    let process = Process()
    #if os(macOS)
    process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    #else
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    #endif
    var command = arguments
    if let path = environment["SWIFT_BUILD_PATH"] {
        command.insert(contentsOf: ["--scratch-path", path], at: 1)
    }
    if let system = environment["SWIFT_BUILD_SYSTEM"] {
        command.insert(contentsOf: ["--build-system", system], at: 1)
    }
    process.arguments = ["swift"] + command
    process.currentDirectoryURL = packageRoot
    process.standardInput = FileHandle.standardInput
    process.standardOutput = FileHandle.standardOutput
    process.standardError = FileHandle.standardError
    try process.run()
    process.waitUntilExit()
    if process.terminationStatus != 0 {
        let status = process.terminationReason == .uncaughtSignal
            ? 128 + process.terminationStatus : process.terminationStatus
        exit(status)
    }
}
