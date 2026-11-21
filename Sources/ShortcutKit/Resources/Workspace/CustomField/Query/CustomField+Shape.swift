extension CustomField {
    /// What a custom field operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.customFields(id).get()               // CustomField.Slim
    /// let full = try await client.customFields(id).get(.full)          // CustomField.Full
    /// let mine = try await client.customFields.list(MyCustomField.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, CustomField.Field>
}

extension FieldShape where Model == CustomField.Slim, Field == CustomField.Field {
    /// The API's slim form: an identifier, a name, and the custom field's addresses on the web and in the API.
    public static var slim: Self {
        Self(CustomField.Slim.self)
    }
}

extension FieldShape where Model == CustomField.Full, Field == CustomField.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(CustomField.Full.self)
    }
}
