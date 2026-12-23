import Foundation

struct BulkUpdateChecklistItemsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One checklist item's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: ChecklistItem.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let checklistItems: [Entry]

        enum CodingKeys: String, CodingKey {
            case checklistItems = "checklist_items"
        }
    }

    let story: Story.ID
    let updates: [ChecklistItem.BulkUpdate]
    let fields: Fields<ChecklistItem.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .patch(.json(Body(checklistItems: updates.map(Entry.init)), encoder: encoder))
    }

    var path: String { "/stories/\(story.rawValue)/checklist-items/bulk" }

    /// The page is asked to hold every checklist item updated. The count is already known to be 1 to 100, which is the
    /// range `limit` accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(updates.count))] + fields.queryItems
    }
}
