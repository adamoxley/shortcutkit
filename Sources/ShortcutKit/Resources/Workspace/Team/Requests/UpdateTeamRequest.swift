import Foundation

struct UpdateTeamRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Team.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Team.ID
    let update: Team.Update
    let fields: Fields<Team.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/teams/\(id.rawValue.uuidString.lowercased())" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
