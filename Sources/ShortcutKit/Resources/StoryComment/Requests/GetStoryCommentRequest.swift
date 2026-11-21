import Foundation

struct GetCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let story: Story.ID
    let comment: Comment.ID
    let fields: Fields<StoryComment.Field>

    var method: HTTPMethod { .get }
    var path: String { "/stories/\(story.rawValue)/comments/\(comment.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
