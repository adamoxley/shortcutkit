import Foundation

struct GetTeamRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Team.ID
    let fields: Fields<Team.Field>

    var method: HTTPMethod { .get }
    var path: String { "/teams/\(id.rawValue.uuidString.lowercased())" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
