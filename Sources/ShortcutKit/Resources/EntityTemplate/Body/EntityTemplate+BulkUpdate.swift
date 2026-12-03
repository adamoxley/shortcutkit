extension EntityTemplate {
    /// One entity template's update in a bulk update: the template and the fields to change on it.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    ///
    /// ```swift
    /// let rename = EntityTemplate.BulkUpdate(id: bugReport, fields: .init(name: .set("Bug")))
    /// ```
    public struct BulkUpdate: Sendable {
        /// The entity template to update.
        public var id: EntityTemplate.ID

        /// The fields to change on it. Only the ones you set are sent.
        public var fields: Update

        public init(id: EntityTemplate.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
