extension Epic.State {
    /// What an epic state operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.epicWorkflow.states.list()                        // Epic.State.Full
    /// let mine = try await client.epicWorkflow.states.list(MyState.self)            // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.State.Field>
}

extension FieldShape where Model == Epic.State.Full, Field == Epic.State.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Epic.State.Full.self)
    }
}
