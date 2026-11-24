import Foundation

struct GetEpicStatsRequest: APIRequest {
    typealias Response = EntityResponse<Epic.Stats>

    let id: Epic.ID

    var method: HTTPMethod { .get }

    /// The route takes no `fields`, so none is sent.
    var path: String { "/epics/\(id.rawValue)/stats" }
}
