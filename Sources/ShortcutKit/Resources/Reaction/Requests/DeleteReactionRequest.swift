import Foundation

struct DeleteReactionRequest: APIRequest {
    typealias Response = Void

    let story: Story.ID
    let comment: Comment.ID
    let reaction: Reaction.ID

    var method: HTTPMethod { .delete(nil) }

    /// The reaction id is sent in lower case, as the API writes it.
    var path: String {
        "/stories/\(story.rawValue)/comments/\(comment.rawValue)/reactions/"
            + reaction.rawValue.uuidString.lowercased()
    }
}
