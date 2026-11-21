import Foundation
import ShortcutKit

/// Walks every workflow with `for try await`, which fetches a page at a time as you read. Without a shape each one is a
/// `Workflow.Summary`: its own fields, without the embedded lists. The workflow routes are read-only.
func printEveryWorkflow(with client: ShortcutClient) async throws {
    for try await workflow in client.workflows.all() {
        print("#\(workflow.id)  \(workflow.name)")
    }
}

/// `.full` adds the default state and the embedded lists of teams and states, which hold the first few items: read a
/// list's total for the count.
func printAWorkflowInFull(_ id: Workflow.ID, with client: ShortcutClient) async throws {
    let workflow = try await client.workflows(id).get(.full)

    print("\(workflow.name) starts in \(workflow.defaultWorkflowState.name)")
    print("\(workflow.workflowStates.total) states, \(workflow.teams.total) teams")
}

/// The states, teams and stories of one workflow are listed on `states`, `teams` and `stories` of that workflow, and
/// the workflows of a team on `workflows` of the team.
func printTheStates(of workflow: Workflow.ID, with client: ShortcutClient) async throws {
    for try await state in client.workflows(workflow).states.all() {
        print("\(state.position)  \(state.name) (\(state.type.rawValue), \(state.numStories) stories)")
    }
}

/// A workflow state has its own routes too: list every state in the workspace, get one, or list the stories in it.
func printTheStories(inState state: WorkflowState.ID, with client: ShortcutClient) async throws {
    for try await story in client.workflowStates(state).stories.all(order: .descending(.updatedAt)) {
        print(story.name)
    }
}
