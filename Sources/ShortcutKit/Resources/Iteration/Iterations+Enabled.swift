import Foundation

extension Iterations {
    /// Turns on the Iterations feature for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token's member is not allowed to change the workspace's
    ///   features.
    public func enable() async throws {
        try await client.perform(EnableIterationsRequest())
    }

    /// Turns off the Iterations feature for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token's member is not allowed to change the workspace's
    ///   features.
    public func disable() async throws {
        try await client.perform(DisableIterationsRequest())
    }
}
