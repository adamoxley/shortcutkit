import Foundation

struct GetChecklistItemRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let story: Story.ID
    let checklistItem: ChecklistItem.ID
    let fields: Fields<ChecklistItem.Field>

    var method: HTTPMethod { .get }
    var path: String { "/stories/\(story.rawValue)/checklist-items/\(checklistItem.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
