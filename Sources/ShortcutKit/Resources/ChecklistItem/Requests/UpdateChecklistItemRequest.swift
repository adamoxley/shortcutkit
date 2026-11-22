import Foundation

struct UpdateChecklistItemRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    /// The body of the update: the changed fields, written through ``UpdateBody``.
    struct Body: Encodable, Sendable {
        let update: ChecklistItem.Update

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try update.write(to: &body)
        }
    }

    let story: Story.ID
    let checklistItem: ChecklistItem.ID
    let update: ChecklistItem.Update
    let fields: Fields<ChecklistItem.Field>

    var method: HTTPMethod { .patch(.json(Body(update: update))) }
    var path: String { "/stories/\(story.rawValue)/checklist-items/\(checklistItem.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
