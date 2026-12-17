import Foundation

extension Iterations {
    /// Turns on the Iterations feature for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the API refuses the token.
    public func enable() async throws {
        try await client.perform(EnableIterationsRequest())
    }

    /// Turns off the Iterations feature for the workspace. Both calls succeed when the feature is already in the state
    /// asked for.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the API refuses the token.
    public func disable() async throws {
        try await client.perform(DisableIterationsRequest())
    }
}
