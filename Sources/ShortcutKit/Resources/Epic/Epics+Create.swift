import Foundation

extension Epics {
    /// Creates an epic and returns it as an ``Epic/Slim``. See ``create(_:_:)``.
    public func create(_ epic: Epic.Create) async throws -> Epic.Slim {
        try await create(epic, .slim)
    }

    /// Creates an epic and returns it as it is afterwards.
    ///
    /// A name, description or external id outside the limits the API states throws
    /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
    ///
    /// - Parameters:
    ///   - epic: The epic to create.
    ///   - shape: What to return, such as `.full`.
    public func create<Model>(
        _ epic: Epic.Create,
        _ shape: Epic.Shape<Model>
    ) async throws -> Model where Model.ID == Epic.ID {
        let violations = epic.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(CreateEpicRequest<Model>(epic: epic, fields: shape.fields)).entity
    }

    /// Creates an epic and returns it as a model that declares its own fields.
    public func create<Model: FieldsModel>(
        _ epic: Epic.Create,
        _ model: Model.Type
    ) async throws -> Model where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await create(epic, FieldShape<Model, Epic.Field>(model))
    }
}

extension Epics.ByID {
    /// Deletes the epic.
    ///
    /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such epic.
    public func delete() async throws {
        try await client.perform(DeleteEpicRequest(id: id))
    }
}
