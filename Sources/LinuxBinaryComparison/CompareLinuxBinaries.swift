import ArgumentParser
import Foundation
import PresentationTools

@main
struct CompareLinuxBinaries: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "compare-linux-binaries",
        abstract: "Compare release builds with dynamic and statically linked Swift standard libraries on Linux."
    )

    @Option(help: "Build directory (defaults to SWIFT_BUILD_PATH or /tmp/swift-talk-size-build).")
    var buildPath: String?

    func run() throws {
        #if os(Linux)
        let path = buildPath ?? ProcessInfo.processInfo.environment["SWIFT_BUILD_PATH"] ?? "/tmp/swift-talk-size-build"
        let buildDirectory = URL(fileURLWithPath: path, relativeTo: presentationPackageRoot).standardizedFileURL
        let results = buildDirectory.appendingPathComponent("comparison")
        try FileManager.default.createDirectory(at: results, withIntermediateDirectories: true)

        var binaries: [URL] = []
        for (name, flags) in [("swift-talk-dynamic", [String]()), ("swift-talk-static-swift", ["--static-swift-stdlib"])] {
            let options = ["build", "-c", "release", "--product", "swift-talk"] + flags
            try runSwift(options, scratchPath: buildDirectory.path)
            let binPath = try captureSwift(options + ["--show-bin-path"], scratchPath: buildDirectory.path)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let source = URL(fileURLWithPath: binPath).appendingPathComponent("swift-talk")
            let destination = results.appendingPathComponent(name)
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: source, to: destination)
            binaries.append(destination)
        }

        print("\nSizes")
        for binary in binaries {
            let attributes = try FileManager.default.attributesOfItem(atPath: binary.path)
            guard let size = attributes[.size] as? NSNumber else {
                throw ValidationError("Could not read size of \(binary.path)")
            }
            print("\(binary.lastPathComponent): \(size.uint64Value) bytes")
        }
        for binary in binaries {
            print("\n\(binary.lastPathComponent)")
            let env = URL(fileURLWithPath: "/usr/bin/env")
            for tool in ["file", "ldd"] {
                let inspection = try runCommand(env, arguments: [tool, binary.path], capture: true, checkExit: false)
                if inspection.status == 127 {
                    print("\(tool) is unavailable; skipping this inspection.")
                } else {
                    print(inspection.combinedOutput, terminator: "")
                    if inspection.status != 0 {
                        print("\(tool) exited with status \(inspection.status).")
                    }
                }
            }
        }
        print("\nArtifacts: \(results.path)")
        print("--static-swift-stdlib links Swift's standard library statically; system libraries may remain dynamic.")
        #else
        throw ValidationError("Run compare-linux-binaries on Linux.")
        #endif
    }
}
