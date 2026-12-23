import Foundation

extension Epics.ByID.Comments {
    // MARK: - Bulk create

    /// Creates several comments in one call and returns them as ``EpicComment/Full`` values, with a `nil`
    /// ``EpicComment/Full/uri``. Options are as in the overload that takes a shape.
    public func create(_ comments: [EpicComment.Create]) async throws -> Page<EpicComment.Full> {
        try await create(comments, Self.withoutURI)
    }

    /// Creates 1 to 100 comments in one call and returns them as the API answers: a page of the new comments.
    ///
    /// The request asks for a page as large as the number of comments, so every new comment is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a comment with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected comment
    /// is named by its place in `comments`, such as `comments[2].text`. When the API rejects one, it creates none.
    ///
    /// The API answers a bulk create with a 500 when `uri` is among the fields asked for, after it has created the
    /// comments, so repeating the request would create them again. A shape that asks for `uri`, `.full` and every field
    /// included, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. The overload with no
    /// shape asks for every field but `uri`.
    ///
    /// - Parameters:
    ///   - comments: The comments to create, from 1 to 100.
    ///   - shape: What to return for each comment, which must not include `uri`.
    public func create<Model>(
        _ comments: [EpicComment.Create],
        _ shape: EpicComment.Shape<Model>
    ) async throws -> Page<Model> {
        let violations =
            Self.violations(of: comments.map { $0.violations() }, count: comments.count)
            + Self.violations(of: shape.fields)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateEpicCommentsRequest<Model>(epic: epic, comments: comments, fields: shape.fields))
    }

    /// Creates several comments in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ comments: [EpicComment.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
        try await create(comments, FieldShape<Model, EpicComment.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several comments in one call and returns them as ``EpicComment/Full`` values, with a `nil`
    /// ``EpicComment/Full/uri``. Options are as in the overload that takes a shape.
    public func update(_ updates: [EpicComment.BulkUpdate]) async throws -> Page<EpicComment.Full> {
        try await update(updates, Self.withoutURI)
    }

    /// Updates 1 to 100 comments in one call and returns them as the API answers: a page of the updated comments.
    ///
    /// Only the fields set in each update are sent. The page holds every comment updated and ``Page/nextCursor`` is
    /// `nil`. A count outside 1 to 100, or an update with a value outside the limits a single update states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named by its place
    /// in `updates`, such as `comments[2].text`. An id that is not a comment of the epic is answered with the same
    /// error, and none of the updates is applied.
    ///
    /// As with a bulk create, a shape that asks for `uri`, `.full` and every field included, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent, because the API answers a 500 to it.
    ///
    /// - Parameters:
    ///   - updates: Each comment to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each comment, which must not include `uri`.
    public func update<Model>(
        _ updates: [EpicComment.BulkUpdate],
        _ shape: EpicComment.Shape<Model>
    ) async throws -> Page<Model> {
        let violations =
            Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)
            + Self.violations(of: shape.fields)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateEpicCommentsRequest<Model>(epic: epic, updates: updates, fields: shape.fields))
    }

    /// Updates several comments in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [EpicComment.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == EpicComment.Field, Model.ID == Comment.ID? {
        try await update(updates, FieldShape<Model, EpicComment.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 comments of the epic in one call.
    ///
    /// An id that is not a comment of this epic throws ``ShortcutError/validation(fields:response:)``, and none of them
    /// is deleted. A count outside 1 to 100 throws the same error before anything is sent. A comment that is already
    /// deleted is accepted again.
    ///
    /// - Parameter ids: The comments to delete, from 1 to 100.
    public func delete(_ ids: [Comment.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "comment_ids", reason: "must be 1 to 100 comments")], response: nil)
        }

        try await client.perform(BulkDeleteEpicCommentsRequest(epic: epic, ids: ids))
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

    /// Every field of ``EpicComment/Full`` but `uri`, which is what the bulk calls return when given no shape. `uri` is
    /// left out because the API currently answers a bulk create or update with a 500 when it is asked for.
    private static var withoutURI: EpicComment.Shape<EpicComment.Full> {
        FieldShape(
            fields: Fields<EpicComment.Field>(
                EpicComment.Field.id, EpicComment.Field.text, EpicComment.Field.deleted, EpicComment.Field.author,
                EpicComment.Field.createdAt, EpicComment.Field.updatedAt, EpicComment.Field.parentComment,
                EpicComment.Field.comments, EpicComment.Field.epic, EpicComment.Field.appURL,
                EpicComment.Field.externalID, EpicComment.Field.mentionedMembers, EpicComment.Field.mentionedTeams))
    }

    /// The API currently answers a bulk create or update with a 500 when `uri` is among the fields asked for, and it
    /// has already written the comments by then, so a retry writes them again (seen on 2026-12-10). That is an API
    /// fault. The request is refused here so that it is never made, and this check can go when the API is fixed.
    private static func violations(of fields: Fields<EpicComment.Field>) -> [ShortcutError.Field] {
        guard let names = fields.names, !names.contains("uri") else {
            return [.init(name: "fields", reason: "must not include uri, which the API fails on")]
        }

        return []
    }
}

