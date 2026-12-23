import Foundation
import ShortcutKit

// A story's own `customFieldValues` holds ten entries at most. The list on `client.stories(id).customFieldValues` reads
// every one, each as a `CustomFieldValue.Full` that names its custom field.

/// Prints every custom field value on a story, in the order of the custom fields' names.
func printCustomFieldValues(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await value in client.stories(story).customFieldValues.all(order: .ascending(.fieldName)) {
        guard let field = value.field else {
            continue
        }

        print("\(field.name) = \(value.value)")
    }
}
