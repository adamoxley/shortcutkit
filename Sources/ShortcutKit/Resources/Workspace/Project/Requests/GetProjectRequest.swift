import Foundation

struct GetProjectRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Project.ID
    let fields: Fields<Project.Field>

    var method: HTTPMethod { .get }
    var path: String { "/projects/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
