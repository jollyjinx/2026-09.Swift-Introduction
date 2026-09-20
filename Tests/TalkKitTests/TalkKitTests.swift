import Foundation
import Testing
@testable import TalkKit

@Test func greetingIncludesEmailWhenPresent() {
    let user = User(name: "Ada", email: "ada@example.com")
    #expect(greeting(for: user) == "Hello, Ada <ada@example.com>.")
}

@Test(arguments: [
    (User(name: "Ada", email: "ada@example.com"),
     "Hello, Ada <ada@example.com>."),
    (User(name: "Grace", email: nil), "Hello, Grace."),
    (User(name: "Élodie", email: nil), "Hello, Élodie."),
    (User(name: "李雷", email: "li@example.com"),
     "Hello, 李雷 <li@example.com>."),
])
func greetingFormatsUsers(user: User, expected: String) {
    #expect(greeting(for: user) == expected)
}

@Test func createdUserCanBeReadBack() async throws {
    let store = UserStore()
    _ = await store.create(CreateUserRequest(name: "Ada", email: nil))

    let users = await store.allUsers()
    let user = try #require(users.first)
    #expect(user.id == 1)
    #expect(user.name == "Ada")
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
