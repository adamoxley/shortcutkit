import Foundation

struct GetWorkflowRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Workflow.ID
    let fields: Fields<Workflow.Field>

    var method: HTTPMethod { .get }
    var path: String { "/workflows/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
