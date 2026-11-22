extension LinkedFile {
    /// What a linked file operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.linkedFiles(id).get()           // LinkedFile.Full
    /// let mine = try await client.linkedFiles.list(MyLinkedFile.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, LinkedFile.Field>
}

extension FieldShape where Model == LinkedFile.Full, Field == LinkedFile.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(LinkedFile.Full.self)
    }
}
