import PlaygroundSupport

// One task bridges Xcode’s synchronous page entry point into the async demo.
// MainActor is used only for the playground host, not for the model or store.
@MainActor
public func runDemo(_ operation: @escaping @Sendable () async throws -> Void) {
    PlaygroundPage.current.needsIndefiniteExecution = true
    Task {
        do {
            try await operation()
        } catch {
            print("Demo failed:", error)
        }
        PlaygroundPage.current.finishExecution()
    }
}
