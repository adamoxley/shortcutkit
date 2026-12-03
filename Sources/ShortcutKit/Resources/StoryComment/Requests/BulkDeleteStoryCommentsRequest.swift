import Foundation

struct BulkDeleteStoryCommentsRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "comment_ids"
        }
    }

    let story: Story.ID
    let ids: [Comment.ID]

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/stories/\(story.rawValue)/comments/bulk" }
}
