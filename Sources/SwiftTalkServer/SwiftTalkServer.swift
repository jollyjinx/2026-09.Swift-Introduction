import ArgumentParser
import Hummingbird
import HummingbirdRouter
import TalkKit

@main
struct SwiftTalkServer: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "swift-talk-server",
        abstract: "Run the actor-backed Hummingbird demo server."
    )

    @Option(help: "Address on which the server listens.")
    var host = "127.0.0.1"

    @Option(help: "TCP port on which the server listens.")
    var port = 8080

    mutating func validate() throws {
        guard (1...65_535).contains(port) else {
            throw ValidationError("--port must be between 1 and 65535")
        }
    }

    mutating func run() async throws {
        let store = UserStore(seed: [
            UserRecord(id: 1, name: "Ada", email: "ada@example.com"),
            UserRecord(id: 2, name: "Grace", email: nil),
        ])

        let router = RouterBuilder(context: BasicRouterRequestContext.self) {
            Get("/") { _, _ in
                "Swift on the server: try GET /users, GET /stats, or POST /users"
            }

            Get("/health") { _, _ in
                ["status": "ok"]
            }

            Get("/users") { _, _ in
                await store.allUsers()
            }

            Get("/stats") { request, context -> Response in
                let snapshot = await store.snapshot()
                return try context.responseEncoder.encode(
                    snapshot,
                    from: request,
                    context: context
                )
            }

            Post("/users") { request, context -> Response in
                let input = try await request.decode(
                    as: CreateUserRequest.self,
                    context: context
                )
                let user = await store.create(input)
                var response = try context.responseEncoder.encode(
                    user,
                    from: request,
                    context: context
                )
                response.status = .created
                return response
            }
        }

        let app = Application(
            responder: router,
            configuration: .init(
                address: .hostname(host, port: port),
                serverName: "swift-talk-server"
            )
        )

        print("Listening on http://\(host):\(port)")
        try await app.runService()
    }
}
