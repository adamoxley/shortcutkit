extension Epic.Workflow {
    /// What the epic workflow operation returns and which fields it asks the API for.
    ///
    /// The workflow has no slim form in the API, so there is no `.slim`.
    ///
    /// ```swift
    /// let full = try await client.epicWorkflow.get()                              // Epic.Workflow.Full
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
