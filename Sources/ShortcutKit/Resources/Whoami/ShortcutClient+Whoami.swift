extension ShortcutClient {
    /// Who the client's token belongs to.
    ///
    /// Every call is a request to the API. Nothing is cached, so the member, the workspace and the scopes are never
    /// stale. The result's workspace slug is not compared with the identity's workspace.
    ///
    /// - Throws: ``ShortcutError/unauthorized(identity:response:)`` when the token is rejected, and
    ///   ``ShortcutError/forbidden(_:)`` when it is valid but not permitted.
    public func whoami() async throws -> Whoami {
        try await perform(WhoamiRequest()).entity
    }
}
