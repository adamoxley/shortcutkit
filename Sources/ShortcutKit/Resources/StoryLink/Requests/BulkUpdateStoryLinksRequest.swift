import Foundation

struct BulkUpdateStoryLinksRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One story link's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: StoryLink.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let storyLinks: [Entry]

        enum CodingKeys: String, CodingKey {
            case storyLinks = "story_links"
        }
    }

    let updates: [StoryLink.BulkUpdate]
    let fields: Fields<StoryLink.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(storyLinks: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/story-links/bulk" }

    /// The page is asked to hold every story link updated. The count is already known to be 1 to 100, which is the
    /// range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(updates.count))] + fields.queryItems
    }
}
