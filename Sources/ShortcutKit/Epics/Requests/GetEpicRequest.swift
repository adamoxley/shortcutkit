import Foundation

struct GetEpicRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Detail>

    let id: Epic.ID

    var method: HTTPMethod { .get }
    var path: String { "/epics/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { [Epic.Detail.fieldsQuery] }
}
