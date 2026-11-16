import Foundation

struct UpdateEpicRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Entity>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Epic.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Epic.ID
    let update: Epic.Update
    let fields: Fields<Epic.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(update: update), encoder: encoder))
    }

    var path: String { "/epics/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
