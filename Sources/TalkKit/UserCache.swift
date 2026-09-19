public actor UserCache {
    private var users: [Int: User] = [:]

    public init() {}

    /// Loads a user while preserving an entry another task may have inserted
    /// while this task was suspended at `await`.
    public func user(
        id: Int,
        loader: @Sendable (Int) async throws -> User
    ) async rethrows -> User {
        if let cached = users[id] {
            return cached
        }

        let loaded = try await loader(id)

        // `await` allowed another task to enter this actor. Re-check the
        // assumption made before suspension before mutating actor state.
        if let cached = users[id] {
            return cached
        }

        users[id] = loaded
        return loaded
    }

    public func insert(_ user: User, for id: Int) {
        users[id] = user
    }
}
