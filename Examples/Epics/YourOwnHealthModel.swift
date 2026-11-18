import Foundation
import ShortcutKit

/// A model of your own. It declares the fields it needs, and decodes them with the SDK's field enum, so what is asked
/// for and what is read sit in one type. The properties are not optional unless you make them so. It must have an
/// `id` of type `Epic.Health.ID`, which every request asks for.
struct HealthNote: FieldsModel {
    static var fields: Fields<Epic.Health.Field> {
        [.status, .text]
    }

    let id: Epic.Health.ID
    let status: Epic.Health.Status
    let text: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Epic.Health.Field.self)

        id = try container.decode(Epic.Health.ID.self, forKey: .id)
        status = try container.decode(Epic.Health.Status.self, forKey: .status)
        text = try container.decodeIfPresent(String.self, forKey: .text)
    }
}

/// Pass the type where you would pass a shape. The request asks for `HealthNote.fields` and nothing else, and the
/// result is `HealthNote`.
func printHealthNotes(of id: Epic.ID, with client: ShortcutClient) async throws {
    for try await note in client.epics(id).health.all(HealthNote.self, limit: 50) {
        print("\(note.status.rawValue)  \(note.text ?? "")")
    }
}

func note(_ healthID: Epic.Health.ID, of id: Epic.ID, with client: ShortcutClient) async throws -> HealthNote {
    try await client.epics(id).health(healthID).get(HealthNote.self)
}

/// A create takes the model type after the value, so the new update comes back as your model.
func postNote(
    _ create: Epic.Health.Create,
    to id: Epic.ID,
    with client: ShortcutClient
) async throws -> HealthNote {
    try await client.epics(id).health.create(create, HealthNote.self)
}
