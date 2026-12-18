import Foundation

struct GetIterationStatsRequest: APIRequest {
    typealias Response = EntityResponse<Iteration.Stats>

    let id: Iteration.ID

    var method: HTTPMethod { .get }

    /// The route takes no `fields`, so none is sent.
    var path: String { "/iterations/\(id.rawValue)/stats" }
}
