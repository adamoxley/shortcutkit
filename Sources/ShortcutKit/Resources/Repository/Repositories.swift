import Foundation

extension ShortcutClient {
    /// Operations on repositories.
    public var repositories: Repositories {
        Repositories(client: self)
    }
}

/// Operations on repositories, reached through ``ShortcutClient/repositories``.
///
/// The lists are called on `client.repositories`. An operation on one repository is called on
/// `client.repositories(id)`, which names the repository once, as the path does. The branches, commits and pull requests of a repository are listed on
/// `client.repositories(id).branches`, `.commits` and `.pullRequests`.
///
/// Every operation that returns a repository takes a ``Repository/Shape`` that says what comes back. With none, it is
/// ``Repository/Slim``. Pass `.full` for ``Repository/Full``, or the type of a model of your own.
public struct Repositories: Sendable {
    let client: ShortcutClient

    /// The operations on one repository.
    ///
    /// ```swift
    /// let repository = try await client.repositories(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The repository. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Repository.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Repository.Listing {
        Repository.Listing(client: client, path: "/repositories")
    }

    // MARK: - List

    /// One page of the workspace's repositories, as ``Repository/Slim`` values. See ``Repository/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Repository.OrderField>? = nil
    ) async throws -> Page<Repository.Slim> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's repositories. See ``Repository/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: Repository.Shape<Model>,
        limit: Int? = nil,
        order: Order<Repository.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == Repository.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's repositories, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Repository.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == Repository.Field, Model.ID == Repository.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``Repository/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Repository.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of repositories that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Repository.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Repository.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of repositories that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Repository.Field, Model.ID == Repository.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every repository in the workspace, as ``Repository/Slim`` values. See ``Repository/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Repository.OrderField>? = nil
    ) -> PageSequence<Repository.Slim> {
        listing.all(limit: limit, order: order)
    }

    /// Every repository in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Repository.Shape<Model>,
        limit: Int? = nil,
        order: Order<Repository.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == Repository.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every repository in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Repository.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == Repository.Field, Model.ID == Repository.ID {
        listing.all(model, limit: limit, order: order)
    }
}

extension Repositories {
    /// The operations on one repository, from ``Repositories/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Repository.ID

        /// The repository, as a ``Repository/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such repository.
        public func get() async throws -> Repository.Slim {
            try await get(.slim)
        }

        /// The repository.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such repository, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Repository.Shape<Model>) async throws -> Model where Model.ID == Repository.ID {
            try await client.perform(GetRepositoryRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The repository, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Repository.Field, Model.ID == Repository.ID {
            try await get(FieldShape<Model, Repository.Field>(model))
        }
    }
}
