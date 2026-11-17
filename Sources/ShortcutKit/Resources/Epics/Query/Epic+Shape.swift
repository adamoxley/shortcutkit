extension Epic {
    /// What an epic operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.epics.get(id)                          // Epic.Slim
    /// let full = try await client.epics.get(id, .full)                   // Epic.Full
    /// let some = try await client.epics.get(id, .fields([.deadline]))    // Epic.Selection
    /// let mine = try await client.epics.get(id, MyEpic.self)             // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.Field>
}

extension FieldShape where Model == Epic.Slim, Field == Epic.Field {
    /// The API's slim form: an identifier, a name, and the epic's addresses on the web and in the API.
    public static var slim: Self {
        Self(Epic.Slim.self)
    }
}

extension FieldShape where Model == Epic.Full, Field == Epic.Field {
    /// Every field. The request leaves `fields` out, so the API returns all of them.
    public static var full: Self {
        Self(Epic.Full.self)
    }
}

extension FieldShape where Model == Epic.Selection, Field == Epic.Field {
    /// Only the fields given, plus `id`. Every property but `id` is optional on the result.
    public static func fields(_ fields: Fields<Epic.Field>) -> Self {
        Self(fields: fields)
    }
}
