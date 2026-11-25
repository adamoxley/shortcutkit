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
