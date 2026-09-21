import ArgumentParser
import Foundation
import PresentationTools

private struct PackageDescription: Decodable {
    struct Product: Decodable { let name: String; let targets: [String] }
    struct Target: Decodable { let name: String; let path: String }
    let products: [Product]
    let targets: [Target]
}

@main
struct CheckPresentation: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "check-presentation",
        abstract: "Build the package, run its tests, and verify all 40 presentation executables."
    )

    func run() throws {
        let pages = try presentationPages()
        try require(pages.compactMap { Int($0.lastPathComponent.prefix(3)) } == Array(1...40),
                    "Expected consecutive pages 001–040")
        let description = try decode(PackageDescription.self,
                                     from: captureSwift(["package", "describe", "--type", "json"]))
        for page in pages {
            let name = page.lastPathComponent
            let target = "Page" + name.prefix(3)
            try require(description.products.first { $0.name == name }?.targets == [target], "Product mapping: \(name)")
            try require(description.targets.first { $0.name == target }?.path == "Presentation/" + name, "Target path: \(name)")
            let source = try String(contentsOf: page.appendingPathComponent("main.swift"), encoding: .utf8)
            try require(!source.contains("PlaygroundSupport") && !source.contains("runDemo("), "Old runner: \(name)")
        }
        _ = try captureSwift(["build"])
        report("PASS package build")
        _ = try captureSwift(["test"])
        report("PASS package tests")
        let binPath = try captureSwift(["build", "--show-bin-path"]).trimmingCharacters(in: .whitespacesAndNewlines)
        let binaries = URL(fileURLWithPath: binPath)
        for page in pages {
            let name = page.lastPathComponent
            let output = try runBinary(binaries, name).combinedOutput
            try require(!output.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "No output: \(name)")
            if name.hasPrefix("027-") || name.hasPrefix("028-") {
                let prefix = "Returned emojis:"
                guard let line = output.split(separator: "\n").first(where: { $0.hasPrefix(prefix) }) else {
                    throw ValidationError("Missing emoji results: \(name)")
                }
                let emojis = try decode([String].self, from: String(line.dropFirst(prefix.count)))
                try require(emojis.count == 4 && Set(emojis).count == 1, "Shared result: \(name)\n\(output)")
            }
            if name == "032-macros-and-observation" {
                let lines = output.split(separator: "\n").map(String.init)
                try require(lines == ["Name: Ada", "The observed name is about to change", "Name: Grace", "Name: Margaret"],
                            "Observation tracks only accessed properties and fires once before mutation: \(output)")
            }
            report("PASS \(name)")
        }

        let cli = "031-property-wrappers-and-argument-parser"
        let user = try decode([String: String].self, from: runBinary(binaries, cli, ["Grace", "--json"]).output)
        try require(user == ["name": "Grace"], "CLI JSON arguments")
        try require(runBinary(binaries, cli, ["--help"]).output.contains("--json"), "CLI help")
        let listing = try runBinary(binaries, "present").output.split(separator: "\n").map(String.init)
        try require(listing == pages.map(\.lastPathComponent), "Launcher page listing")
        try require(runBinary(binaries, "present", ["28"]).output.contains("Returned emojis:"), "Launcher page selection")
        let forwarded = try decode([String: String].self,
                                   from: runBinary(binaries, "present", ["31", "--", "Grace Hopper", "--json"]).output)
        try require(forwarded == ["name": "Grace Hopper"], "Launcher argument forwarding")
        try require(runBinary(binaries, "present", ["31", "--", "--help"]).output.contains("--json"), "Forwarded help")
        try require(runBinary(binaries, "present", ["--help"]).output.contains("List presentation pages"), "Launcher help")
        for arguments in [["999"], ["not-a-number"], ["31", "--", "--unknown"]] {
            let result = try runCommand(binaries.appendingPathComponent("present"), arguments: arguments,
                                        capture: true, checkExit: false, timeout: 180)
            try require(result.status != 0, "Expected failure: present \(arguments)")
        }
        report("PASS Swift launcher: listing, selection, arguments, help, errors")
        _ = try captureSwift(["run", "swift-talk"])
        report("PASS CLI arguments and swift-talk")
        report("Built and ran all \(pages.count) presentation executables.")
    }

    private func runBinary(_ directory: URL, _ name: String, _ arguments: [String] = []) throws -> CommandResult {
        try runCommand(directory.appendingPathComponent(name), arguments: arguments, capture: true, timeout: 180)
    }

    private func decode<Value: Decodable>(_ type: Value.Type, from text: String) throws -> Value {
        try JSONDecoder().decode(type, from: Data(text.utf8))
    }

    private func require(_ condition: @autoclosure () throws -> Bool, _ message: String) throws {
        guard try condition() else { throw ValidationError(message) }
    }

    private func report(_ message: String) {
        FileHandle.standardOutput.write(Data((message + "\n").utf8))
    }
}
