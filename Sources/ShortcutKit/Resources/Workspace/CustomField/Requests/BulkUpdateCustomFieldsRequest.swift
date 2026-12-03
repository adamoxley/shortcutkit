import Foundation

struct BulkUpdateCustomFieldsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One custom field's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: CustomField.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue.uuidString.lowercased(), as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let customFields: [Entry]

        enum CodingKeys: String, CodingKey {
            case customFields = "custom_fields"
        }
    }

    let updates: [CustomField.BulkUpdate]
    let fields: Fields<CustomField.Field>

    var method: HTTPMethod { .patch(.json(Body(customFields: updates.map(Entry.init)))) }
    var path: String { "/custom-fields/bulk" }

    /// The page is asked to hold every custom field updated. The count is already known to be 1 to 100, which is the
    /// range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(updates.count))] + fields.queryItems
    }
}
