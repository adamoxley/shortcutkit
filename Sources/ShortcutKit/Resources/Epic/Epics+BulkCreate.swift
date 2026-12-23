import Foundation

extension Epics {
    /// Creates several epics in one call and returns them as ``Epic/Full`` values. Options are as in the overload that
    /// takes a shape.
    public func create(_ epics: [Epic.Create]) async throws -> Page<Epic.Full> {
        try await create(epics, .full)
    }

    /// Creates 1 to 100 epics in one call and returns them as the API answers: a page of the new epics.
    ///
    /// The request asks for a page as large as the number of epics, so every new epic is on the page and
    /// ``Page/nextCursor`` is `nil`. A count outside 1 to 100, or an epic with a value outside the limits a single
    /// create states, throws ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected epic
    /// is named by its place in `epics`, such as `epics[2].name`.
    ///
    /// - Parameters:
    ///   - epics: The epics to create, from 1 to 100.
    ///   - shape: What to return for each epic.
    public func create<Model>(
        _ epics: [Epic.Create],
        _ shape: Epic.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Epic.ID {
        let violations = Self.violations(of: epics)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkCreateEpicsRequest<Model>(epics: epics, fields: shape.fields))
    }

    /// Creates several epics in one call and returns them as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ epics: [Epic.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Epic.Field, Model.ID == Epic.ID {
        try await create(epics, FieldShape<Model, Epic.Field>(model))
    }

    private static func violations(of epics: [Epic.Create]) -> [ShortcutError.Field] {
        guard (1...100).contains(epics.count) else {
            return [.init(name: "epics", reason: "must be 1 to 100 epics")]
        }

        return epics.enumerated().flatMap { index, epic in
            epic.violations().map { .init(name: "epics[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
