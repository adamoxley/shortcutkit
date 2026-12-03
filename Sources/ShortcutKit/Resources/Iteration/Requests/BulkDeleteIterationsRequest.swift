import Foundation

struct BulkDeleteIterationsRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "iteration_ids"
        }
    }

    let ids: [Iteration.ID]

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/iterations/bulk" }
}
