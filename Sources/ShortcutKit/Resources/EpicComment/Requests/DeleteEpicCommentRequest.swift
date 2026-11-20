import Foundation

struct DeleteEpicCommentRequest: APIRequest {
    typealias Response = Void

    let epic: Epic.ID
    let comment: Comment.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/epics/\(epic.rawValue)/comments/\(comment.rawValue)" }
}
