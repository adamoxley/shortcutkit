extension CustomField {
    /// One custom field's update in a bulk update: the custom field and the fields to change on it.
    ///
    /// `fields` is the same ``Update`` a single update takes, so a bulk update changes exactly the fields a single one
    /// does.
    ///
    /// ```swift
    /// let disable = CustomField.BulkUpdate(id: priority, fields: .init(enabled: .set(false)))
    /// ```
    public struct BulkUpdate: Sendable {
        /// The custom field to update.
        public var id: CustomField.ID

        /// The fields to change on it. Only the ones you set are sent.
        public var fields: Update

        public init(id: CustomField.ID, fields: Update) {
            self.id = id
            self.fields = fields
        }
    }
}
