extension EntityTemplate {
    /// What an entity template operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.entityTemplates(id).get()                // EntityTemplate.Full
    /// let mine = try await client.entityTemplates.list(MyTemplate.self)    // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, EntityTemplate.Field>
}

extension FieldShape where Model == EntityTemplate.Full, Field == EntityTemplate.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(EntityTemplate.Full.self)
    }
}
