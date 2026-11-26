extension CustomFieldValue {
    /// What a custom field value operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.stories(id).customFieldValues.list()          // CustomFieldValue.Full
    /// let mine = try await client.stories(id).customFieldValues.list(MyValue.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, CustomFieldValue.Field>
}

extension FieldShape where Model == CustomFieldValue.Full, Field == CustomFieldValue.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(CustomFieldValue.Full.self)
    }
}
