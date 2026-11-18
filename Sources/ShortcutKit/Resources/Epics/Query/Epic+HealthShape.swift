extension Epic.Health {
    /// What a health operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.epics(id).health.create(.init(status: .onTrack))            // Epic.Health.Slim
    /// let full = try await client.epics(id).health.create(.init(status: .onTrack), .full)     // Epic.Health.Full
    /// let some = try await client.epics(id).health.list(.fields([.text]))           // Epic.Health.Selection
    /// let mine = try await client.epics(id).health.list(MyHealth.self)              // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.Health.Field>
}

extension FieldShape where Model == Epic.Health.Slim, Field == Epic.Health.Field {
    /// The API's slim form: an identifier, a status, and when the update was made and last changed.
    public static var slim: Self {
        Self(Epic.Health.Slim.self)
    }
}

extension FieldShape where Model == Epic.Health.Full, Field == Epic.Health.Field {
    /// Every field. The request leaves `fields` out, so the API returns all of them.
    public static var full: Self {
        Self(Epic.Health.Full.self)
    }
}

extension FieldShape where Model == Epic.Health.Selection, Field == Epic.Health.Field {
    /// Only the fields given, plus `id`. Every property but `id` is optional on the result.
    public static func fields(_ fields: Fields<Epic.Health.Field>) -> Self {
        Self(fields: fields)
    }
}
