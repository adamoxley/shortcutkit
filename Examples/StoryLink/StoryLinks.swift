import Foundation
import ShortcutKit

/// Walks every story link with `for try await`, which fetches a page at a time as you read. Without a shape each one
/// is a `StoryLink.Slim`: the subject story, the verb and the object story.
func printEveryStoryLink(with client: ShortcutClient) async throws {
    for try await link in client.storyLinks.all() {
        print("\(link.subject.name) \(link.verb.rawValue) \(link.object.name)")
    }
}

/// The links of one story are listed on `storyLinks` of that story, with the same options.
func printTheLinks(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await link in client.stories(story).storyLinks.all() {
        print("\(link.subject.name) \(link.verb.rawValue) \(link.object.name)")
    }
}

/// Creates a link from one typed value: the story that acts, how it acts, and the story it acts on.
func blockAStory(
    _ blocked: Story.ID, by blocker: Story.ID, with client: ShortcutClient
) async throws -> StoryLink.Slim {
    try await client.storyLinks.create(.init(subjectStoryID: blocker, objectStoryID: blocked, verb: .blocks))
}

/// Changes some fields and leaves the rest. Only what you set is sent.
func makeALinkADuplicate(_ id: StoryLink.ID, with client: ShortcutClient) async throws {
    _ = try await client.storyLinks(id).update(with: .init(verb: .set(.duplicates)))
}

/// Gets one story link, with when it was made and last changed, then deletes it. A missing one throws `.notFound`.
func printAndDeleteAStoryLink(_ id: StoryLink.ID, with client: ShortcutClient) async throws {
    let link = try await client.storyLinks(id).get(.full)

    print("Made \(link.createdAt), changed \(link.updatedAt)")

    try await client.storyLinks(id).delete()
}
