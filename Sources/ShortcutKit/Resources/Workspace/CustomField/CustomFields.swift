import Foundation

extension ShortcutClient {
    /// Operations on custom fields.
    public var customFields: CustomFields {
        CustomFields(client: self)
    }
}

/// Operations on custom fields, reached through ``ShortcutClient/customFields``.
///
/// The lists are called on `client.customFields`. An operation on one custom field is called on
/// `client.customFields(id)`, which names the custom field once, as the path does. The stories that use a custom field are listed on
/// `client.customFields(id).stories`.
///
/// Every operation that returns a custom field takes a ``CustomField/Shape`` that says what comes back. With none, it is
/// ``CustomField/Slim``. Pass `.full` for ``CustomField/Full``, or the type of a model of your own.
public struct CustomFields: Sendable {
    let client: ShortcutClient

    /// The operations on one custom field.
    ///
    /// ```swift
    /// let field = try await client.customFields(id).get(.full)
    /// ```
    ///
    /// - Parameter id: The custom field. Take it from a list or from a value that holds it.
    public func callAsFunction(_ id: CustomField.ID) -> ByID {
        ByID(client: client, id: id)
    }

    private var listing: CustomField.Listing {
        CustomField.Listing(client: client, path: "/custom-fields")
    }

    // MARK: - List

    /// One page of the workspace's custom fields, as ``CustomField/Slim`` values. See ``CustomField/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<CustomField.OrderField>? = nil
    ) async throws -> Page<CustomField.Slim> {
        try await listing.list(limit: limit, order: order)
    }

    /// One page of the workspace's custom fields. See ``CustomField/Listing/list(_:limit:order:)``.
    public func list<Model>(
        _ shape: CustomField.Shape<Model>,
        limit: Int? = nil,
        order: Order<CustomField.OrderField>? = nil
    ) async throws -> Page<Model> where Model.ID == CustomField.ID {
        try await listing.list(shape, limit: limit, order: order)
    }

    /// One page of the workspace's custom fields, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<CustomField.OrderField>? = nil
    ) async throws -> Page<Model> where Model.Field == CustomField.Field, Model.ID == CustomField.ID {
        try await listing.list(model, limit: limit, order: order)
    }

    /// The page of ``CustomField/Slim`` values that follows one.
    public func list(after cursor: String) async throws -> Page<CustomField.Slim> {
        try await listing.list(after: cursor)
    }

    /// The page of custom fields that follows one. Use the shape the first page used.
    public func list<Model>(
        after cursor: String,
        _ shape: CustomField.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == CustomField.ID {
        try await listing.list(after: cursor, shape)
    }

    /// The page of custom fields that follows one, as a model that declares its own fields.
    public func list<Model: FieldsModel>(
        after cursor: String,
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == CustomField.Field, Model.ID == CustomField.ID {
        try await listing.list(after: cursor, model)
    }

    // MARK: - All

    /// Every custom field in the workspace, as ``CustomField/Slim`` values. See ``CustomField/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<CustomField.OrderField>? = nil
    ) -> PageSequence<CustomField.Slim> {
        listing.all(limit: limit, order: order)
    }

    /// Every custom field in the workspace, fetched a page at a time as the sequence is read.
    public func all<Model>(
        _ shape: CustomField.Shape<Model>,
        limit: Int? = nil,
        order: Order<CustomField.OrderField>? = nil
    ) -> PageSequence<Model> where Model.ID == CustomField.ID {
        listing.all(shape, limit: limit, order: order)
    }

    /// Every custom field in the workspace, as a model that declares its own fields.
    public func all<Model: FieldsModel>(
        _ model: Model.Type,
        limit: Int? = nil,
        order: Order<CustomField.OrderField>? = nil
    ) -> PageSequence<Model> where Model.Field == CustomField.Field, Model.ID == CustomField.ID {
        listing.all(model, limit: limit, order: order)
    }
}

extension CustomFields {
    /// The operations on one custom field, from ``CustomFields/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: CustomField.ID

        /// The custom field, as a ``CustomField/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such custom field.
        public func get() async throws -> CustomField.Slim {
            try await get(.slim)
        }

        /// The custom field.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such custom field, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: CustomField.Shape<Model>) async throws -> Model
        where Model.ID == CustomField.ID {
            try await client.perform(GetCustomFieldRequest<Model>(id: id, fields: shape.fields)).entity
        }

        /// The custom field, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == CustomField.Field, Model.ID == CustomField.ID {
            try await get(FieldShape<Model, CustomField.Field>(model))
        }

        /// Updates the custom field and returns it as a ``CustomField/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: CustomField.Update) async throws -> CustomField.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the custom field and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, color or description outside the limits the API states
        /// throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such custom field.
        public func update<Model>(
            with update: CustomField.Update,
            _ shape: CustomField.Shape<Model>
        ) async throws -> Model where Model.ID == CustomField.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                UpdateCustomFieldRequest<Model>(id: id, update: update, fields: shape.fields)
            )
            .entity
        }

        /// Updates the custom field and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: CustomField.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == CustomField.Field, Model.ID == CustomField.ID {
            try await self.update(with: update, FieldShape<Model, CustomField.Field>(model))
        }

        /// Deletes the custom field.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such custom field.
        public func delete() async throws {
            try await client.perform(DeleteCustomFieldRequest(id: id))
        }
    }
}
