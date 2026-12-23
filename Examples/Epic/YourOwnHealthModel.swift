import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and
/// a decoder that reads each one. It must have an `id` of type `Epic.Health.ID`, which every request asks for.
@Entity(Epic.Health.Field.self)
struct HealthNote {
    let id: Epic.Health.ID
    let status: Epic.Health.Status
    let text: String?
}

/// Pass the type where you would pass a shape. The request asks for `HealthNote.fields` and nothing else, and the
/// result is `HealthNote`.
func printHealthNotes(of id: Epic.ID, with client: ShortcutClient) async throws {
    for try await note in client.epics(id).health.all(HealthNote.self, limit: 50) {
        print(note.status.rawValue)

        if let text = note.text {
            print("  \(text)")
        }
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
