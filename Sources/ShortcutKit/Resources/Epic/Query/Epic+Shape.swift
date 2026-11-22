extension Epic {
    /// What an epic operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.epics.get(id, .full)                   // Epic.Full
    /// let mine = try await client.epics.get(id, MyEpic.self)             // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.Field>
}

extension FieldShape where Model == Epic.Full, Field == Epic.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Epic.Full.self)
    }
}
