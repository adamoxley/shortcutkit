import Foundation

struct BulkCreateStoryLinksRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the story links to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let storyLinks: [StoryLink.Create]

        enum CodingKeys: String, CodingKey {
            case storyLinks = "story_links"
        }
    }

    let storyLinks: [StoryLink.Create]
    let fields: Fields<StoryLink.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(storyLinks: storyLinks), encoder: encoder))
    }

    var path: String { "/story-links/bulk" }

    /// The API answers with a page that holds 10 of the new story links unless asked for more, so the page is asked to hold
    /// every story link created. The count is already known to be 1 to 100, which is the range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(storyLinks.count))] + fields.queryItems
    }
}
