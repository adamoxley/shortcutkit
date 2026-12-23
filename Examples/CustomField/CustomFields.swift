import Foundation
import ShortcutKit

/// Walks every custom field with `for try await`, which fetches a page at a time as you read. Without a shape each one
/// is a `CustomField.Full`. The API has no create route for custom fields.
func printEveryCustomField(with client: ShortcutClient) async throws {
    for try await field in client.customFields.all() {
        print("\(field.id)  \(field.name)")
    }
}

/// Each is a `CustomField.Full`, which holds the values of an enum field in order. A field that has none has
/// `nil` values.
func printACustomFieldWithItsValues(_ id: CustomField.ID, with client: ShortcutClient) async throws {
    let field = try await client.customFields(id).get()

    print("\(field.name) (\(field.fieldType), \(field.enabled ? "enabled" : "disabled"))")

    guard let values = field.values else {
        return
    }

    for value in values {
        print("  \(value.position)  \(value.value)")
    }
}

/// Changes some fields and leaves the rest. Only what you set is sent. Values can be added, updated and removed
/// without touching the others. Replacing `values` as a whole deletes every existing value you leave out.
func addAValue(to id: CustomField.ID, with client: ShortcutClient) async throws {
    _ = try await client.customFields(id).update(
        with: .init(name: .set("Urgency"), valuesAdd: .set([.init(value: "Urgent", colorKey: .red)]))
    )
}

/// Lists the stories that use a custom field, with the same options as other story lists.
func printTheStories(using id: CustomField.ID, with client: ShortcutClient) async throws {
    for try await story in client.customFields(id).stories.all() {
        print(story.name)
    }
}

/// Deletes a custom field from the workspace. A missing one throws `.notFound`.
func deleteACustomField(_ id: CustomField.ID, with client: ShortcutClient) async throws {
    try await client.customFields(id).delete()
}
