extension Commit {
    /// What a commit operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.commits(id).get()           // Commit.Full
    /// let mine = try await client.commits.list(MyCommit.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Commit.Field>
}

extension FieldShape where Model == Commit.Full, Field == Commit.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Commit.Full.self)
    }
}
