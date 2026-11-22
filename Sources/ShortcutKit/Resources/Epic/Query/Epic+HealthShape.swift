extension Epic.Health {
    /// What a health operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.epics(id).health.create(.init(status: .onTrack))          // Epic.Health.Full
    /// let mine = try await client.epics(id).health.list(MyHealth.self)              // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.Health.Field>
}

extension FieldShape where Model == Epic.Health.Full, Field == Epic.Health.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Epic.Health.Full.self)
    }
}
