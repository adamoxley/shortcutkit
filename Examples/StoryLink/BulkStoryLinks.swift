import Foundation
import ShortcutKit

/// Links up to 100 pairs of stories in one call. The page that comes back holds every new link.
func linkSeveralStories(_ first: Story.ID, _ second: Story.ID, _ third: Story.ID, with client: ShortcutClient)
    async throws
{
    _ = try await client.storyLinks.create([
        .init(subjectStoryID: first, objectStoryID: second, verb: .blocks),
        .init(subjectStoryID: second, objectStoryID: third, verb: .relatesTo),
    ])
}

/// Changes up to 100 links in one call, each with its id and the fields to change. Only the fields you set are sent.
func changeLinks(_ ids: (StoryLink.ID, StoryLink.ID), with client: ShortcutClient) async throws {
    _ = try await client.storyLinks.update([
        .init(id: ids.0, fields: .init(verb: .set(.duplicates))),
        .init(id: ids.1, fields: .init(verb: .set(.relatesTo))),
    ])
}

/// Deletes up to 100 links in one call. An id that is not a story link throws `.validation`, and none of them is
/// deleted.
func deleteSeveralLinks(_ ids: [StoryLink.ID], with client: ShortcutClient) async throws {
    try await client.storyLinks.delete(ids)
}
