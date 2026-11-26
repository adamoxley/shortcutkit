import Foundation
import ShortcutKit

// A story carries short lists of its own, such as its external links and custom field values, and each holds ten entries
// at most. The lists here read every entry. Each is called on `client.stories(id)`.

/// Prints every external link on a story, in address order.
func printExternalLinks(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await link in client.stories(story).externalLinks.all(order: .ascending(.value)) {
        print(link.value)
    }
}

/// Prints every custom field value on a story, in the order of the custom fields' names.
func printCustomFieldValues(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await value in client.stories(story).customFieldValues.all(order: .ascending(.fieldName)) {
        print("\(value.field?.name ?? "") = \(value.value)")
    }
}

/// Prints every iteration a story has been in, most recently changed first.
func printIterations(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await iteration in client.stories(story).iterations.all(order: .descending(.updatedAt)) {
        print("\(iteration.name): \(iteration.startDate) to \(iteration.endDate)")
    }
}
