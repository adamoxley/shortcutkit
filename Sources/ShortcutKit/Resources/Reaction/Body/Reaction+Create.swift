extension Reaction {
    /// A reaction to add to a comment. The API takes the emoji.
    ///
    /// ```swift
    /// let reaction = try await client.stories(id).comments(commentID).reactions.create(.init(emoji: ":tada:"))
    /// ```
    ///
    /// The emoji travels as the short-code the API uses, such as `:tada:`. The SDK has no emoji lookup.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The emoji, as a short-code.
        public var emoji: String
    }
}
