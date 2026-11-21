extension Workflow {
    /// What a workflow operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let summary = try await client.workflows(id).get()               // Workflow.Summary
    /// let full = try await client.workflows(id).get(.full)          // Workflow.Full
    /// let mine = try await client.workflows.list(MyWorkflow.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, Workflow.Field>
}

extension FieldShape where Model == Workflow.Summary, Field == Workflow.Field {
    /// The workflow's own fields, without its embedded lists. The spec's `Workflow` has no `uri`, so this is not ``Workflow/Slim``.
    public static var summary: Self {
        Self(Workflow.Summary.self)
    }
}

extension FieldShape where Model == Workflow.Full, Field == Workflow.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(Workflow.Full.self)
    }
}
