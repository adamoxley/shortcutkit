import Foundation

struct CreateEpicCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let epic: Epic.ID
    let comment: EpicComment.Create
    let fields: Fields<EpicComment.Field>

    var method: HTTPMethod { .post(.json(comment)) }
    var path: String { "/epics/\(epic.rawValue)/comments" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
