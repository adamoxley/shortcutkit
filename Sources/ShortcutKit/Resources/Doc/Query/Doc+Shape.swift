extension Doc {
    /// What a doc operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let docs = try await client.docs.list()                                   // Page<Doc.Full>
    /// let full = try await client.docs(id).get(content: .markdown)              // Doc.Full
    /// let mine = try await client.docs(id).get(MyDoc.self, content: .html)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Doc.Field>
}

extension FieldShape where Model == Doc.Full, Field == Doc.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Doc.Full.self)
    }
}
