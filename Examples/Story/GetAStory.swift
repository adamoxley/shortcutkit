import Foundation
import ShortcutKit

/// Prints one story's detail. `client.stories(id)` names the story once, the way the path does, and an id is its own
/// type, so a `Story.ID` can't be passed where an `Epic.ID` is expected.
func showStory(_ number: Int, with client: ShortcutClient) async throws {
    do {
        let story = try await client.stories(Story.ID(number)).get(.full)  // Story.Full: every field

        let estimate = story.estimate.map(String.init) ?? "none"
        let owners = story.owners.items.map(\.name).joined(separator: ", ")

        print("#\(story.id)  \(story.name)")
        print("type:      \(story.storyType.rawValue)")
        print("state:     \(story.workflowState.name)")
        print("estimate:  \(estimate)")
        print("epic:      \(story.epic?.name ?? "none")")
        print("requester: \(story.requester.name)")
        print("owners:    \(owners)")
        print("blocked:   \(story.blocked)")
        print("url:       \(story.appURL.absoluteString)")
    } catch ShortcutError.notFound {
        print("There is no story \(number).")
    }
}

/// With no shape, a story comes back as a `Story.Slim`: its id, name, and the addresses of its page and of the story in
/// the API. It asks the API for those four fields only.
func showStoryName(_ id: Story.ID, with client: ShortcutClient) async throws {
    let story = try await client.stories(id).get()

    print("\(story.name): \(story.appURL.absoluteString)")
}

/// A story's lists, such as its checklist, hold the first few items and a total. Read `total` for the count.
func showChecklistProgress(_ id: Story.ID, with client: ShortcutClient) async throws {
    let story = try await client.stories(id).get(.full)
    let shown = story.checklistItems.items.count

    print("\(shown) of \(story.checklistItems.total) checklist items: \(story.checklistItems.items.map(\.description))")
}
