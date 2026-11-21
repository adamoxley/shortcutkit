import Foundation

extension ShortcutClient {
    /// Operations on projects.
    public var projects: Projects {
        Projects(client: self)
    }
}

/// Operations on projects, reached through ``ShortcutClient/projects``.
///
/// `create` and the lists are called on `client.projects`. An operation on one project is called on
/// `client.projects(id)`, which names the project once, as the path does. The followers and stories of a project are listed
/// on `client.projects(id).followers` and `client.projects(id).stories`, and the projects of a workflow on
/// `client.workflows(id).projects`.
///
/// Every operation that returns a project takes a ``Project/Shape`` that says what comes back. With none, it is
/// ``Project/Slim``. Pass `.full` for ``Project/Full``, or the type of a model of your own.
public struct Projects: Sendable {
    let client: ShortcutClient

    /// The operations on one project.
    ///
    /// ```swift
    /// let project = try await client.projects(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The project. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Project.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: Project.Listing {
        Project.Listing(client: client, path: "/projects")
    }

    // MARK: - List

    /// One page of the workspace's projects, as ``Project/Slim`` values. See ``Project/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<Project.OrderField>? = nil,
        archived: Project.ArchivedFilter? = nil
    ) async throws -> Page<Project.Slim> {
        try await listing.list(limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's projects. See ``Project/Listing/list(_:limit:order:archived:)``.
    public func list<Model>(
        _ shape: Project.Shape<Model>,
        limit: Int? = nil,
        order: Order<Project.OrderField>? = nil,
        archived: Project.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.ID == Project.ID {
        try await listing.list(shape, limit: limit, order: order, archived: archived)
    }

    /// One page of the workspace's projects, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Project.OrderField>? = nil,
        archived: Project.ArchivedFilter? = nil
    ) async throws -> Page<Model> where Model.Field == Project.Field, Model.ID == Project.ID {
        try await listing.list(model, limit: limit, order: order, archived: archived)
    }

    /// The page of ``Project/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<Project.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of projects that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: Project.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Project.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of projects that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Project.Field, Model.ID == Project.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every project in the workspace, as ``Project/Slim`` values. See ``Project/Listing/all(_:limit:order:archived:)``.
    public func all(
        limit: Int? = nil,
        order: Order<Project.OrderField>? = nil,
        archived: Project.ArchivedFilter? = nil
    ) -> PageSequence<Project.Slim> {
        listing.all(limit: limit, order: order, archived: archived)
    }

    /// Every project in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: Project.Shape<Model>,
        limit: Int? = nil,
        order: Order<Project.OrderField>? = nil,
        archived: Project.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.ID == Project.ID {
        listing.all(shape, limit: limit, order: order, archived: archived)
    }

    /// Every project in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<Project.OrderField>? = nil,
        archived: Project.ArchivedFilter? = nil
    ) -> PageSequence<Model> where Model.Field == Project.Field, Model.ID == Project.ID {
        listing.all(model, limit: limit, order: order, archived: archived)
    }

    // MARK: - Create

    /// Creates a project and returns it as a ``Project/Slim``. See ``create(_:_:)``.
    public func create(_ project: Project.Create) async throws -> Project.Slim {
        try await create(project, .slim)
    }

    /// Creates a project and returns it as it is afterwards.
    ///
    /// A name, color, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - project: The project to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ project: Project.Create,
        _ shape: Project.Shape<Model>
    ) async throws -> Model where Model.ID == Project.ID {
        let violations = project.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateProjectRequest<Model>(project: project, fields: shape.fields)).entity
    }

    /// Creates a project and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ project: Project.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Project.Field, Model.ID == Project.ID {
        try await create(project, FieldShape<Model, Project.Field>(model))
    }
}

extension Projects {
    /// The operations on one project, from ``Projects/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Project.ID

        /// The project, as a ``Project/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such project.
        public func get() async throws -> Project.Slim {
            try await get(.slim)
        }

        /// The project.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such project, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Project.Shape<Model>) async throws -> Model where Model.ID == Project.ID {
            try await client.perform(GetProjectRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The project, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Project.Field, Model.ID == Project.ID {
            try await get(FieldShape<Model, Project.Field>(model))
        }

        /// Updates the project and returns it as a ``Project/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Project.Update) async throws -> Project.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the project and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such project.
        public func update<Model>(
            with update: Project.Update,
            _ shape: Project.Shape<Model>
        ) async throws -> Model where Model.ID == Project.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateProjectRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the project and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Project.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Project.Field, Model.ID == Project.ID {
            try await self.update(with: update, FieldShape<Model, Project.Field>(model))
        }

        /// Deletes the project.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such project.
        public func delete() async throws {
            try await client.perform(DeleteProjectRequest(id: id))
        }
    }
}
