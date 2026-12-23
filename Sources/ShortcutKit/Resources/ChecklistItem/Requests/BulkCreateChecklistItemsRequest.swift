import Foundation

struct BulkCreateChecklistItemsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the checklist items to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let checklistItems: [ChecklistItem.Create]

        enum CodingKeys: String, CodingKey {
            case checklistItems = "checklist_items"
        }
    }

    let story: Story.ID
    let checklistItems: [ChecklistItem.Create]
    let fields: Fields<ChecklistItem.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(Body(checklistItems: checklistItems), encoder: encoder))
    }

    var path: String { "/stories/\(story.rawValue)/checklist-items/bulk" }

    /// The API answers with a page that holds 10 of the new checklist items unless asked for more, so the page is asked
    /// to hold every checklist item created. The count is already known to be 1 to 100, which is the range `limit`
    /// accepts.
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "limit", value: String(checklistItems.count))] + fields.queryItems
    }
}
