import Foundation

struct GetObjectiveRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Objective.ID
    let fields: Fields<Objective.Field>

    var method: HTTPMethod { .get }
    var path: String { "/objectives/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
