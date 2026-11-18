import Foundation

struct GetEpicWorkflowRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let fields: Fields<Epic.Workflow.Field>

    var method: HTTPMethod { .get }
    var path: String { "/epic-workflow" }
    var queryItems: [URLQueryItem] { fields.queryItems }
    var requestedFields: RequestedFields? { .entity(fields) }
}
