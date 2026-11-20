import Foundation

struct CreateObjectiveRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let objective: Objective.Create
    let fields: Fields<Objective.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(objective, encoder: encoder))
    }

    var path: String { "/objectives" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
