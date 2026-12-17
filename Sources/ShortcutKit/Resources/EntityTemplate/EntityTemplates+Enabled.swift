import Foundation

extension EntityTemplates {
    /// Turns on story templates for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token's member is not allowed to change the workspace's
    ///   features.
    public func enable() async throws {
        try await client.perform(EnableEntityTemplatesRequest())
    }

    /// Turns off story templates for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the token's member is not allowed to change the workspace's
    ///   features.
    public func disable() async throws {
        try await client.perform(DisableEntityTemplatesRequest())
    }
}
