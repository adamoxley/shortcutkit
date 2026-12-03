import Foundation

struct BulkDeleteEpicsRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "epic_ids"
        }
    }

    let ids: [Epic.ID]
    let force: Bool

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/epics/bulk" }
    var queryItems: [URLQueryItem] { force ? [URLQueryItem(name: "force", value: "true")] : [] }
}
