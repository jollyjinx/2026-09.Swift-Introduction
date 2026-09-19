import TalkKit

@main
struct SwiftTalkDemo {
    static func main() async {
        let patrick = User(name: "Patrick", email: "patrick@example.com")
        print(greeting(for: patrick))

        let original = ["modbus", "mqtt"]
        var copy = original
        copy.append("swift")

        print("original:", original)
        print("copy:    ", copy)

        let cache = UserCache()
        let cached = try? await cache.user(id: 42) { id in
            try await Task.sleep(for: .milliseconds(20))
            return User(name: "User \(id)", email: nil)
        }

        if let cached {
            print(greeting(for: cached))
        }
    }
}
