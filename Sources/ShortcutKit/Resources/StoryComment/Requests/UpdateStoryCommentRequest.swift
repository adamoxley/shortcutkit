import Foundation

struct UpdateCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: StoryComment.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let story: Story.ID
    let comment: Comment.ID
    let update: StoryComment.Update
    let fields: Fields<StoryComment.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/stories/\(story.rawValue)/comments/\(comment.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
