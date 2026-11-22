import Foundation

struct BulkCreateEpicsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the epics to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let epics: [Epic.Create]
    }

    let epics: [Epic.Create]
    let fields: Fields<Epic.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(epics: epics), encoder: encoder))
    }

    var path: String { "/epics/bulk" }

    /// The API answers with a page that holds 10 of the new epics unless asked for more, so the page is asked to hold
    /// every epic created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(epics.count))] + fields.queryItems
    }
}
