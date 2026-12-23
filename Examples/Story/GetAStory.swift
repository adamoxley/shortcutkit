import Foundation
import ShortcutKit

/// Prints one story's detail. `client.stories(id)` names the story once, the way the path does, and an id is its own
/// type, so a `Story.ID` can't be passed where an `Epic.ID` is expected.
func showStory(_ number: Int, with client: ShortcutClient) async throws {
    do {
        let story = try await client.stories(Story.ID(number)).get()  // Story.Full: every field

        let owners = story.owners.items.map(\.name).joined(separator: ", ")

        print("#\(story.id)  \(story.name)")
        print("type:      \(story.storyType.rawValue)")
        print("state:     \(story.workflowState.name)")

        if let estimate = story.estimate {
            print("estimate:  \(estimate)")
        }

        if let epic = story.epic {
            print("epic:      \(epic.name)")
        }

        print("requester: \(story.requester.name)")
        print("owners:    \(owners)")
        print("blocked:   \(story.blocked)")
        print("url:       \(story.appURL.absoluteString)")
    } catch ShortcutError.notFound {
        print("There is no story \(number).")
    }
}

/// A story comes back as a `Story.Full`, with every field the API describes.
func showStoryName(_ id: Story.ID, with client: ShortcutClient) async throws {
    let story = try await client.stories(id).get()

    print("\(story.name): \(story.appURL.absoluteString)")
}

/// A story's lists, such as its checklist, hold the first few items and a total. Read `total` for the count.
func showChecklistProgress(_ id: Story.ID, with client: ShortcutClient) async throws {
    let story = try await client.stories(id).get()
    let shown = story.checklistItems.items.count

    print("\(shown) of \(story.checklistItems.total) checklist items: \(story.checklistItems.items.map(\.description))")
}
