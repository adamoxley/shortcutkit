extension ChecklistItem {
    /// What a checklist item operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.stories(id).checklistItems(itemID).get()           // ChecklistItem.Full
    /// let mine = try await client.stories(id).checklistItems.list(MyItem.self)        // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, ChecklistItem.Field>

    /// The fields a list of a story's checklist items can be ordered by.
    public enum OrderField: String, OrderableField {
        /// Where each item sits in the checklist.
        case position
    }
}

extension FieldShape where Model == ChecklistItem.Full, Field == ChecklistItem.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(ChecklistItem.Full.self)
    }
}
