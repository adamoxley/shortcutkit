import Foundation

extension ShortcutClient {
    /// Operations on pull requests.
    public var pullRequests: PullRequests {
        PullRequests(client: self)
    }
}

/// Operations on pull requests, reached through ``ShortcutClient/pullRequests``.
///
/// The lists are called on `client.pullRequests`. An operation on one pull request is called on
/// `client.pullRequests(id)`, which names the pull request once, as the path does. The stories of a pull request are listed on
/// `client.pullRequests(id).stories`.
///
/// Every operation that returns a pull request takes a ``PullRequest/Shape`` that says what comes back. With none, it is
/// ``PullRequest/Summary``. Pass `.full` for ``PullRequest/Full``, or the type of a model of your own.
public struct PullRequests: Sendable {
    let client: ShortcutClient

    /// The operations on one pull request.
    ///
    /// ```swift
    /// let request = try await client.pullRequests(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The pull request. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: PullRequest.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: PullRequest.Listing {
        PullRequest.Listing(client: client, path: "/pull-requests")
    }

    // MARK: - List

    /// One page of the workspace's pull requests, as ``PullRequest/Summary`` values. See ``PullRequest/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<PullRequest.OrderField>? = nil,
        closed: PullRequest.ClosedFilter? = nil
    ) async throws -> Page<PullRequest.Summary> {
        try await listing.list(limit: limit, order: order, closed: closed)
    }

    /// One page of the workspace's pull requests. See ``PullRequest/Listing/list(_:limit:order:closed:)``.
    public func list<Model>(
        _ shape: PullRequest.Shape<Model>,
        limit: Int? = nil,
        order: Order<PullRequest.OrderField>? = nil,
        closed: PullRequest.ClosedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == PullRequest.ID {
        try await listing.list(shape, limit: limit, order: order, closed: closed)
    }

    /// One page of the workspace's pull requests, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<PullRequest.OrderField>? = nil,
        closed: PullRequest.ClosedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
        try await listing.list(model, limit: limit, order: order, closed: closed)
    }

    /// The page of ``PullRequest/Summary`` values that follows one.
    public func list(after cursor: String) async throws -> Page<PullRequest.Summary> {
        try await listing.list(after: cursor)
    }

    /// The page of pull requests that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: PullRequest.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == PullRequest.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of pull requests that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every pull request in the workspace, as ``PullRequest/Summary`` values. See ``PullRequest/Listing/all(_:limit:order:closed:)``.
    public func all(
        limit: Int? = nil,
        order: Order<PullRequest.OrderField>? = nil,
        closed: PullRequest.ClosedFilter? = nil
    ) -> PageSequence<PullRequest.Summary> {
        listing.all(limit: limit, order: order, closed: closed)
    }

    /// Every pull request in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: PullRequest.Shape<Model>,
        limit: Int? = nil,
        order: Order<PullRequest.OrderField>? = nil,
        closed: PullRequest.ClosedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == PullRequest.ID {
        listing.all(shape, limit: limit, order: order, closed: closed)
    }

    /// Every pull request in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<PullRequest.OrderField>? = nil,
        closed: PullRequest.ClosedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
        listing.all(model, limit: limit, order: order, closed: closed)
    }
}

extension PullRequests {
    /// The operations on one pull request, from ``PullRequests/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: PullRequest.ID

        /// The pull request, as a ``PullRequest/Summary``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such pull request.
        public func get() async throws -> PullRequest.Summary {
            try await get(.summary)
        }

        /// The pull request.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such pull request, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: PullRequest.Shape<Model>) async throws -> Model
        where Model.ID == PullRequest.ID {
            try await client.perform(GetPullRequestRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The pull request, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == PullRequest.Field, Model.ID == PullRequest.ID {
            try await get(FieldShape<Model, PullRequest.Field>(model))
        }
    }
}
