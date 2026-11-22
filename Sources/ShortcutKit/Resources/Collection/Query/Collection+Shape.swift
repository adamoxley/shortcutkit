extension Collection {
    /// What a collection operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.collections(id).get()           // Collection.Full
    /// let mine = try await client.collections.list(MyCollection.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Collection.Field>
}

extension FieldShape where Model == Collection.Full, Field == Collection.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Collection.Full.self)
    }
}
