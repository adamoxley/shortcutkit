# Workflow examples

How to use ShortcutKit's workflow and workflow state operations. They assume you have already added ShortcutKit to your
package or project as a dependency and imported it. Both resources are read-only in the API.

| File | Shows |
|---|---|
| `ListWorkflows.swift` | Walking every workflow, getting one in full, listing a workflow's states, and listing the stories in a state |
| `WorkflowStateStats.swift` | Counting the stories and story templates in each state of a workflow |

The lists are called on `client.workflows` and `client.workflowStates`, and an operation on one is called on
`client.workflows(id)` and `client.workflowStates(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.full` | `Workflow.Full` or `WorkflowState.Full`: every field the spec describes |
| `MyModel.self` | your own model that conforms to `FieldsModel` |
