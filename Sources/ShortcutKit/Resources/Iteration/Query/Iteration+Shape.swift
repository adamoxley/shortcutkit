extension Iteration {
    /// What an iteration operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.iterations(id).get()           // Iteration.Full
    /// let mine = try await client.iterations(id).get(MyIteration.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Iteration.Field>
}

extension FieldShape where Model == Iteration.Full, Field == Iteration.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Iteration.Full.self)
    }
}
