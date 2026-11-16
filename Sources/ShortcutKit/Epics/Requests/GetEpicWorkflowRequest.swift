import Foundation

struct GetEpicWorkflowRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Workflow.Summary>

    var method: HTTPMethod { .get }
    var path: String { "/epic-workflow" }
    var queryItems: [URLQueryItem] { [Epic.Workflow.Summary.fieldsQuery] }
}
