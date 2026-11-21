import Foundation

extension ShortcutClient {
    /// Operations on branches.
    public var branches: Branches {
        Branches(client: self)
    }
}

/// Operations on branches, reached through ``ShortcutClient/branches``.
///
/// The lists are called on `client.branches`. An operation on one branch is called on
/// `client.branches(id)`, which names the branch once, as the path does. The pull requests and stories of a branch are listed on
/// `client.branches(id).pullRequests` and `.stories`.
///
/// Every operation that returns a branch takes a ``Branch/Shape`` that says what comes back. With none, it is
/// ``Branch/Slim``. Pass `.full` for ``Branch/Full``, or the type of a model of your own.
public struct Branches: Sendable {
    let client: ShortcutClient

    /// The operations on one branch.
    ///
    /// ```swift
    /// let branch = try await client.branches(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The branch. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Branch.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Branch.Listing {
        Branch.Listing(client: client, path: "/branches")
    }

    // MARK: - List

    /// One page of the workspace's branches, as ``Branch/Slim`` values. See ``Branch/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Branch.OrderField>? = nil,
        deleted: Branch.DeletedFilter? = nil
    ) async throws -> Page<Branch.Slim> {
        try await listing.list(limit: limit, order: order, deleted: deleted)
    }

    /// One page of the workspace's branches. See ``Branch/Listing/list(_:limit:order:deleted:)``.
    public func list<Model>(
        _ shape: Branch.Shape<Model>,
        limit: Int? = nil,
        order: Order<Branch.OrderField>? = nil,
        deleted: Branch.DeletedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Branch.ID {
        try await listing.list(shape, limit: limit, order: order, deleted: deleted)
    }

    /// One page of the workspace's branches, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Branch.OrderField>? = nil,
        deleted: Branch.DeletedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Branch.Field, Model.ID == Branch.ID {
        try await listing.list(model, limit: limit, order: order, deleted: deleted)
    }

    /// The page of ``Branch/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Branch.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of branches that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Branch.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Branch.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of branches that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Branch.Field, Model.ID == Branch.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every branch in the workspace, as ``Branch/Slim`` values. See ``Branch/Listing/all(_:limit:order:deleted:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Branch.OrderField>? = nil,
        deleted: Branch.DeletedFilter? = nil
    ) -> PageSequence<Branch.Slim> {
        listing.all(limit: limit, order: order, deleted: deleted)
    }

    /// Every branch in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Branch.Shape<Model>,
        limit: Int? = nil,
        order: Order<Branch.OrderField>? = nil,
        deleted: Branch.DeletedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Branch.ID {
        listing.all(shape, limit: limit, order: order, deleted: deleted)
    }

    /// Every branch in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Branch.OrderField>? = nil,
        deleted: Branch.DeletedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Branch.Field, Model.ID == Branch.ID {
        listing.all(model, limit: limit, order: order, deleted: deleted)
    }
}

extension Branches {
    /// The operations on one branch, from ``Branches/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Branch.ID

        /// The branch, as a ``Branch/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such branch.
        public func get() async throws -> Branch.Slim {
            try await get(.slim)
        }

        /// The branch.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such branch, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Branch.Shape<Model>) async throws -> Model where Model.ID == Branch.ID {
            try await client.perform(GetBranchRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The branch, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Branch.Field, Model.ID == Branch.ID {
            try await get(FieldShape<Model, Branch.Field>(model))
        }
    }
}
