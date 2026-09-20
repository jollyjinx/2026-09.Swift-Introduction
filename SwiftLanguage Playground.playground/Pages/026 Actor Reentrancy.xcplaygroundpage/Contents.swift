/*:
# 26 — Actor Reentrancy

Four callers see an empty cache and start a request.
At `await`, another call can enter the actor. Each response then overwrites the cache.
The slowest response carries the earliest timestamp.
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

        // Potential bug: the cache may have changed while suspended.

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
//: [Next: Actor State After Await](@next)
