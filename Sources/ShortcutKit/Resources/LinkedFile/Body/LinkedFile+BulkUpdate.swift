extension LinkedFile {
    /// One linked file's update in a bulk update: the linked file and the fields to change on it.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    public struct BulkUpdate: Sendable {
        /// The linked file to update.
        public var id: LinkedFile.ID

        /// The fields to change on it. Only the ones you set are sent.
        public var fields: Update

        public init(id: LinkedFile.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
