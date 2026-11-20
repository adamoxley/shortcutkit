import Foundation

struct DeleteCommentRequest: APIRequest {
    typealias Response = Void

    let story: Story.ID
    let comment: Comment.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/stories/\(story.rawValue)/comments/\(comment.rawValue)" }
}
