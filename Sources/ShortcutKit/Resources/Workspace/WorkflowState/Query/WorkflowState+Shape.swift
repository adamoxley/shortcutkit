extension WorkflowState {
    /// What a workflow state operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let full = try await client.workflowStates(id).get()           // WorkflowState.Full
    /// let mine = try await client.workflowStates.list(MyWorkflowState.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, WorkflowState.Field>
}

extension FieldShape where Model == WorkflowState.Full, Field == WorkflowState.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(WorkflowState.Full.self)
    }
}
