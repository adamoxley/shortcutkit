import Foundation

struct BulkDeleteChecklistItemsRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let ids: [Int]

        enum CodingKeys: String, CodingKey {
            case ids = "checklist_item_ids"
        }
    }

    let story: Story.ID
    let ids: [ChecklistItem.ID]

    var method: HTTPMethod { .delete(.json(Body(ids: ids.map { $0.rawValue }))) }
    var path: String { "/stories/\(story.rawValue)/checklist-items/bulk" }
}
