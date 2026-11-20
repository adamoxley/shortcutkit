import Foundation

struct GetIterationRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Iteration.ID
    let fields: Fields<Iteration.Field>

    var method: HTTPMethod { .get }
    var path: String { "/iterations/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
