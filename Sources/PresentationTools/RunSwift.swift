import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// The source checkout used for page discovery and SwiftPM commands.
public var presentationPackageRoot: URL {
    if let path = ProcessInfo.processInfo.environment["SWIFT_PRESENTATION_ROOT"] {
        return URL(fileURLWithPath: path)
    }
    return URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
}

public func presentationPages() throws -> [URL] {
    let directory = presentationPackageRoot.appendingPathComponent("Presentation")
    return try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        .filter { url in
            let name = url.lastPathComponent
            return name.count > 4 && name.dropFirst(3).first == "-"
                && Int(name.prefix(3)) != nil
                && FileManager.default.fileExists(atPath: url.appendingPathComponent("main.swift").path)
        }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }
}

public struct CommandResult: Sendable {
    public let status: Int32
    public let output: String
    public let errors: String
    public var combinedOutput: String { output + errors }
}

public struct CommandFailure: LocalizedError {
    public let errorDescription: String?

    public init(_ message: String) {
        errorDescription = message
    }
}

private func swiftCommand(_ arguments: [String], scratchPath: String? = nil) -> (URL, [String]) {
    let environment = ProcessInfo.processInfo.environment
    var options: [String] = []
    if let path = scratchPath ?? environment["SWIFT_BUILD_PATH"] {
        options += ["--scratch-path", path]
    }
    if let system = environment["SWIFT_BUILD_SYSTEM"] {
        options += ["--build-system", system]
    }
    #if os(macOS)
    let executable = URL(fileURLWithPath: "/usr/bin/xcrun")
    #else
    let executable = URL(fileURLWithPath: "/usr/bin/env")
    #endif
    return (executable, ["swift"] + arguments.prefix(1) + options + arguments.dropFirst())
}

/// Execute directly, without a shell. File-backed capture avoids full stdout/stderr pipe deadlocks.
@discardableResult
public func runCommand(
    _ executable: URL,
    arguments: [String] = [],
    capture: Bool = false,
    checkExit: Bool = true,
    timeout: TimeInterval = 900
) throws -> CommandResult {
    let process = Process()
    process.executableURL = executable
    process.arguments = arguments
    process.currentDirectoryURL = presentationPackageRoot
    process.standardInput = FileHandle.standardInput

    var directory: URL?
    var outputFile: URL?
    var errorFile: URL?
    var outputHandle: FileHandle?
    var errorHandle: FileHandle?
    defer {
        try? outputHandle?.close()
        try? errorHandle?.close()
        if let directory { try? FileManager.default.removeItem(at: directory) }
    }
    if capture {
        let temporary = FileManager.default.temporaryDirectory
            .appendingPathComponent("swift-presentation-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
        directory = temporary
        let out = temporary.appendingPathComponent("stdout")
        let err = temporary.appendingPathComponent("stderr")
        try Data().write(to: out)
        try Data().write(to: err)
        outputFile = out
        errorFile = err
        outputHandle = try FileHandle(forWritingTo: out)
        errorHandle = try FileHandle(forWritingTo: err)
        process.standardOutput = outputHandle
        process.standardError = errorHandle
    } else {
        process.standardOutput = FileHandle.standardOutput
        process.standardError = FileHandle.standardError
    }

    try process.run()
    // Synchronous CLI infrastructure, not an async Swift task.
    let deadline = Date().addingTimeInterval(timeout)
    while process.isRunning && Date() < deadline {
        Thread.sleep(forTimeInterval: 0.05)
    }
    if process.isRunning {
        process.terminate()
        let gracePeriod = Date().addingTimeInterval(2)
        while process.isRunning && Date() < gracePeriod {
            Thread.sleep(forTimeInterval: 0.05)
        }
        if process.isRunning { kill(process.processIdentifier, SIGKILL) }
        process.waitUntilExit()
        throw CommandFailure("Timed out after \(timeout) seconds: \(arguments.joined(separator: " "))")
    }
    process.waitUntilExit()
    let status = process.terminationReason == .uncaughtSignal
        ? 128 + process.terminationStatus : process.terminationStatus
    let output = try outputFile.map { String(decoding: try Data(contentsOf: $0), as: UTF8.self) } ?? ""
    let errors = try errorFile.map { String(decoding: try Data(contentsOf: $0), as: UTF8.self) } ?? ""
    let result = CommandResult(status: status, output: output, errors: errors)
    if checkExit && status != 0 {
        throw CommandFailure("Command failed (\(status)): \(executable.lastPathComponent) \(arguments.joined(separator: " "))\n\(result.combinedOutput)")
    }
    return result
}

/// Runs a package command with inherited terminal streams and preserves its exit status.
public func runSwift(_ arguments: [String], scratchPath: String? = nil) throws {
    let (executable, command) = swiftCommand(arguments, scratchPath: scratchPath)
    let result = try runCommand(executable, arguments: command, checkExit: false)
    if result.status != 0 { exit(result.status) }
}

/// Captures stdout separately from compiler diagnostics, including machine-readable JSON.
public func captureSwift(_ arguments: [String], scratchPath: String? = nil) throws -> String {
    let (executable, command) = swiftCommand(arguments, scratchPath: scratchPath)
    return try runCommand(executable, arguments: command, capture: true).output
}
