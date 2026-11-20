import Foundation

struct CreateChecklistItemRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let story: Story.ID
    let checklistItem: ChecklistItem.Create
    let fields: Fields<ChecklistItem.Field>

    var method: HTTPMethod { .post(.json(checklistItem)) }
    var path: String { "/stories/\(story.rawValue)/checklist-items" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
