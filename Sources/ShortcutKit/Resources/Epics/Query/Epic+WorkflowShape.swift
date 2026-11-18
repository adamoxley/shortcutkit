extension Epic.Workflow {
    /// What the epic workflow operation returns and which fields it asks the API for.
    ///
    /// The workflow has no slim form in the API, so there is no `.slim`.
    ///
    /// ```swift
    /// let full = try await client.epicWorkflow.get()                              // Epic.Workflow.Full
    /// let some = try await client.epicWorkflow.get(.fields([.defaultState]))      // Epic.Workflow.Selection
    /// let mine = try await client.epicWorkflow.get(MyWorkflow.self)               // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Epic.Workflow.Field>
}

extension FieldShape where Model == Epic.Workflow.Full, Field == Epic.Workflow.Field {
    /// Every field. The request leaves `fields` out, so the API returns all of them.
    public static var full: Self {
        Self(Epic.Workflow.Full.self)
    }
}

extension FieldShape where Model == Epic.Workflow.Selection, Field == Epic.Workflow.Field {
    /// Only the fields given, plus `id`. Every property but `id` is optional on the result.
    public static func fields(_ fields: Fields<Epic.Workflow.Field>) -> Self {
        Self(fields: fields)
    }
}
