import Foundation

struct BulkUpdateIterationsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One iteration's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Iteration.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let iterations: [Entry]

        enum CodingKeys: String, CodingKey {
            case iterations
        }
    }

    let updates: [Iteration.BulkUpdate]
    let fields: Fields<Iteration.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(iterations: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/iterations/bulk" }

    /// The page is asked to hold every iteration updated. The count is already known to be 1 to 100, which is the range
    /// `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(updates.count))] + fields.queryItems
    }
}
