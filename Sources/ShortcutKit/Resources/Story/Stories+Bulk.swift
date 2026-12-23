import Foundation

extension Stories {
    // MARK: - Bulk create

    /// Creates several stories in one call and returns them as ``Story/Full`` values. Options are as in the overload
    /// that takes a shape.
    public func create(_ stories: [Story.Create]) async throws -> Page<Story.Full> {
        try await create(stories, .full)
    }

    /// Creates 1 to 100 stories in one call and returns them as the API answers: a page of the new stories.
    ///
    /// The request asks for a page as large as the number of stories, so every new story is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a story with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected story
    /// is named by its place in `stories`, such as `stories[2].name`. When the API rejects one, it creates none.
    ///
    /// - Parameters:
    ///   - stories: The stories to create, from 1 to 100.
    ///   - shape: What to return for each story.
    public func create<Model>(
        _ stories: [Story.Create],
        _ shape: Story.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Story.ID {
        let violations = Self.violations(of: stories.map { $0.violations() }, count: stories.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateStoriesRequest<Model>(stories: stories, fields: shape.fields))
    }

    /// Creates several stories in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ stories: [Story.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
        try await create(stories, FieldShape<Model, Story.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several stories in one call and returns them as ``Story/Full`` values. Options are as in the overload
    /// that takes a shape.
    public func update(
        _ updates: [Story.BulkUpdate],
        archived: Story.ArchivedFilter? = nil
    ) async throws -> Page<Story.Full> {
        try await update(updates, .full, archived: archived)
    }

    /// Updates 1 to 100 stories in one call and returns them as the API answers: a page of the updated stories.
    ///
    /// Only the fields set in each update are sent. The page holds the stories updated that are not archived, as
    /// the API answers, so one this update archives is not on it. Pass `archived: .include` to have archived ones
    /// on the page too. ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an update with a value outside
    /// the limits a single update states, throws ``ShortcutError/validation(fields:response:)`` before anything is
    /// sent. A rejected update is named by its place in `updates`, such as `stories[2].name`. An id that is not a
    /// story is answered with the same error, and none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each story to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each story.
    ///   - archived: Whether the page includes archived stories. They are left off when `nil`.
    public func update<Model>(
        _ updates: [Story.BulkUpdate],
        _ shape: Story.Shape<Model>,
        archived: Story.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Story.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkUpdateStoriesRequest<Model>(updates: updates, archived: archived, fields: shape.fields))
    }

    /// Updates several stories in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [Story.BulkUpdate],
        _ model: Model.Type,
        archived: Story.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Story.Field, Model.ID == Story.ID {
        try await update(updates, FieldShape<Model, Story.Field>(model), archived: archived)
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 stories in one call.
    ///
    /// An id that is not a story throws ``ShortcutError/validation(fields:response:)``, and none of them is deleted. A
    /// count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The stories to delete, from 1 to 100.
    ///   - force: Whether to delete stories that are not archived. The API deletes only archived ones otherwise.
    public func delete(_ ids: [Story.ID], force: Bool = false) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "story_ids", reason: "must be 1 to 100 stories")], response: nil)
        }

        try await client.perform(BulkDeleteStoriesRequest(ids: ids, force: force))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `stories`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "stories", reason: "must be 1 to 100 stories")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "stories[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
