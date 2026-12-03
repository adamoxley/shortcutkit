import Foundation

struct BulkCreateTeamsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the teams to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let teams: [Team.Create]

        enum CodingKeys: String, CodingKey {
            case teams
        }
    }

    let teams: [Team.Create]
    let fields: Fields<Team.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(teams: teams), encoder: encoder))
    }

    var path: String { "/teams/bulk" }

    /// The API answers with a page that holds 10 of the new teams unless asked for more, so the page is asked to hold
    /// every team created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(teams.count))] + fields.queryItems
    }
}
