import Foundation

extension ShortcutClient {
    /// Operations on commits.
    public var commits: Commits {
        Commits(client: self)
    }
}

/// Operations on commits, reached through ``ShortcutClient/commits``.
///
/// The lists are called on `client.commits`. An operation on one commit is called on
/// `client.commits(id)`, which names the commit once, as the path does. The stories of a commit are listed on
/// `client.commits(id).stories`.
///
/// Every operation that returns a commit takes a ``Commit/Shape`` that says what comes back. With none, it is
/// ``Commit/Slim``. Pass `.full` for ``Commit/Full``, or the type of a model of your own.
public struct Commits: Sendable {
    let client: ShortcutClient

    /// The operations on one commit.
    ///
    /// ```swift
    /// let commit = try await client.commits(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The commit. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Commit.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Commit.Listing {
        Commit.Listing(client: client, path: "/commits")
    }

    // MARK: - List

    /// One page of the workspace's commits, as ``Commit/Slim`` values. See ``Commit/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Commit.OrderField>? = nil
    ) async throws -> Page<Commit.Slim> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's commits. See ``Commit/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: Commit.Shape<Model>,
        limit: Int? = nil,
        order: Order<Commit.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == Commit.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's commits, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Commit.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == Commit.Field, Model.ID == Commit.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``Commit/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Commit.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of commits that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Commit.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Commit.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of commits that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Commit.Field, Model.ID == Commit.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every commit in the workspace, as ``Commit/Slim`` values. See ``Commit/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Commit.OrderField>? = nil
    ) -> PageSequence<Commit.Slim> {
        listing.all(limit: limit, order: order)
    }

    /// Every commit in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Commit.Shape<Model>,
        limit: Int? = nil,
        order: Order<Commit.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == Commit.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every commit in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Commit.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == Commit.Field, Model.ID == Commit.ID {
        listing.all(model, limit: limit, order: order)
    }
}

extension Commits {
    /// The operations on one commit, from ``Commits/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Commit.ID

        /// The commit, as a ``Commit/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such commit.
        public func get() async throws -> Commit.Slim {
            try await get(.slim)
        }

        /// The commit.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such commit, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Commit.Shape<Model>) async throws -> Model where Model.ID == Commit.ID {
            try await client.perform(GetCommitRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The commit, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Commit.Field, Model.ID == Commit.ID {
            try await get(FieldShape<Model, Commit.Field>(model))
        }
    }
}
