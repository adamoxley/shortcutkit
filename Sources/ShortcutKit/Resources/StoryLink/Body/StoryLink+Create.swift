extension StoryLink {
    /// A story link to create: how the subject story acts on the object story. The API needs all three.
    ///
    /// ```swift
    /// let link = try await client.storyLinks.create(.init(subjectStoryID: blocker, objectStoryID: blocked, verb: .blocks))
    /// ```
    ///
    /// This covers every field the V4 create accepts, and no other.
    @CreateFields
    public struct Create: Encodable, Sendable {
        /// The story that acts on the object.
        public var subjectStoryID: Story.ID

        /// The story the subject acts on.
        public var objectStoryID: Story.ID

        /// How the subject acts on the object.
        public var verb: StoryLink.Verb

        /// The fields whose value is outside a limit the API states. The API states none, so nothing is checked.
        func violations() -> [ShortcutError.Field] {
            []
        }
    }
}
