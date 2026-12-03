import Foundation

struct BulkUpdateTeamsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One team's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Team.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue.uuidString.lowercased(), as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let teams: [Entry]

        enum CodingKeys: String, CodingKey {
            case teams
        }
    }

    let updates: [Team.BulkUpdate]
    let fields: Fields<Team.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(teams: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/teams/bulk" }

    /// The page is asked to hold every team updated, and to include the archived ones. The API leaves archived teams
    /// out of a page by default, so a team that this update archives would be missing from the answer.
    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "limit", value: String(updates.count)),
            URLQueryItem(name: "filter", value: "include_archived"),
        ] + fields.queryItems
    }
}
