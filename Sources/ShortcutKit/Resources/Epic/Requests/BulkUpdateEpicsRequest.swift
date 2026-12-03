import Foundation

struct BulkUpdateEpicsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One epic's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Epic.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let epics: [Entry]

        enum CodingKeys: String, CodingKey {
            case epics
        }
    }

    let updates: [Epic.BulkUpdate]
    let fields: Fields<Epic.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(epics: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/epics/bulk" }

    /// The page is asked to hold every epic updated, and to include the archived ones. The API leaves archived epics
    /// out of a page by default, so a epic that this update archives would be missing from the answer.
    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "limit", value: String(updates.count)),
            URLQueryItem(name: "filter", value: "include_archived"),
        ] + fields.queryItems
    }
}
