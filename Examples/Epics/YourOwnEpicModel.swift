import Foundation
import ShortcutKit

/// A model of your own. It declares the fields it needs, and decodes them with the SDK's field enum, so what is asked
/// for and what is read sit in one type. The properties are not optional unless you make them so. It must have an
/// `id` of type `Epic.ID`, which every request asks for.
struct EpicDeadline: FieldsModel {
    static var fields: Fields<Epic.Field> {
        [.name, .deadline]
    }

    let id: Epic.ID
    let name: String
    let deadline: Date?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Field.self)

        id = try container.decode(Epic.ID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        deadline = try container.decodeIfPresent(Date.self, forKey: .deadline)
    }
}

/// Pass the type where you would pass a shape. The request asks for `EpicDeadline.fields` and nothing else, and the
/// result is `EpicDeadline`.
func printDeadlines(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all(EpicDeadline.self, limit: 100, order: .ascending(.updatedAt)) {
        print("\(epic.name)  \(epic.deadline?.formatted(date: .abbreviated, time: .omitted) ?? "no deadline")")
    }
}

func deadline(of id: Epic.ID, with client: ShortcutClient) async throws -> EpicDeadline {
    try await client.epics(id).get(EpicDeadline.self)
}

/// An update takes the model type after `with:`, so the changed epic comes back as your model.
func setDeadline(_ id: Epic.ID, to date: Date, with client: ShortcutClient) async throws -> EpicDeadline {
    try await client.epics(id).update(with: .init(deadline: .set(date)), EpicDeadline.self)
}
