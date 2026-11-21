extension StoryLink {
    /// What a story link operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let slim = try await client.storyLinks(id).get()               // StoryLink.Slim
    /// let full = try await client.storyLinks(id).get(.full)          // StoryLink.Full
    /// let mine = try await client.storyLinks.list(MyStoryLink.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, StoryLink.Field>
}

extension FieldShape where Model == StoryLink.Slim, Field == StoryLink.Field {
    /// The API's slim form: an identifier, a name, and the story link's addresses on the web and in the API.
    public static var slim: Self {
        Self(StoryLink.Slim.self)
    }
}

extension FieldShape where Model == StoryLink.Full, Field == StoryLink.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(StoryLink.Full.self)
    }
}
