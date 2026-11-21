import Foundation

struct GetWorkflowStateRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: WorkflowState.ID
    let fields: Fields<WorkflowState.Field>

    var method: HTTPMethod { .get }
    var path: String { "/workflow-states/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
