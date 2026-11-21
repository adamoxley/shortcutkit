import Foundation

struct UpdateStoryLinkRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: StoryLink.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let id: StoryLink.ID
    let update: StoryLink.Update
    let fields: Fields<StoryLink.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/story-links/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
