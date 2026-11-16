import Foundation

struct GetEpicWorkflowRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Workflow.Entity>

    let fields: Fields<Epic.Workflow.Field>

    var method: HTTPMethod { .get }
    var path: String { "/epic-workflow" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
