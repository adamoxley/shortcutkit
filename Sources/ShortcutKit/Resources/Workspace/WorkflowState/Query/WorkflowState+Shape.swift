extension WorkflowState {
    /// What a workflow state operation returns and which fields it asks the API for.
    ///
    /// ```swift
    /// let summary = try await client.workflowStates(id).get()               // WorkflowState.Summary
    /// let full = try await client.workflowStates(id).get(.full)          // WorkflowState.Full
    /// let mine = try await client.workflowStates.list(MyWorkflowState.self)      // your own FieldsModel
    /// ```
    public typealias Shape<Model: Identifiable & Decodable & Sendable> = FieldShape<Model, WorkflowState.Field>
}

extension FieldShape where Model == WorkflowState.Summary, Field == WorkflowState.Field {
    /// The state's own fields, without its workflow. The spec's `WorkflowState` has no `uri` or `workflow_name`, so this is not ``WorkflowState/Slim``.
    public static var summary: Self {
        Self(WorkflowState.Summary.self)
    }
}

extension FieldShape where Model == WorkflowState.Full, Field == WorkflowState.Field {
    /// Every field. The request names all of them in `fields`.
    public static var full: Self {
        Self(WorkflowState.Full.self)
    }
}
