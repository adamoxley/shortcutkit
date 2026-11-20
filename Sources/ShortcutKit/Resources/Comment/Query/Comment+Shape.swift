extension Comment {
    /// What a comment operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.stories(id).comments(commentID).get()            // Comment.Slim
    /// let full = try await client.stories(id).comments(commentID).get(.full)       // Comment.Full
    /// let mine = try await client.stories(id).comments.list(MyComment.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Comment.Field>
}

extension FieldShape where Model == Comment.Slim, Field == Comment.Field {
    /// The API's slim form: whether the comment was deleted, and its text, identifier and addresses.
    public static var slim: Self {
        Self(Comment.Slim.self)
    }
}

extension FieldShape where Model == Comment.Full, Field == Comment.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Comment.Full.self)
    }
}
