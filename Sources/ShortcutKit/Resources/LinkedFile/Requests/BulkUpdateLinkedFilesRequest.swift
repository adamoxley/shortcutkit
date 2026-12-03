import Foundation

struct BulkUpdateLinkedFilesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One linked file's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: LinkedFile.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let linkedFiles: [Entry]

        enum CodingKeys: String, CodingKey {
            case linkedFiles = "linked_files"
        }
    }

    let updates: [LinkedFile.BulkUpdate]
    let fields: Fields<LinkedFile.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(linkedFiles: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/linked-files/bulk" }

    /// The page is asked to hold every linked file updated. The count is already known to be 1 to 100, which is the range
    /// `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(updates.count))] + fields.queryItems
    }
}
