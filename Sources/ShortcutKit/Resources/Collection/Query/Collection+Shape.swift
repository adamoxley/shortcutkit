extension Collection {
    /// What a collection operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.collections(id).get()               // Collection.Slim
    /// let full = try await client.collections(id).get(.full)          // Collection.Full
    /// let mine = try await client.collections.list(MyCollection.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Collection.Field>
}

extension FieldShape where Model == Collection.Slim, Field == Collection.Field {
    /// The API's slim form: an identifier, a name, and the collection's addresses on the web and in the API.
    public static var slim: Self {
        Self(Collection.Slim.self)
    }
}

extension FieldShape where Model == Collection.Full, Field == Collection.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Collection.Full.self)
    }
}
