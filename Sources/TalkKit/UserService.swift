public struct UserRecord: Codable, Equatable, Sendable, Identifiable {
    public let id: Int
    public let name: String
    public let email: String?

    public init(id: Int, name: String, email: String?) {
        self.id = id
        self.name = name
        self.email = email
    }
}

public struct CreateUserRequest: Codable, Equatable, Sendable {
    public let name: String
    public let email: String?

    public init(name: String, email: String?) {
        self.name = name
        self.email = email
    }
}

public struct UserStoreSnapshot: Codable, Equatable, Sendable {
    public let users: Int
    public let nextID: Int

    public init(users: Int, nextID: Int) {
        self.users = users
        self.nextID = nextID
    }
}

public actor UserStore {
    private var users: [Int: UserRecord]
    private var nextID: Int

    public init(seed: [UserRecord] = []) {
        self.users = Dictionary(uniqueKeysWithValues: seed.map { ($0.id, $0) })
        self.nextID = (seed.map(\.id).max() ?? 0) + 1
    }

    public func allUsers() -> [UserRecord] {
        users.values.sorted { $0.id < $1.id }
    }

    public func create(_ request: CreateUserRequest) -> UserRecord {
        let user = UserRecord(
            id: nextID,
            name: request.name,
            email: request.email
        )

        users[user.id] = user
        nextID += 1
        return user
    }

    public func snapshot() -> UserStoreSnapshot {
        UserStoreSnapshot(users: users.count, nextID: nextID)
    }
}
