import ArgumentParser
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import TalkKit

@main
struct SwiftTalkClient: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "swift-talk-client",
        abstract: "List users or add one to the Swift talk server."
    )

    @Option(name: .shortAndLong, help: "Base URL of the demo server.")
    var server = "http://127.0.0.1:8080"

    @Option(help: "Email address for the new user.")
    var email: String?

    @Flag(help: "Print the server response as formatted JSON.")
    var json = false

    @Argument(help: "Name to add. Omit it to list all users.")
    var name: String?

    mutating func run() async throws {
        guard let baseURL = URL(string: server) else {
            throw ValidationError("--server must be an absolute URL")
        }

        if let name {
            let user = try await createUser(
                CreateUserRequest(name: name, email: email),
                at: baseURL
            )
            printUsers([user])
        } else {
            let users = try await listUsers(at: baseURL)
            printUsers(users)
        }
    }

    private func listUsers(at baseURL: URL) async throws -> [UserRecord] {
        let request = URLRequest(url: baseURL.appendingPathComponent("users"))
        let data = try await perform(request)
        return try JSONDecoder().decode([UserRecord].self, from: data)
    }

    private func createUser(
        _ input: CreateUserRequest,
        at baseURL: URL
    ) async throws -> UserRecord {
        var request = URLRequest(url: baseURL.appendingPathComponent("users"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.httpBody = try JSONEncoder().encode(input)

        let data = try await perform(request)
        return try JSONDecoder().decode(UserRecord.self, from: data)
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ValidationError("The server did not return an HTTP response")
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let body = String(decoding: data, as: UTF8.self)
            throw ValidationError("Server returned \(httpResponse.statusCode): \(body)")
        }

        return data
    }

    private func printUsers(_ users: [UserRecord]) {
        if json {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try? encoder.encode(users)
            print(data.map { String(decoding: $0, as: UTF8.self) } ?? "[]")
            return
        }

        for user in users {
            print("\(user.id): \(user.name) <\(user.email ?? "no email")>")
        }
    }
}
