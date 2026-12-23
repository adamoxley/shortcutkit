import Foundation

extension StoryLinks {
    // MARK: - Bulk create

    /// Creates several story links in one call and returns them as ``StoryLink/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ storyLinks: [StoryLink.Create]) async throws -> Page<StoryLink.Full> {
        try await create(storyLinks, .full)
    }

    /// Creates 1 to 100 story links in one call and returns them as the API answers: a page of the new story links.
    ///
    /// The request asks for a page as large as the number of story links, so every new story link is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or a story link with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected story
    /// link is named by its place in `storyLinks`, such as `story_links[2].name`. When the API rejects one, it creates
    /// none.
    ///
    /// - Parameters:
    ///   - storyLinks: The story links to create, from 1 to 100.
    ///   - shape: What to return for each story link.
    public func create<Model>(
        _ storyLinks: [StoryLink.Create],
        _ shape: StoryLink.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == StoryLink.ID {
        let violations = Self.violations(of: storyLinks.map { $0.violations() }, count: storyLinks.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            BulkCreateStoryLinksRequest<Model>(storyLinks: storyLinks, fields: shape.fields))
    }

    /// Creates several story links in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ storyLinks: [StoryLink.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
        try await create(storyLinks, FieldShape<Model, StoryLink.Field>(model))
    }

    // MARK: - Bulk update

    /// Updates several story links in one call and returns them as ``StoryLink/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func update(_ updates: [StoryLink.BulkUpdate]) async throws -> Page<StoryLink.Full> {
        try await update(updates, .full)
    }

    /// Updates 1 to 100 story links in one call and returns them as the API answers: a page of the updated story links.
    ///
    /// Only the fields set in each update are sent. The page holds every story link updated and ``Page/nextCursor`` is
    /// `nil`. A count outside 1 to 100, or an update with a value outside the limits a single update states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected update is named by its place
    /// in `updates`, such as `story_links[2].name`. An id that is not a story link is answered with the same error, and
    /// none of the updates is applied.
    ///
    /// - Parameters:
    ///   - updates: Each story link to update and the fields to change on it, from 1 to 100.
    ///   - shape: What to return for each story link.
    public func update<Model>(
        _ updates: [StoryLink.BulkUpdate],
        _ shape: StoryLink.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == StoryLink.ID {
        let violations = Self.violations(of: updates.map { $0.fields.violations() }, count: updates.count)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkUpdateStoryLinksRequest<Model>(updates: updates, fields: shape.fields))
    }

    /// Updates several story links in one call and returns them as models that declare their own fields.
    public func update<Model: FieldsModel>(
        _ updates: [StoryLink.BulkUpdate],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == StoryLink.Field, Model.ID == StoryLink.ID {
        try await update(updates, FieldShape<Model, StoryLink.Field>(model))
    }

    // MARK: - Bulk delete

    /// Deletes 1 to 100 story links in one call.
    ///
    /// An id that is not a story link throws ``ShortcutError/validation(fields:response:)``, and none of them is
    /// deleted. A count outside 1 to 100 throws the same error before anything is sent.
    ///
    /// - Parameters:
    ///   - ids: The story links to delete, from 1 to 100.
    public func delete(_ ids: [StoryLink.ID]) async throws {
        guard (1...100).contains(ids.count) else {
            throw ShortcutError.validation(
                fields: [.init(name: "story_link_ids", reason: "must be 1 to 100 story links")], response: nil)
        }

        try await client.perform(BulkDeleteStoryLinksRequest(ids: ids))
    }

    /// The violations of a bulk request: the count, then each item's own, named by its place in `story_links`.
    private static func violations(of items: [[ShortcutError.Field]], count: Int) -> [ShortcutError.Field] {
        guard (1...100).contains(count) else {
            return [.init(name: "story_links", reason: "must be 1 to 100 story links")]
        }

        return items.enumerated().flatMap { index, fields in
            fields.map { ShortcutError.Field(name: "story_links[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
