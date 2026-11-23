extension KeyResult {
    /// What a key result operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.objectives(id).keyResults.list()                   // KeyResult.Full
    /// let mine = try await client.objectives(id).keyResults.list(MyKeyResult.self)   // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, KeyResult.Field>
}

extension FieldShape where Model == KeyResult.Full, Field == KeyResult.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(KeyResult.Full.self)
    }
}
