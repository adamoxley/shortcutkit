import Foundation
import ShortcutKit

/// A model of your own. `@Entity` reads its stored properties and writes what the SDK needs: the fields to ask for, and
/// a decoder that reads each one. It must have an `id`, which every request asks for. A comment's `id` and `text` are
/// optional because the API sends null for a comment that was deleted.
@Entity(EpicComment.Field.self)
struct CommentLine {
    let id: Comment.ID?
    let text: String?
    let author: Member.Slim
    let createdAt: Date
}

/// Pass the type where you would pass a shape. The request asks for `CommentLine.fields` and nothing else, and the
/// result is `CommentLine`.
func printCommentLines(on id: Epic.ID, with client: ShortcutClient) async throws {
    for try await line in client.epics(id).comments.all(CommentLine.self, limit: 50) {
        guard let text = line.text else {
            continue
        }

        print("\(line.createdAt.formatted())  \(line.author.name): \(text)")
    }
}

/// A create takes the model type after the value, so the new comment comes back as your model.
func postLine(_ create: EpicComment.Create, on id: Epic.ID, with client: ShortcutClient) async throws -> CommentLine {
    try await client.epics(id).comments.create(create, CommentLine.self)
}
