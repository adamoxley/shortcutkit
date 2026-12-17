import Foundation

extension EntityTemplates {
    /// Turns on story templates for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the API refuses the token.
    public func enable() async throws {
        try await client.perform(EnableEntityTemplatesRequest())
    }

    /// Turns off story templates for the workspace.
    ///
    /// - Throws: ``ShortcutError/forbidden(_:)`` when the API refuses the token.
    public func disable() async throws {
        try await client.perform(DisableEntityTemplatesRequest())
    }
}
