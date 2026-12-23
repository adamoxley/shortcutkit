import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and
/// a decoder that reads each one. It must have an `id`, which every request asks for. A comment's `id` and `text` are
/// optional because the API sends null for a comment that was deleted.
@Entity(StoryComment.Field.self)
struct StoryCommentLine {
    let id: Comment.ID?
    let text: String?
    let author: Member.Slim
    let createdAt: Date
}

/// Pass the type where you would pass a shape. The request asks for `StoryCommentLine.fields` and nothing else, and the
/// result is `StoryCommentLine`.
func printCommentLines(on id: Story.ID, with client: ShortcutClient) async throws {
    for try await line in client.stories(id).comments.all(StoryCommentLine.self, limit: 50) {
        guard let text = line.text else {
            continue
        }

        print("\(line.createdAt.formatted())  \(line.author.name): \(text)")
    }
}
