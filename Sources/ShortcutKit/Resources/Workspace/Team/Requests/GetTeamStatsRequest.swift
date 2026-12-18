import Foundation

struct GetTeamStatsRequest: APIRequest {
    typealias Response = EntityResponse<Team.Stats>

    let id: Team.ID

    var method: HTTPMethod { .get }

    /// The route takes no `fields`, so none is sent.
    var path: String { "/teams/\(id.rawValue.uuidString.lowercased())/stats" }
}
