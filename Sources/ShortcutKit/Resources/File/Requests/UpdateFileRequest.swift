import Foundation

struct UpdateFileRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: File.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: File.ID
    let update: File.Update
    let fields: Fields<File.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/files/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
