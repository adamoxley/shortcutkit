# Workflow examples

How to use ShortcutKit's workflow and workflow state operations. They assume you have already added ShortcutKit to your
package or project as a dependency and imported it. Both resources are read-only in the API.

| File | Shows |
|---|---|
| `ListWorkflows.swift` | Walking every workflow, getting one in full, listing a workflow's states, and listing the stories in a state |

The lists are called on `client.workflows` and `client.workflowStates`, and an operation on one is called on
`client.workflows(id)` and `client.workflowStates(id)`.

What an operation returns depends on the shape you pass:

| You pass | You get |
|---|---|
| nothing, or `.summary` | `Workflow.Summary` or `WorkflowState.Summary`: the fields of the entity itself, without embedded lists |
| `.full` | `Workflow.Full` or `WorkflowState.Full`: every field the spec describes |
| `MyModel.self` | your own model that conforms to `FieldsModel` |

The spec's `Workflow` and `WorkflowState` have no `uri` (or, for a state, `workflow_name`), so the default is not the
`Slim` form that other resources embed.
