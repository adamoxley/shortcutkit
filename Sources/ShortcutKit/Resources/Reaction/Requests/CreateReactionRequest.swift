import Foundation

struct CreateReactionRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let story: Story.ID
    let comment: Comment.ID
    let reaction: Reaction.Create
    let fields: Fields<Reaction.Field>

    var method: HTTPMethod { .post(.json(reaction)) }
    var path: String { "/stories/\(story.rawValue)/comments/\(comment.rawValue)/reactions" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
