import Foundation

struct UpdateEpicCommentRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: EpicComment.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let epic: Epic.ID
    let comment: Comment.ID
    let update: EpicComment.Update
    let fields: Fields<EpicComment.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/epics/\(epic.rawValue)/comments/\(comment.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
