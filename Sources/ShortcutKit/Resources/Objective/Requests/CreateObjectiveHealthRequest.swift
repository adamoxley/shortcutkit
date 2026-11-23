import Foundation

struct CreateObjectiveHealthRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let objective: Objective.ID
    let body: Epic.Health.Create
    let fields: Fields<Epic.Health.Field>

    var method: HTTPMethod { .post(.json(body)) }
    var path: String { "/objectives/\(objective.rawValue)/objective-healths" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
