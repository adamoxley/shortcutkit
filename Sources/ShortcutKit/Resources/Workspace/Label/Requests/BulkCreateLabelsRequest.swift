import Foundation

struct BulkCreateLabelsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the labels to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let labels: [Label.Create]

        enum CodingKeys: String, CodingKey {
            case labels
        }
    }

    let labels: [Label.Create]
    let fields: Fields<Label.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(labels: labels), encoder: encoder))
    }

    var path: String { "/labels/bulk" }

    /// The API answers with a page that holds 10 of the new labels unless asked for more, so the page is asked to hold
    /// every label created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(labels.count))] + fields.queryItems
    }
}
