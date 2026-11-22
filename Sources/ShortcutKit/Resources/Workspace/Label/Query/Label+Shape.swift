extension Label {
    /// What a label operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.labels(id).get()           // Label.Full
    /// let mine = try await client.labels.list(MyLabel.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Label.Field>
}

extension FieldShape where Model == Label.Full, Field == Label.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Label.Full.self)
    }
}
