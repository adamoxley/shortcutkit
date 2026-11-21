extension Commit {
    /// What a commit operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.commits(id).get()               // Commit.Slim
    /// let full = try await client.commits(id).get(.full)          // Commit.Full
    /// let mine = try await client.commits.list(MyCommit.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Commit.Field>
}

extension FieldShape where Model == Commit.Slim, Field == Commit.Field {
    /// The API's slim form: an identifier, a name, and the commit's addresses on the web and in the API.
    public static var slim: Self {
        Self(Commit.Slim.self)
    }
}

extension FieldShape where Model == Commit.Full, Field == Commit.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Commit.Full.self)
    }
}
