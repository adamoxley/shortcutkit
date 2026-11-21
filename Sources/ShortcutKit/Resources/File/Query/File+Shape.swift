extension File {
    /// What a file operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.files(id).get()               // File.Slim
    /// let full = try await client.files(id).get(.full)          // File.Full
    /// let mine = try await client.files.list(MyFile.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, File.Field>
}

extension FieldShape where Model == File.Slim, Field == File.Field {
    /// The API's slim form: an identifier, a name, and the file's addresses on the web and in the API.
    public static var slim: Self {
        Self(File.Slim.self)
    }
}

extension FieldShape where Model == File.Full, Field == File.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(File.Full.self)
    }
}
