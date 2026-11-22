extension File {
    /// What a file operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.files(id).get()           // File.Full
    /// let mine = try await client.files.list(MyFile.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, File.Field>
}

extension FieldShape where Model == File.Full, Field == File.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(File.Full.self)
    }
}
