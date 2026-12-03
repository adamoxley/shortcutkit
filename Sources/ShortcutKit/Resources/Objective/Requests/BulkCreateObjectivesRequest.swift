import Foundation

struct BulkCreateObjectivesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the objectives to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let objectives: [Objective.Create]

        enum CodingKeys: String, CodingKey {
            case objectives
        }
    }

    let objectives: [Objective.Create]
    let fields: Fields<Objective.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(objectives: objectives), encoder: encoder))
    }

    var path: String { "/objectives/bulk" }

    /// The API answers with a page that holds 10 of the new objectives unless asked for more, so the page is asked to hold
    /// every objective created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(objectives.count))] + fields.queryItems
    }
}
