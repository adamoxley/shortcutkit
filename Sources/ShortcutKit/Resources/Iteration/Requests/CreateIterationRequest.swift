import Foundation

struct CreateIterationRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let iteration: Iteration.Create
    let fields: Fields<Iteration.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(iteration, encoder: encoder))
    }

    var path: String { "/iterations" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
