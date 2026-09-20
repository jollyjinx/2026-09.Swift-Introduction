import Foundation

// Offline animal endpoint. The same implementation is used on pages 026–028.
public actor EmojiServer {
    private var requestCount = 0

    public init() {}

    public func emoji(for url: URL) async throws -> String {
        requestCount += 1
        let request = requestCount
        let animals = ["🐧", "🐭", "🐻", "🦁"]
        let emoji = animals[request % animals.count]
        let delay = max(0, 500 - (request * 200) )
        // print("request \(request): \(emoji) for \(url.lastPathComponent), delay \(delay) ms")

        try await Task.sleep(for: .milliseconds(delay))
        // print("response \(request): \(emoji)")
        return emoji
    }
}
