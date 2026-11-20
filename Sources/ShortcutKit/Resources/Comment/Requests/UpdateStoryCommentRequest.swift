import Foundation

struct UpdateCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: Comment.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let story: Story.ID
    let comment: Comment.ID
    let update: Comment.Update
    let fields: Fields<Comment.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/stories/\(story.rawValue)/comments/\(comment.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
