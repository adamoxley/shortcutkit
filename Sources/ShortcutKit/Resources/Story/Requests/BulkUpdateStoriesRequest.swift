import Foundation

struct BulkUpdateStoriesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One story's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Story.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let stories: [Entry]

        enum CodingKeys: String, CodingKey {
            case stories
        }
    }

    let updates: [Story.BulkUpdate]
    let archived: Story.ArchivedFilter?
    let fields: Fields<Story.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(stories: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/stories/bulk" }

    /// The page is asked to hold every story updated. Archived ones are left off it unless `archived` says to include
    /// them, which is what the API does when no filter is sent.
    var queryItems: [URLQueryItem] {
        var items = [URLQueryItem(name: "limit", value: String(updates.count))]

        if let archived {
            items.append(archived.queryItem)
        }

        return items + fields.queryItems
    }
}
