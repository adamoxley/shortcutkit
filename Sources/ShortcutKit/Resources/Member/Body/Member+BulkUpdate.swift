extension Member {
    /// One member's update in a bulk update: the member and the fields to change on them.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    public struct BulkUpdate: Sendable {
        /// The member to update.
        public var id: Member.ID

        /// The fields to change on them. Only the ones you set are sent.
        public var fields: Update

        public init(id: Member.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
