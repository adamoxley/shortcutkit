import Foundation

struct UpdateKeyResultRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: KeyResult.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: KeyResult.ID
    let update: KeyResult.Update
    let fields: Fields<KeyResult.Field>

    var method: HTTPMethod { .put(.json(Body(update: update))) }

    /// The id is sent in lower case, as the API writes it.
    var path: String { "/key-results/\(id.rawValue.uuidString.lowercased())" }

    var queryItems: [URLQueryItem] { fields.queryItems }
}
