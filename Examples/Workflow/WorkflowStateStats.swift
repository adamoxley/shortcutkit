import ShortcutKit

/// Prints the number of stories and story templates in each state of a workflow.
func printStoryCountsByState(of workflow: Workflow.ID, with client: ShortcutClient) async throws {
    for try await state in client.workflows(workflow).states.all() {
        let stats = try await client.workflowStates(state.id).stats()

        print("\(state.name): \(stats.numStories) stories, \(stats.numStoryTemplates) story templates")
    }
}
