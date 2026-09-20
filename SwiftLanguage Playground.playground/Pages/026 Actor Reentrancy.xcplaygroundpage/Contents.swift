/*:
# 26 — Actor Reentrancy

Four callers request an emoji for the same URL.
At `await`, another call can enter the actor. Each response then overwrites the cache.
Overlapping requests can return different animals for that URL.

*/

import Foundation

actor EmojiCache {
    private var cache: [URL: String] = [:]
    private let server = EmojiServer()

    func emoji(for url: URL) async throws -> String {
        if let cached = cache[url] {
            return cached
        }

        let emoji = try await server.emoji(for: url)

        cache[url] = emoji
        // print("cache <-", emoji)
        return emoji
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
}

runDemo(demo)

//: [Previous](@previous)
//: [Next: Actor State After Await](@next)
