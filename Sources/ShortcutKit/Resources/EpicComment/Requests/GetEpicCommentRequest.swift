import Foundation

struct GetEpicCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let epic: Epic.ID
    let comment: Comment.ID
    let fields: Fields<EpicComment.Field>

    var method: HTTPMethod { .get }
    var path: String { "/epics/\(epic.rawValue)/comments/\(comment.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
