import Foundation
import PresentationTools
import Testing

@Test func capturesOutputLargerThanAPipeBuffer() throws {
    let result = try runCommand(URL(fileURLWithPath: "/usr/bin/seq"), arguments: ["1", "50000"],
                               capture: true, timeout: 10)
    #expect(result.output.split(separator: "\n").count == 50_000)
    #expect(result.output.hasSuffix("50000\n"))
    #expect(result.errors.isEmpty)
}

@Test func forwardsArgumentsWithoutShellExpansion() throws {
    let text = "Grace Hopper; $(not-a-command)"
    let result = try runCommand(URL(fileURLWithPath: "/bin/echo"), arguments: [text], capture: true)
    #expect(result.output == text + "\n")
}

@Test func preservesFailureStatusAndSeparateDiagnostics() throws {
    let result = try runCommand(URL(fileURLWithPath: "/usr/bin/env"),
                               arguments: ["swift-presentation-nonexistent-command"],
                               capture: true, checkExit: false)
    #expect(result.status == 127)
    #expect(result.output.isEmpty)
    #expect(result.errors.contains("swift-presentation-nonexistent-command"))
    #expect(throws: CommandFailure.self) {
        try runCommand(URL(fileURLWithPath: "/usr/bin/env"),
                       arguments: ["swift-presentation-nonexistent-command"], capture: true)
    }
}

@Test func stopsACommandThatExceedsItsTimeout() {
    #expect(throws: CommandFailure.self) {
        try runCommand(URL(fileURLWithPath: "/bin/sleep"), arguments: ["5"],
                       capture: true, timeout: 0.05)
    }
}
