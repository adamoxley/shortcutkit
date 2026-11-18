import Foundation

struct GetEpicHealthRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let epic: Epic.ID
    let health: Epic.Health.ID
    let fields: Fields<Epic.Health.Field>

    var method: HTTPMethod { .get }

    /// The health id is sent in lower case, as the API writes it.
    var path: String { "/epics/\(epic.rawValue)/epic-healths/\(health.rawValue.uuidString.lowercased())" }

    var queryItems: [URLQueryItem] { fields.queryItems }
    var requestedFields: RequestedFields? { .entity(fields) }
}
