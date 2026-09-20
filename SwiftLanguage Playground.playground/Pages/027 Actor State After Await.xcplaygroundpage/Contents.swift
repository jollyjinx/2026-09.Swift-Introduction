/*:
# 27 — Actor State After Await

Repeat the same four requests with one change: recheck the cache after `await`.
The first stored response wins. Later responses return that cached value.
All four callers now receive the same timestamp.
*/

import Foundation

actor TimeCache {
    private var cache: [URL: UInt64] = [:]
    private let server = TimeServer()

    func time(from url: URL) async throws -> UInt64 {
        if let cached = cache[url] {
            return cached
        }

        let time = try await server.currentTime()

        // Another request may have filled the cache during await.
        if let cached = cache[url] {
            return cached
        }

        cache[url] = time
        print("cache <-", time)
        return time
    }
}

func demo() async throws {
    let cache = TimeCache()
    let url = URL(string: "https://example.com/current-time")!

    async let first = cache.time(from: url)
    async let second = cache.time(from: url)
    async let third = cache.time(from: url)
    async let fourth = cache.time(from: url)

    let times = try await [first, second, third, fourth]
    print("Returned nanoseconds:", times)
    print("Different values:", Set(times).count)
    print("Cached nanoseconds:", try await cache.time(from: url))
}

runDemo(demo)

/*:
## Simulated HTTP Response

`TimeServer.currentTime()` captures a nanosecond timestamp before waiting.
The four response delays are **200, 100, 0, and 0 ms**; delays stop at zero.
The URL is a cache key. This example runs offline.

The prepared server in `Sources/TimeServer.swift` holds responses until all four
requests have started. Timestamps use a monotonic clock, not calendar time.
The 0 ms responses may finish in either order.
*/

//: [Previous](@previous)
//: [Next: Result Builders](@next)
