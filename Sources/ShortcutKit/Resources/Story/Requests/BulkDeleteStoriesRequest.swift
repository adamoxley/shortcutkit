import Foundation

struct BulkDeleteStoriesRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "story_ids"
        }
    }

    let ids: [Story.ID]
    let force: Bool

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/stories/bulk" }
    var queryItems: [URLQueryItem] { force ? [URLQueryItem(name: "force", value: "true")] : [] }
}
