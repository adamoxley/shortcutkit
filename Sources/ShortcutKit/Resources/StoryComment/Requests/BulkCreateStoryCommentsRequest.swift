import Foundation

struct BulkCreateStoryCommentsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the comments to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let comments: [StoryComment.Create]

        enum CodingKeys: String, CodingKey {
            case comments
        }
    }

    let story: Story.ID
    let comments: [StoryComment.Create]
    let fields: Fields<StoryComment.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(comments: comments), encoder: encoder))
    }

    var path: String { "/stories/\(story.rawValue)/comments/bulk" }

    /// The API answers with a page that holds 10 of the new comments unless asked for more, so the page is asked to
    /// hold every comment created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(comments.count))] + fields.queryItems
    }
}
