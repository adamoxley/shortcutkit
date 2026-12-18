/// Where the values for a search field come from: the SDK call that lists them.
///
/// A field's input is `.lookup(source)` when the value is something the workspace holds, such as a member. Fetch the
/// source, then build the criterion from what comes back.
///
/// ```swift
/// case .lookup(.members):
///     for try await member in client.members.all() {
///         criteria.append(.owner(member))
///     }
/// ```
public enum LookupSource: Sendable, Hashable, CaseIterable {
    /// `client.members.all()`, as ``Member/Full`` values.
    case members

    /// `client.teams.all()`, as ``Team/Full`` values.
    case teams

    /// `client.labels.all()`, as ``Label/Full`` values.
    case labels

    /// The states of the epic workflow, as ``Epic/State/Full`` values, from ``Epic/Workflow/Full``.
    case epicStates

    /// `client.workflowStates.all()`, as ``WorkflowState/Full`` values.
    case workflowStates

    /// `client.objectives.all()`, as ``Objective/Full`` values.
    case objectives

    /// `client.epics.all()`, as ``Epic/Full`` values.
    case epics

    /// `client.workflows.all()`, as ``Workflow/Full`` values.
    case workflows
}
