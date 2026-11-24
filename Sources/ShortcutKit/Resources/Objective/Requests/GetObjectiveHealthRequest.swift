import Foundation

struct GetObjectiveHealthRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let objective: Objective.ID
    let health: Epic.Health.ID
    let fields: Fields<Epic.Health.Field>

    var method: HTTPMethod { .get }

    /// The health id is sent in lower case, as the API writes it.
    var path: String {
        "/objectives/\(objective.rawValue)/objective-healths/\(health.rawValue.uuidString.lowercased())"
    }

    var queryItems: [URLQueryItem] { fields.queryItems }
}
