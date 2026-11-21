import Foundation

extension ShortcutClient {
    /// Operations on files.
    public var files: Files {
        Files(client: self)
    }
}

/// Operations on files, reached through ``ShortcutClient/files``.
///
/// The lists are called on `client.files`. An operation on one file is called on
/// `client.files(id)`, which names the file once, as the path does. The stories that use a file are listed on
/// `client.files(id).stories`, and a story's files on `client.stories(id).files`.
///
/// Every operation that returns a file takes a ``File/Shape`` that says what comes back. With none, it is
/// ``File/Slim``. Pass `.full` for ``File/Full``, or the type of a model of your own.
public struct Files: Sendable {
    let client: ShortcutClient

    /// The operations on one file.
    ///
    /// ```swift
    /// let file = try await client.files(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The file. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: File.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: File.Listing {
        File.Listing(client: client, path: "/files")
    }

    // MARK: - List

    /// One page of the workspace's files, as ``File/Slim`` values. See ``File/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) async throws -> Page<File.Slim> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's files. See ``File/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: File.Shape<Model>,
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == File.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's files, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == File.Field, Model.ID == File.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``File/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<File.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of files that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: File.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == File.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of files that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == File.Field, Model.ID == File.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every file in the workspace, as ``File/Slim`` values. See ``File/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) -> PageSequence<File.Slim> {
        listing.all(limit: limit, order: order)
    }

    /// Every file in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: File.Shape<Model>,
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == File.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every file in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == File.Field, Model.ID == File.ID {
        listing.all(model, limit: limit, order: order)
    }
}

extension Files {
    /// The operations on one file, from ``Files/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: File.ID

        /// The file, as a ``File/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such file.
        public func get() async throws -> File.Slim {
            try await get(.slim)
        }

        /// The file.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such file, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: File.Shape<Model>) async throws -> Model where Model.ID == File.ID {
            try await client.perform(GetFileRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The file, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == File.Field, Model.ID == File.ID {
            try await get(FieldShape<Model, File.Field>(model))
        }

        /// Deletes the file.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such file.
        public func delete() async throws {
            try await client.perform(DeleteFileRequest(id: id))
        }
    }
}
