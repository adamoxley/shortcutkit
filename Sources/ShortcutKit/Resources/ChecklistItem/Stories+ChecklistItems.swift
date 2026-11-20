import Foundation

extension Stories.ByID {
    /// The operations on one story's checklist items.
    ///
    /// ```swift
    /// for try await item in client.stories(id).checklistItems.all() {
    ///     print(item.description)
    /// }
    /// ```
    public var checklistItems: ChecklistItems {
        ChecklistItems(client: client, story: self.id)
    }

    /// The operations on one story's checklistItems, from ``Stories/ByID/checklistItems``.
    ///
    /// The collection operations (`list`, `all`, `create`) are called on `client.stories(id).checklistItems`. An
    /// operation on one checklist item is called on `client.stories(id).checklistItems(checklistItemID)`, which names
    /// the item once, as the path does.
    ///
    /// Every operation takes a ``ChecklistItem/Shape`` that says what comes back. With none, it is
    /// ``ChecklistItem/Slim``. Pass `.full` for ``ChecklistItem/Full``, or the type of a model of your own.
    public struct ChecklistItems: Sendable {
        let client: ShortcutClient
        let story: Story.ID

        // MARK: - One checklist item

        /// The operations on one checklist item.
        ///
        /// - Parameter id: The checklist item. Take it from a list or from a value that holds it.
        public func callAsFunction(_ id: ChecklistItem.ID) -> ByID {
            ByID(client: client, story: story, id: id)
        }

        // MARK: - List

        /// One page of the story's checklist items, as ``ChecklistItem/Slim`` values. Options are as in
        /// ``list(_:limit:order:ids:)``.
        public func list(
            limit: Int? = nil,
            order: Order<ChecklistItem.OrderField>? = nil,
            ids: [ChecklistItem.ID]? = nil
        ) async throws -> Page<ChecklistItem.Slim> {
            try await list(.slim, limit: limit, order: order, ids: ids)
        }

        /// One page of the story's checklist items, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each checklist item, such as `.full`.
        ///   - limit: How many checklistItems a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the checklistItems are ordered. The API's default applies when `nil`.
        ///   - ids: Only these checklist items are listed. An empty list throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        public func list<Model>(
            _ shape: ChecklistItem.Shape<Model>,
            limit: Int? = nil,
            order: Order<ChecklistItem.OrderField>? = nil,
            ids: [ChecklistItem.ID]? = nil
        ) async throws -> Page<Model> where Model.ID == ChecklistItem.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, ids: ids))
        }

        /// One page of the story's checklist items, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<ChecklistItem.OrderField>? = nil,
            ids: [ChecklistItem.ID]? = nil
        ) async throws -> Page<Model> where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
            try await list(FieldShape<Model, ChecklistItem.Field>(model), limit: limit, order: order, ids: ids)
        }

        /// The page of ``ChecklistItem/Slim`` values that follows one.
        public func list(after cursor: String) async throws -> Page<ChecklistItem.Slim> {
            try await list(after: cursor, .slim)
        }

        /// The page of checklistItems that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each checklist item. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: ChecklistItem.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == ChecklistItem.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, ids: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of checklistItems that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
            try await list(after: cursor, FieldShape<Model, ChecklistItem.Field>(model))
        }

        // MARK: - All

        /// Every checklist item of the story, as ``ChecklistItem/Slim`` values. Options are as in
        /// ``all(_:limit:order:ids:)``.
        public func all(
            limit: Int? = nil,
            order: Order<ChecklistItem.OrderField>? = nil,
            ids: [ChecklistItem.ID]? = nil
        ) -> PageSequence<ChecklistItem.Slim> {
            all(.slim, limit: limit, order: order, ids: ids)
        }

        /// Every checklist item of the story, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: ChecklistItem.Shape<Model>,
            limit: Int? = nil,
            order: Order<ChecklistItem.OrderField>? = nil,
            ids: [ChecklistItem.ID]? = nil
        ) -> PageSequence<Model> where Model.ID == ChecklistItem.ID {
            do {
                let request: PageRequest<Model> = try firstPage(shape, limit: limit, order: order, ids: ids)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every checklist item of the story, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<ChecklistItem.OrderField>? = nil,
            ids: [ChecklistItem.ID]? = nil
        ) -> PageSequence<Model> where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
            all(FieldShape<Model, ChecklistItem.Field>(model), limit: limit, order: order, ids: ids)
        }

        // MARK: - Create

        /// Adds a checklist item to the story and returns it as a ``ChecklistItem/Slim``. See ``create(_:_:)``.
        public func create(_ create: ChecklistItem.Create) async throws -> ChecklistItem.Slim {
            try await self.create(create, .slim)
        }

        /// Adds a checklist item to the story.
        ///
        /// A description or external id outside the limits the API states throws
        /// ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Parameters:
        ///   - create: The item's text, and optionally whether it is done, an external id and where it goes.
        ///   - shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func create<Model>(
            _ create: ChecklistItem.Create,
            _ shape: ChecklistItem.Shape<Model>
        ) async throws -> Model where Model.ID == ChecklistItem.ID {
            let violations = create.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                CreateChecklistItemRequest<Model>(story: story, checklistItem: create, fields: shape.fields)
            ).entity
        }

        /// Adds a checklist item to the story and returns it as a model that declares its own fields.
        public func create<Model: FieldsModel>(
            _ create: ChecklistItem.Create,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
            try await self.create(create, FieldShape<Model, ChecklistItem.Field>(model))
        }

        private func firstPage<Model>(
            _ shape: ChecklistItem.Shape<Model>,
            limit: Int?,
            order: Order<ChecklistItem.OrderField>?,
            ids: [ChecklistItem.ID]?
        ) throws -> PageRequest<Model> where Model.ID == ChecklistItem.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let ids {
                guard !ids.isEmpty else {
                    throw ShortcutError.validation(
                        fields: [.init(name: "ids", reason: "must not be empty")], response: nil)
                }

                parameters.append(
                    URLQueryItem(name: "ids", value: ids.map { String($0.rawValue) }.joined(separator: ",")))
            }

            return PageRequest(
                path: "/stories/\(story.rawValue)/checklist-items",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}

