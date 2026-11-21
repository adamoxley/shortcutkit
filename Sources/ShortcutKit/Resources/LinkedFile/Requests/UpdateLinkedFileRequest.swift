import Foundation

struct UpdateLinkedFileRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: LinkedFile.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: LinkedFile.ID
    let update: LinkedFile.Update
    let fields: Fields<LinkedFile.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/linked-files/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
