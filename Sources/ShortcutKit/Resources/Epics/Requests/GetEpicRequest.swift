import Foundation

struct GetEpicRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Entity>

    let id: Epic.ID
    let fields: Fields<Epic.Field>

    var method: HTTPMethod { .get }
    var path: String { "/epics/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
