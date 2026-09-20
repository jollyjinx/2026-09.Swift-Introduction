import Foundation
import Testing
@testable import TalkKit

@Test func greetingIncludesEmailWhenPresent() {
    let user = User(name: "Ada", email: "ada@example.com")
    #expect(greeting(for: user) == "Hello, Ada <ada@example.com>.")
}

@Test func greetingHandlesMissingEmail() {
    let user = User(name: "Grace", email: nil)
    #expect(greeting(for: user) == "Hello, Grace.")
}

@Test func cacheRechecksStateAfterAwait() async {
    let cache = UserCache()
    let winner = User(name: "Already cached", email: nil)

    let result = await cache.user(id: 7) { _ in
        await cache.insert(winner, for: 7)
        return User(name: "Downloaded", email: nil)
    }

    #expect(result == winner)
}

@Test func codableModelsRoundTripThroughJSON() throws {
    let request = CreateUserRequest(name: "Ada", email: "ada@example.com")

    let data = try JSONEncoder().encode(request)
    let json = String(decoding: data, as: UTF8.self)
    let decoded = try JSONDecoder().decode(CreateUserRequest.self, from: data)

    #expect(json.contains(#""name":"Ada""#))
    #expect(decoded == request)
}

@Test func actorAssignsUniqueIDsToConcurrentRequests() async {
    let store = UserStore()

    let users = await withTaskGroup(of: UserRecord.self) { group in
        for number in 1...50 {
            group.addTask {
                await store.create(
                    CreateUserRequest(name: "User \(number)", email: nil)
                )
            }
        }

        var created: [UserRecord] = []
        for await user in group {
            created.append(user)
        }
        return created
    }

    #expect(users.count == 50)
    #expect(Set(users.map(\.id)).count == 50)
    #expect(await store.snapshot() == UserStoreSnapshot(users: 50, nextID: 51))
}
