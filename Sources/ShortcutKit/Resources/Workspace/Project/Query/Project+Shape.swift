extension Project {
    /// What a project operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.projects(id).get()           // Project.Full
    /// let mine = try await client.projects.list(MyProject.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Project.Field>
}

extension FieldShape where Model == Project.Full, Field == Project.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Project.Full.self)
    }
}
