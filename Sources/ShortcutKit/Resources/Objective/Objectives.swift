import Foundation

extension ShortcutClient {
    /// Operations on objectives.
    public var objectives: Objectives {
        Objectives(client: self)
    }
}

/// Operations on objectives, reached through ``ShortcutClient/objectives``.
///
/// `create` and the lists are called on `client.objectives`. An operation on one objective is called on `client.objectives(id)`, which
/// names the objective once, as the path does.
///
/// Every operation that returns an objective takes an ``Objective/Shape`` that says what comes back. With none, it is
/// ``Objective/Slim``. Pass `.full` for ``Objective/Full``, or the type of a model of your own. The shape also decides which
/// `fields` the request sends.
public struct Objectives: Sendable {
    let client: ShortcutClient

    /// The operations on one objective.
    ///
    /// ```swift
    /// let objective = try await client.objectives(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The objective. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Objective.ID) -> ByID {
        ByID(client: client, id: id)
    }

    /// Creates an objective and returns it as a ``Objective/Slim``. See ``create(_:_:)``.
    public func create(_ objective: Objective.Create) async throws -> Objective.Slim {
        try await create(objective, .slim)
    }

    /// Creates an objective and returns it as it is afterwards.
    ///
    /// A name or description outside the limits the API states throws ``ShortcutError/validation(fields:response:)``,
    /// naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - objective: The objective to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ objective: Objective.Create,
        _ shape: Objective.Shape<Model>
    ) async throws -> Model where Model.ID == Objective.ID {
        let violations = objective.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            CreateObjectiveRequest<Model>(objective: objective, fields: shape.fields)
        ).entity
    }

    /// Creates an objective and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ objective: Objective.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Objective.Field, Model.ID == Objective.ID {
        try await create(objective, FieldShape<Model, Objective.Field>(model))
    }
}

extension Objectives {
    /// The operations on one objective, from ``Objectives/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Objective.ID

        /// The objective, as a ``Objective/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective.
        public func get() async throws -> Objective.Slim {
            try await get(.slim)
        }

        /// The objective.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Objective.Shape<Model>) async throws -> Model where Model.ID == Objective.ID {
            try await client.perform(GetObjectiveRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The objective, as a model that declares its own fields.
        ///
        /// ```swift
        /// let objective = try await client.objectives(id).get(MyObjective.self)
        /// ```
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Objective.Field, Model.ID == Objective.ID {
            try await get(FieldShape<Model, Objective.Field>(model))
        }

        /// Updates the objective and returns it as a ``Objective/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Objective.Update) async throws -> Objective.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the objective and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name or description outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - update: What to change. Every field you leave alone stays as it is.
        ///   - shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective.
        public func update<Model>(
            with update: Objective.Update,
            _ shape: Objective.Shape<Model>
        ) async throws -> Model where Model.ID == Objective.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateObjectiveRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the objective and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Objective.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Objective.Field, Model.ID == Objective.ID {
            try await self.update(with: update, FieldShape<Model, Objective.Field>(model))
        }

        /// Deletes the objective.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such objective.
        public func delete() async throws {
            try await client.perform(DeleteObjectiveRequest(id: id))
        }
    }
}
