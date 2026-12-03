extension ChecklistItem {
    /// One checklist item's update in a bulk update: the checklist item and the fields to change on it.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    public struct BulkUpdate: Sendable {
        /// The checklist item to update.
        public var id: ChecklistItem.ID

        /// The fields to change on it. Only the ones you set are sent.
        public var fields: Update

        public init(id: ChecklistItem.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
