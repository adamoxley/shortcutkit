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

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/story-links/\(id.rawValue)" }

    /// The API takes no `fields` parameter on this route and answers 400 `disallowed-key` to one, so none is sent.
    var queryItems: [URLQueryItem] { [] }
}
