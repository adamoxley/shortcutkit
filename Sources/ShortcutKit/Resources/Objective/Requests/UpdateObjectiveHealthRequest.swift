import Foundation

struct UpdateObjectiveHealthRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Epic.Health.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let objective: Objective.ID
    let health: Epic.Health.ID
    let update: Epic.Health.Update
    let fields: Fields<Epic.Health.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }

    /// The health id is sent in lower case, as the API writes it.
    var path: String {
        "/objectives/\(objective.rawValue)/objective-healths/\(health.rawValue.uuidString.lowercased())"
    }

    var queryItems: [URLQueryItem] { fields.queryItems }
}
