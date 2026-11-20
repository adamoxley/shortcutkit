extension Reaction {
    /// What a reaction operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.stories(id).comments(commentID).reactions.create(.init(emoji: ":tada:"))
    /// let full = try await client.stories(id).comments(commentID).reactions.list(.full)
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Reaction.Field>

    /// The fields a list of a comment's reactions can be ordered by.
    public enum OrderField: String, OrderableField {
        /// When each reaction was made.
        case createdAt = "created_at"
    }
}

extension FieldShape where Model == Reaction.Slim, Field == Reaction.Field {
    /// The API's slim form: an identifier, the emoji, and the reaction's address in the API.
    public static var slim: Self {
        Self(Reaction.Slim.self)
    }
}

extension FieldShape where Model == Reaction.Full, Field == Reaction.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Reaction.Full.self)
    }
}
