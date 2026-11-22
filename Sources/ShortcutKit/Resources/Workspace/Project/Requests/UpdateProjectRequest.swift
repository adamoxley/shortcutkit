import Foundation

struct UpdateProjectRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Project.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: Project.ID
    let update: Project.Update
    let fields: Fields<Project.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/projects/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
