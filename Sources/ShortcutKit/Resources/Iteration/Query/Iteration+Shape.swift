extension Iteration {
    /// What an iteration operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.iterations(id).get()                  // Iteration.Slim
    /// let full = try await client.iterations(id).get(.full)             // Iteration.Full
    /// let mine = try await client.iterations(id).get(MyIteration.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Iteration.Field>
}

extension FieldShape where Model == Iteration.Slim, Field == Iteration.Field {
    /// The API's slim form: an identifier, a name, and the iteration's addresses on the web and in the API.
    public static var slim: Self {
        Self(Iteration.Slim.self)
    }
}

extension FieldShape where Model == Iteration.Full, Field == Iteration.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Iteration.Full.self)
    }
}
