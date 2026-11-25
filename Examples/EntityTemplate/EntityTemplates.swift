import Foundation
import ShortcutKit

/// Walks every template with `for try await`, which fetches a page at a time as you read. Each one is an
/// `EntityTemplate.Full`. With no order the newest change comes first.
func printEveryTemplate(with client: ShortcutClient) async throws {
    for try await template in client.entityTemplates.all(order: .ascending(.updatedAt)) {
        print("\(template.name)  by \(template.author?.name ?? "unknown")")
    }
}

/// What a story made from the template starts with is in `storyContents`. A value the template doesn't set is `nil`, and a
/// list it doesn't set is empty.
func printWhatATemplateSets(_ id: EntityTemplate.ID, with client: ShortcutClient) async throws {
    let contents = try await client.entityTemplates(id).get().storyContents

    print(contents.name ?? "no story name", contents.storyType.map { "\($0)" } ?? "no type")

    for item in contents.tasks {
        print("  \(item.complete ? "[x]" : "[ ]") \(item.description)")
    }
}

/// Creates a template from one typed value. The API needs a name and the story's contents, and the contents can be empty.
/// A name or description over its limit, or a checklist item with no text, throws `.validation` before anything is sent.
func createATemplate(owner: Member.ID, with client: ShortcutClient) async throws -> EntityTemplate.Full {
    try await client.entityTemplates.create(
        .init(
            name: "Bug report",
            storyContents: .init(
                description: "What happened, and what you expected.",
                ownerIDs: [owner],
                storyType: .bug,
                tasks: [.init(description: "Reproduce it"), .init(description: "Write a failing test")])))
}

/// Changes some parts of the story and leaves the rest. Only what you set is sent. An estimate can be set or cleared, a
/// list of labels can be added to or removed from, and the checklist is replaced as a whole.
func changeATemplate(_ id: EntityTemplate.ID, label: Label.ID, with client: ShortcutClient) async throws {
    _ = try await client.entityTemplates(id).update(
        with: .init(
            name: .set("Bug report (new)"),
            storyContents: .set(
                .init(
                    estimate: .clear,
                    labelIDs: .add([label]),
                    tasks: .set([.init(description: "Reproduce it")])))))
}

/// Deletes a template. A missing one throws `.notFound`.
func deleteATemplate(_ id: EntityTemplate.ID, with client: ShortcutClient) async throws {
    try await client.entityTemplates(id).delete()
}
