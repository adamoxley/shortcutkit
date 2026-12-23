import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and
/// a decoder that reads each one. It must have an `id` of type `Epic.ID`, which every request asks for.
@Entity(Epic.Field.self)
struct EpicDeadline {
    let id: Epic.ID
    let name: String
    let deadline: Date?
}

/// Pass the type where you would pass a shape. The request asks for `EpicDeadline.fields` and nothing else, and the
/// result is `EpicDeadline`.
func printDeadlines(with client: ShortcutClient) async throws {
    for try await epic in client.epics.all(EpicDeadline.self, limit: 100, order: .ascending(.updatedAt)) {
        print(epic.name)

        if let deadline = epic.deadline {
            print("  due \(deadline.formatted(date: .abbreviated, time: .omitted))")
        }
    }
}

func deadline(of id: Epic.ID, with client: ShortcutClient) async throws -> EpicDeadline {
    try await client.epics(id).get(EpicDeadline.self)
}

/// An update takes the model type after `with:`, so the changed epic comes back as your model.
func setDeadline(_ id: Epic.ID, to date: Date, with client: ShortcutClient) async throws -> EpicDeadline {
    try await client.epics(id).update(with: .init(deadline: .set(date)), EpicDeadline.self)
}
