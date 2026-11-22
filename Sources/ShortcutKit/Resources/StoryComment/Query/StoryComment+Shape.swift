extension StoryComment {
    /// What a story comment operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.stories(id).comments(commentID).get()           // StoryComment.Full
    /// let mine = try await client.stories(id).comments.list(MyComment.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, StoryComment.Field>
}

extension FieldShape where Model == StoryComment.Full, Field == StoryComment.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(StoryComment.Full.self)
    }
}
