import ArgumentParser
import Foundation
import PresentationTools

@main
struct Present: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "present",
        abstract: "List presentation pages, or build and run one by number.",
        discussion: """
        Examples:
          swift run present
          swift run present 28
          swift run present 31 -- Grace --json
          swift run present 31 -- --help
        """
    )

    @Argument(help: "Page number; omit to list all pages.")
    var page: Int?

    @Argument(parsing: .captureForPassthrough, help: "Arguments passed to the page.")
    var arguments: [String] = []

    func run() throws {
        let pages = try presentationPages()

        guard !pages.isEmpty else {
            throw ValidationError("No presentation pages found in \(presentationPackageRoot.path).")
        }
        guard let page else {
            for entry in pages {
                print(entry.lastPathComponent)
            }
            return
        }
        guard let entry = pages.first(where: { Int($0.lastPathComponent.prefix(3)) == page }) else {
            throw ValidationError("No presentation page \(page). Run present without a number to list pages.")
        }
        // Strip the launcher's separator while preserving all page arguments after it.
        let forwarded = arguments.first == "--" ? Array(arguments.dropFirst()) : arguments
        try runSwift(["run", entry.lastPathComponent] + forwarded)
    }
}
