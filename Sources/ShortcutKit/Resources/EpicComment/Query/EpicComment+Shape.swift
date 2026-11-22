extension EpicComment {
    /// What an epic comment operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.epics(id).comments(commentID).get()           // EpicComment.Full
    /// let mine = try await client.epics(id).comments.list(MyComment.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, EpicComment.Field>
}

extension FieldShape where Model == EpicComment.Full, Field == EpicComment.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(EpicComment.Full.self)
    }
}
