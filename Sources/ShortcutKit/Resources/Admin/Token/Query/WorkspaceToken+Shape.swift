extension WorkspaceToken {
    /// What a workspace token operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.admin.tokens.list()                  // WorkspaceToken.Full
    /// let mine = try await client.admin.tokens.list(MyToken.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, WorkspaceToken.Field>
}

extension FieldShape where Model == WorkspaceToken.Full, Field == WorkspaceToken.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(WorkspaceToken.Full.self)
    }
}
