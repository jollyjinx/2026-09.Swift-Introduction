public struct User: Codable, Equatable, Sendable {
    public let name: String
    public let email: String?

    public init(name: String, email: String?) {
        self.name = name
        self.email = email
    }
}

public func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }

    return "Hello, \(user.name) <\(email)>."
}
