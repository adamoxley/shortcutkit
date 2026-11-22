extension Category {
    /// What a category operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.categories(id).get()           // Category.Full
    /// let mine = try await client.categories.list(MyCategory.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Category.Field>
}

extension FieldShape where Model == Category.Full, Field == Category.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Category.Full.self)
    }
}
