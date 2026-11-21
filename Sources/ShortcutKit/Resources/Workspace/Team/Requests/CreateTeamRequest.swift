import Foundation

struct CreateTeamRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let team: Team.Create
    let fields: Fields<Team.Field>

    var method: HTTPMethod { .post(.json(team)) }
    var path: String { "/teams" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
