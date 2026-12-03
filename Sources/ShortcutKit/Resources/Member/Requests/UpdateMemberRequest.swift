import Foundation

struct UpdateMemberRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Member.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Member.ID
    let update: Member.Update
    let fields: Fields<Member.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }

    /// The id is sent in lower case, as the API writes it.
    var path: String { "/members/\(id.rawValue.uuidString.lowercased())" }

    var queryItems: [URLQueryItem] { fields.queryItems }
}
