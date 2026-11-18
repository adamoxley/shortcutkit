extension Epic.State {
    /// What an epic state operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.epicWorkflow.states.list()                        // Epic.State.Slim
    /// let full = try await client.epicWorkflow.states.list(.full)                   // Epic.State.Full
    /// let mine = try await client.epicWorkflow.states.list(MyState.self)            // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.State.Field>
}

extension FieldShape where Model == Epic.State.Slim, Field == Epic.State.Field {
    /// The API's slim form: an identifier, a name and a kind.
    public static var slim: Self {
        Self(Epic.State.Slim.self)
    }
}

extension FieldShape where Model == Epic.State.Full, Field == Epic.State.Field {
    /// Every field. The request leaves `fields` out, so the API returns all of them.
    public static var full: Self {
        Self(Epic.State.Full.self)
    }
}
