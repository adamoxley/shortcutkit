import Foundation

struct UpdateObjectiveRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Objective.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Objective.ID
    let update: Objective.Update
    let fields: Fields<Objective.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(update: update), encoder: encoder))
    }

    var path: String { "/objectives/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
