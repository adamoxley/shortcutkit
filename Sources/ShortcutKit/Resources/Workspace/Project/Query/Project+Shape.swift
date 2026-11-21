extension Project {
    /// What a project operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.projects(id).get()               // Project.Slim
    /// let full = try await client.projects(id).get(.full)          // Project.Full
    /// let mine = try await client.projects.list(MyProject.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Project.Field>
}

extension FieldShape where Model == Project.Slim, Field == Project.Field {
    /// The API's slim form: an identifier, a name, and the project's addresses on the web and in the API.
    public static var slim: Self {
        Self(Project.Slim.self)
    }
}

extension FieldShape where Model == Project.Full, Field == Project.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Project.Full.self)
    }
}
