import Foundation

struct UpdateDocRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Doc.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Doc.ID
    let update: Doc.Update
    let fields: Fields<Doc.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/documents/\(id.rawValue.uuidString.lowercased())" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
