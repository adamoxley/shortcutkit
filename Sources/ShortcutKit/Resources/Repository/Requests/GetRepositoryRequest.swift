import Foundation

struct GetRepositoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Repository.ID
    let fields: Fields<Repository.Field>

    var method: HTTPMethod { .get }
    var path: String { "/repositories/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
