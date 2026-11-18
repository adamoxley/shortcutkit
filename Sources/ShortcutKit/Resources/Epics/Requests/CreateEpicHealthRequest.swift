import Foundation

struct CreateEpicHealthRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let epic: Epic.ID
    let body: Epic.Health.Create
    let fields: Fields<Epic.Health.Field>

    var method: HTTPMethod { .post(.json(body)) }
    var path: String { "/epics/\(epic.rawValue)/epic-healths" }
    var queryItems: [URLQueryItem] { fields.queryItems }
    var requestedFields: RequestedFields? { .entity(fields) }
}
