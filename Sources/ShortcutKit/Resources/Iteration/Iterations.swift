import Foundation

extension ShortcutClient {
    /// Operations on iterations.
    public var iterations: Iterations {
        Iterations(client: self)
    }
}

/// Operations on iterations, reached through ``ShortcutClient/iterations``.
///
/// `create` and the lists are called on `client.iterations`. An operation on one iteration is called on `client.iterations(id)`, which
/// names the iteration once, as the path does.
///
/// Every operation that returns an iteration takes an ``Iteration/Shape`` that says what comes back. With none, it is
/// ``Iteration/Slim``. Pass `.full` for ``Iteration/Full``, or the type of a model of your own. The shape also decides which
/// `fields` the request sends.
public struct Iterations: Sendable {
    let client: ShortcutClient

    /// The operations on one iteration.
    ///
    /// ```swift
    /// let iteration = try await client.iterations(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The iteration. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: Iteration.ID) -> ByID {
        ByID(client: client, id: id)
    }

    /// Creates an iteration and returns it as a ``Iteration/Slim``. See ``create(_:_:)``.
    public func create(_ iteration: Iteration.Create) async throws -> Iteration.Slim {
        try await create(iteration, .slim)
    }

    /// Creates an iteration and returns it as it is afterwards.
    ///
    /// A name or description outside the limits the API states throws ``ShortcutError/validation(fields:response:)``,
    /// naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - iteration: The iteration to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ iteration: Iteration.Create,
        _ shape: Iteration.Shape<Model>
    ) async throws -> Model where Model.ID == Iteration.ID {
        let violations = iteration.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(
            CreateIterationRequest<Model>(iteration: iteration, fields: shape.fields)
        ).entity
    }

    /// Creates an iteration and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ iteration: Iteration.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
        try await create(iteration, FieldShape<Model, Iteration.Field>(model))
    }
}

extension Iterations {
    /// The operations on one iteration, from ``Iterations/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: Iteration.ID

        /// The iteration, as a ``Iteration/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such iteration.
        public func get() async throws -> Iteration.Slim {
            try await get(.slim)
        }

        /// The iteration.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such iteration, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: Iteration.Shape<Model>) async throws -> Model where Model.ID == Iteration.ID {
            try await client.perform(GetIterationRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The iteration, as a model that declares its own fields.
        ///
        /// ```swift
        /// let iteration = try await client.iterations(id).get(MyIteration.self)
        /// ```
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            try await get(FieldShape<Model, Iteration.Field>(model))
        }

        /// Updates the iteration and returns it as a ``Iteration/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: Iteration.Update) async throws -> Iteration.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the iteration and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name or description outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - update: What to change. Every field you leave alone stays as it is.
        ///   - shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such iteration.
        public func update<Model>(
            with update: Iteration.Update,
            _ shape: Iteration.Shape<Model>
        ) async throws -> Model where Model.ID == Iteration.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateIterationRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Updates the iteration and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: Iteration.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == Iteration.Field, Model.ID == Iteration.ID {
            try await self.update(with: update, FieldShape<Model, Iteration.Field>(model))
        }

        /// Deletes the iteration.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such iteration.
        public func delete() async throws {
            try await client.perform(DeleteIterationRequest(id: id))
        }
    }
}
