extension CustomField {
    /// What a custom field operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.customFields(id).get()           // CustomField.Full
    /// let mine = try await client.customFields.list(MyCustomField.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, CustomField.Field>
}

extension FieldShape where Model == CustomField.Full, Field == CustomField.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(CustomField.Full.self)
    }
}
