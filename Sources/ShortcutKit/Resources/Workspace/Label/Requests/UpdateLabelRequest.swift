import Foundation

struct UpdateLabelRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Label.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Label.ID
    let update: Label.Update
    let fields: Fields<Label.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/labels/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
