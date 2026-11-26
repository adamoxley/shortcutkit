extension StoryLink {
    /// The mutations to make to a story link. Every field starts as ``Mutation/unchanged``, so only the fields you set
    /// are sent.
    ///
    /// This covers every field the V4 update accepts, and no other.
    @UpdateFields
    public struct Update: Sendable {
        /// The story the subject acts on.
        public var objectStoryID: Mutation<Story.ID>

        /// The story that acts on the object.
        public var subjectStoryID: Mutation<Story.ID>

        /// How the subject acts on the object.
        public var verb: Mutation<StoryLink.Verb>

        /// The fields whose value is outside a limit the API states. The API states none, so nothing is checked.
        func violations() -> [ShortcutError.Field] {
            []
        }
    }
}
