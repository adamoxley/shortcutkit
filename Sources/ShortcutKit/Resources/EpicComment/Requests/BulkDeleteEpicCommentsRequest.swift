import Foundation

struct BulkDeleteEpicCommentsRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "comment_ids"
        }
    }

    let epic: Epic.ID
    let ids: [Comment.ID]

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/epics/\(epic.rawValue)/comments/bulk" }
}
