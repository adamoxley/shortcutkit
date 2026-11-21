extension LinkedFile {
    /// What a linked file operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.linkedFiles(id).get()               // LinkedFile.Slim
    /// let full = try await client.linkedFiles(id).get(.full)          // LinkedFile.Full
    /// let mine = try await client.linkedFiles.list(MyLinkedFile.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, LinkedFile.Field>
}

extension FieldShape where Model == LinkedFile.Slim, Field == LinkedFile.Field {
    /// The API's slim form: an identifier, a name, and the linked file's addresses on the web and in the API.
    public static var slim: Self {
        Self(LinkedFile.Slim.self)
    }
}

extension FieldShape where Model == LinkedFile.Full, Field == LinkedFile.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(LinkedFile.Full.self)
    }
}
