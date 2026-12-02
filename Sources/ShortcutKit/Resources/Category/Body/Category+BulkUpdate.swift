extension Category {
    /// One category's update in a bulk update: the category and the fields to change on it.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    ///
    /// ```swift
    /// let rename = Category.BulkUpdate(id: growth, fields: .init(name: .set("Growth and retention")))
    /// ```
    public struct BulkUpdate: Sendable {
        /// The category to update.
        public var id: Category.ID

        /// The fields to change on it. Only the ones you set are sent.
        public var fields: Update

        public init(id: Category.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
