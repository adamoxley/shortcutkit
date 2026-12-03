import Foundation

struct BulkDeleteObjectivesRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "objective_ids"
        }
    }

    let ids: [Objective.ID]

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/objectives/bulk" }
}
