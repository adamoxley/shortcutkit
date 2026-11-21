import Foundation

struct GetCommitRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Commit.ID
    let fields: Fields<Commit.Field>

    var method: HTTPMethod { .get }
    var path: String { "/commits/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
