extension StoryLink {
    /// What a story link operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.storyLinks(id).get()           // StoryLink.Full
    /// let mine = try await client.storyLinks.list(MyStoryLink.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, StoryLink.Field>
}

extension FieldShape where Model == StoryLink.Full, Field == StoryLink.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(StoryLink.Full.self)
    }
}
