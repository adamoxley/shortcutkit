import Foundation

struct BulkCreateIterationsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the iterations to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let iterations: [Iteration.Create]

        enum CodingKeys: String, CodingKey {
            case iterations
        }
    }

    let iterations: [Iteration.Create]
    let fields: Fields<Iteration.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(iterations: iterations), encoder: encoder))
    }

    var path: String { "/iterations/bulk" }

    /// The API answers with a page that holds 10 of the new iterations unless asked for more, so the page is asked to hold
    /// every iteration created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(iterations.count))] + fields.queryItems
    }
}
