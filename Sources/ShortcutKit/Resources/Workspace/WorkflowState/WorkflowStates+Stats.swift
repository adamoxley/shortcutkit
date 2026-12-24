extension WorkflowStates.ByID {
    /// Retrieves the number of stories and story templates in the workflow state.
    ///
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such workflow state.
    public func stats() async throws -> WorkflowState.Stats {
        try await client.perform(GetWorkflowStateStatsRequest(id: id)).entity
    }
}