extension Stories.ByID.ChecklistItems {
    /// The operations on one checklist item, from ``Stories/ByID/ChecklistItems/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let story: Story.ID
        let id: ChecklistItem.ID

        /// The checklist item, as a ``ChecklistItem/Slim``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such checklist item.
        public func get() async throws -> ChecklistItem.Slim {
            try await get(.slim)
        }

        /// The checklist item.
        ///
        /// - Parameter shape: What to return, such as `.full`.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such checklist item, and ``ShortcutError/decoding(_:)``
        ///   when the response leaves out a field the shape's model needs.
        public func get<Model>(_ shape: ChecklistItem.Shape<Model>) async throws -> Model
        where Model.ID == ChecklistItem.ID {
            try await client.perform(
                GetChecklistItemRequest<Model>(story: story, checklistItem: id, fields: shape.fields)
            )
            .entity
        }

        /// The checklist item, as a model that declares its own fields.
        public func get<Model: FieldsModel>(_ model: Model.Type) async throws -> Model
        where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
            try await get(FieldShape<Model, ChecklistItem.Field>(model))
        }

        /// Updates the checklist item and returns it as a ``ChecklistItem/Slim`` afterwards. See ``update(with:_:)``.
        public func update(with update: ChecklistItem.Update) async throws -> ChecklistItem.Slim {
            try await self.update(with: update, .slim)
        }

        /// Updates the checklist item and returns it as it is afterwards.
        ///
        /// A description outside the limit the API states throws ``ShortcutError/validation(fields:response:)``, naming
        /// the field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such checklist item.
        public func update<Model>(
            with update: ChecklistItem.Update,
            _ shape: ChecklistItem.Shape<Model>
        ) async throws -> Model where Model.ID == ChecklistItem.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(
                UpdateChecklistItemRequest<Model>(story: story, checklistItem: id, update: update, fields: shape.fields)
            ).entity
        }

        /// Updates the checklist item and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: ChecklistItem.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == ChecklistItem.Field, Model.ID == ChecklistItem.ID {
            try await self.update(with: update, FieldShape<Model, ChecklistItem.Field>(model))
        }

        /// Deletes the checklist item.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such checklist item.
        public func delete() async throws {
            try await client.perform(DeleteChecklistItemRequest(story: story, checklistItem: id))
        }
    }
}
