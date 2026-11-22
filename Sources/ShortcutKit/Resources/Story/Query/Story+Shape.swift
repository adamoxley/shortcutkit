extension Story {
    /// What a story operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.stories(id).get()           // Story.Full
    /// let mine = try await client.stories(id).get(MyStory.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Story.Field>
}

extension FieldShape where Model == Story.Full, Field == Story.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Story.Full.self)
    }
}
