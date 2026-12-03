extension StoryLink {
    /// One story link's update in a bulk update: the story link and the fields to change on it.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    public struct BulkUpdate: Sendable {
        /// The story link to update.
        public var id: StoryLink.ID

        /// The fields to change on it. Only the ones you set are sent.
        public var fields: Update

        public init(id: StoryLink.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
