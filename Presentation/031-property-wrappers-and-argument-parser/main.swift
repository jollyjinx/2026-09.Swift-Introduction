/*
# 31 — Property Wrappers and Argument Parser

Property wrappers declare command-line arguments and generate help.
Run with `--help`, `Grace`, or `Grace --json`.
The client uses the same `@Argument` and `@Flag` declarations.
*/

import ArgumentParser
import Foundation
import TalkKit

struct Greet: ParsableCommand {
    @Argument(help: "Name to greet.") var name: String = "Ada"
    @Flag(help: "Print the user as JSON.") var json = false

    func run() throws {
        let user = User(name: name, email: nil)
        if json {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            let data = try encoder.encode(user)
            print(String(decoding: data, as: UTF8.self))
        } else {
            print(greeting(for: user))
        }
    }
}

Greet.main()
