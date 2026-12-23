import Foundation

extension Stories.ByID.Comments {
    // MARK: - Bulk create

    /// Creates several comments in one call and returns them as ``StoryComment/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ comments: [StoryComment.Create]) async throws -> Page<StoryComment.Full> {
        try await create(comments, .full)
    }

    /// Creates 1 to 100 comments in one call and returns them as the API answers: a page of the new comments.
    ///
    /// The request asks for a page as large as the number of comments, so every new comment is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a comment with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected comment
    /// is named by its place in `comments`, such as `comments[2].name`. When the API rejects one, it creates none.
    ///
    /// - Parameters:
    ///   - comments: The comments to create, from 1 to 100.
    ///   - shape: What to return for each comment.
    public func create<Model>(
        _ comments: [StoryComment.Create],
        _ shape: StoryComment.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Comment.ID? {
        let violations = Self.violations(of: comments.map { $0.violations() }, count: comments.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateStoryCommentsRequest<Model>(story: story, comments: comments, fields: shape.fields))
    }

    /// Creates several comments in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ comments: [StoryComment.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
        try await create(comments, FieldShape<Model, StoryComment.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several comments in one call and returns them as ``StoryComment/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(_ updates: [StoryComment.BulkUpdate]) async throws -> Page<StoryComment.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 comments in one call and returns them as the API answers: a page of the updated comments.
    ///
    /// Only the fields set in each update are sent. The page holds every comment updated and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside the limits a single
    /// update states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update
    /// is named by its place in `updates`, such as `comments[2].name`. An id that is not a comment is answered with the
    /// same error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each comment to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each comment.
    public func update<Model>(
        _ updates: [StoryComment.BulkUpdate],
        _ shape: StoryComment.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Comment.ID? {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateStoryCommentsRequest<Model>(story: story, updates: updates, fields: shape.fields))
    }

    /// Updates several comments in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [StoryComment.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == StoryComment.Field, Model.ID == Comment.ID? {
        try await update(updates, FieldShape<Model, StoryComment.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 comments in one call.
    ///
    /// An id that is not a comment throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted.
    /// A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The comments to delete, from 1 to 100.
    public func delete(_ ids: [Comment.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "comment_ids", reason: "must be 1 to 100 comments")], response: nil)
        }

        try await client.perform(BulkDeleteStoryCommentsRequest(story: story, ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `comments`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "comments", reason: "must be 1 to 100 comments")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "comments[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
