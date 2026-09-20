/*:
# 28 — Shared Tasks

Store the request before the first `await`.
Every caller for that URL awaits the same task and receives its result.
Four callers now make **one server request**.
*/

import Foundation

actor EmojiCache {
    private var requests: [URL: Task<String, Error>] = [:]
    private let server = EmojiServer()

    func emoji(for url: URL) async throws -> String {
        if let request = requests[url] {
            return try await request.value
        }

        let request = Task {
            try await server.emoji(for: url)
        }
        requests[url] = request

        do {
            return try await request.value
        } catch {
            // Only the creator removes a failed request, allowing a retry.
            requests[url] = nil
            throw error
        }
    }
}

func demo() async throws {
    let cache = EmojiCache()
    let url = URL(string: "https://example.com/animal")!

    async let first = cache.emoji(for: url)
    async let second = cache.emoji(for: url)
    async let third = cache.emoji(for: url)
    async let fourth = cache.emoji(for: url)

    let emojis = try await [first, second, third, fourth]
    print("Returned emojis:", emojis)
    print("Cached emoji:", try await cache.emoji(for: url))
}

runDemo(demo)

/*:
A task supports multiple waiters and retains its completed result.
Later calls reuse that result. Failed requests are removed so a later call can retry.

The offline server responds after a delay without waiting for four requests.
The shared task belongs to the cache; cancelling one caller does not cancel it.
*/

//: [Previous](@previous)
//: [Next: Result Builders](@next)
