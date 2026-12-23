import Foundation
import ShortcutKit

/// Walks every template with `for try await`, which fetches a page at a time as you read. Each one is an
/// `EntityTemplate.Full`. With no order the newest change comes first.
func printEveryTemplate(with client: ShortcutClient) async throws {
    for try await template in client.entityTemplates.all(order: .ascending(.updatedAt)) {
        print(template.name)

        if let author = template.author {
            print("  by \(author.name)")
        }
    }
}

/// The story fields a template stores are in `storyContents`. A value the template doesn't set is `nil`, and a list it
/// doesn't set is empty.
func printWhatATemplateSets(_ id: EntityTemplate.ID, with client: ShortcutClient) async throws {
    let contents = try await client.entityTemplates(id).get().storyContents

    if let name = contents.name {
        print(name)
    }

    if let storyType = contents.storyType {
        print("type: \(storyType)")
    }

    for item in contents.tasks {
        print("  \(item.complete ? "[x]" : "[ ]") \(item.description)")
    }
}

/// Creates a story from a template. The API does not apply a template: it stores the story fields and nothing more, and
/// the request that creates a story has no template option. So read the fields and fill in the story yourself, as the
/// Shortcut app does when it opens a new story from a template. A story made this way is not linked to the template.
///
/// A story needs a name and a workflow state, which a template may leave empty, so the caller gives both. The checklist,
/// description, estimate, labels, owners and type come from the template.
func createAStory(
    from template: EntityTemplate.ID, named name: String, in state: WorkflowState.ID, with client: ShortcutClient
) async throws -> Story.Full {
    let contents = try await client.entityTemplates(template).get().storyContents

    return try await client.stories.create(
        .init(
            name: name,
            workflowStateID: state,
            checklistItems: contents.tasks.map { .init(description: $0.description, completed: $0.complete) },
            description: contents.description,
            estimate: contents.estimate,
            labelIDs: contents.labels.map(\.id),
            ownerIDs: contents.owners.map(\.id),
            storyType: contents.storyType))
}

/// Creates a template from one typed value. The API needs a name and the story fields to store, and they can be empty.
/// A name or description over its limit, or a checklist item with no text, throws `.validation` before anything is
/// sent.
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
