import Foundation

struct UpdateCustomFieldRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: CustomField.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: CustomField.ID
    let update: CustomField.Update
    let fields: Fields<CustomField.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/custom-fields/\(id.rawValue.uuidString.lowercased())" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
