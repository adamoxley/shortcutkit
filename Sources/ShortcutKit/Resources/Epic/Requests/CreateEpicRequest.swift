import Foundation

struct CreateEpicRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let epic: Epic.Create
    let fields: Fields<Epic.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(epic, encoder: encoder))
    }

    var path: String { "/epics" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
