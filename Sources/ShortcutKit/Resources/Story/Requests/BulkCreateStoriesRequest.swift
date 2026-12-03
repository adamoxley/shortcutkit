import Foundation

struct BulkCreateStoriesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the stories to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let stories: [Story.Create]

        enum CodingKeys: String, CodingKey {
            case stories
        }
    }

    let stories: [Story.Create]
    let fields: Fields<Story.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(stories: stories), encoder: encoder))
    }

    var path: String { "/stories/bulk" }

    /// The API answers with a page that holds 10 of the new stories unless asked for more, so the page is asked to hold
    /// every story created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(stories.count))] + fields.queryItems
    }
}
