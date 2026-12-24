struct GetWorkflowStateStatsRequest: APIRequest {
    typealias Response = EntityResponse<WorkflowState.Stats>

    let id: WorkflowState.ID

    var method: HTTPMethod { .get }

    /// This route takes no `fields`.
    var path: String { "/workflow-states/\(id.rawValue)/stats" }
}
