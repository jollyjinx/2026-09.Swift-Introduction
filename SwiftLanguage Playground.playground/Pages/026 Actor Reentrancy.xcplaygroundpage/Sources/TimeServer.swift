import Dispatch

// Offline stand-in for an HTTP time endpoint. Each page creates a fresh server.
public actor TimeServer {
    private var requestCount = 0
    private var waitingRequests: [CheckedContinuation<Void, Never>] = []

    public init() {}

    public func currentTime() async throws -> UInt64 {
        requestCount += 1
        let request = requestCount
        let timestamp = DispatchTime.now().uptimeNanoseconds
        let delay = max(0, 200 - (request - 1) * 100)
        print("request \(request): \(timestamp) ns, delay \(delay) ms")

        // Release the initial batch only when all four requests have started.
        // Without this barrier a zero-delay response could populate the cache
        // before the fourth caller gets to demonstrate a cache miss.
        if request < 4 {
            await withCheckedContinuation { continuation in
                waitingRequests.append(continuation)
            }
        } else if request == 4 {
            let waiting = waitingRequests
            waitingRequests.removeAll()
            for continuation in waiting {
                continuation.resume()
            }
        }

        try Task.checkCancellation()
        try await Task.sleep(for: .milliseconds(delay))
        print("response \(request): \(timestamp) ns")
        return timestamp
    }
}
