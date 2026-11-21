import Foundation

struct CreateCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let story: Story.ID
    let comment: StoryComment.Create
    let fields: Fields<StoryComment.Field>

    var method: HTTPMethod { .post(.json(comment)) }
    var path: String { "/stories/\(story.rawValue)/comments" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
