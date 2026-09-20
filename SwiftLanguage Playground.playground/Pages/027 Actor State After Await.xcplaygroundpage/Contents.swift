/*:
# 27 — Actor State After Await

Repeat the same four requests with one change: recheck the cache after `await`.
The first stored response wins. Later responses return that cached value.
All four callers now receive the same emoji.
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

        // Another request may have filled the cache during await.
        if let cached = cache[url] {
            return cached
        }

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
//: [Next: Shared Tasks](@next)
