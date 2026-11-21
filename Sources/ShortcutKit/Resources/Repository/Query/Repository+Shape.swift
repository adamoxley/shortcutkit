extension Repository {
    /// What a repository operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.repositories(id).get()               // Repository.Slim
    /// let full = try await client.repositories(id).get(.full)          // Repository.Full
    /// let mine = try await client.repositories.list(MyRepository.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Repository.Field>
}

extension FieldShape where Model == Repository.Slim, Field == Repository.Field {
    /// The API's slim form: an identifier, a name, and the repository's addresses on the web and in the API.
    public static var slim: Self {
        Self(Repository.Slim.self)
    }
}

extension FieldShape where Model == Repository.Full, Field == Repository.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Repository.Full.self)
    }
}
