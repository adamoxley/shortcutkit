import Foundation

struct DeleteChecklistItemRequest: APIRequest {
    typealias Response = Void

    let story: Story.ID
    let checklistItem: ChecklistItem.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/stories/\(story.rawValue)/checklist-items/\(checklistItem.rawValue)" }
}
