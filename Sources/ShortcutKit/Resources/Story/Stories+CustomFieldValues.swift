import Foundation

extension Stories.ByID {
    /// The custom field values on the story.
    ///
    /// ```swift
    /// for try await item in client.stories(id).customFieldValues.all() {
    ///     print("\(item.field?.name ?? "") = \(item.value)")
    /// }
    /// ```
    ///
    /// The story's own `customFieldValues` field, on ``Story/Full``, holds ten at most.
    public var customFieldValues: StoryCustomFieldValues {
        StoryCustomFieldValues(client: client, story: self.id)
    }

    /// The operations on the custom field values of one story, from ``Stories/ByID/customFieldValues``.
    ///
    /// Every operation returns a ``CustomFieldValue/Full``, as the API does. Pass the type of a model of your own to
    /// ask for fewer fields.
    public struct StoryCustomFieldValues: Sendable {
        let client: ShortcutClient
        let story: Story.ID

        // MARK: - List

        /// One page of the story's custom field values, as ``CustomFieldValue/Full`` values. Options are as in
        /// ``list(_:limit:order:filter:)``.
        public func list(
            limit: Int? = nil,
            order: Order<CustomFieldValue.OrderField>? = nil,
            filter: CustomFieldValue.ListFilter? = nil
        ) async throws -> Page<CustomFieldValue.Full> {
            try await list(.full, limit: limit, order: order, filter: filter)
        }

        /// One page of the story's custom field values, the first or a later one.
        ///
        /// A first page carries the options given. The API rejects a request that sends a cursor together with any
        /// other parameter but `fields`, so a later page, asked for with ``list(after:_:)``, takes no options.
        ///
        /// - Parameters:
        ///   - shape: What to return for each custom field value.
        ///   - limit: How many custom field values a page holds, from 1 to 100. A value outside that range throws
        ///     ``ShortcutError/validation(fields:response:)`` before anything is sent.
        ///   - order: How the custom field values are ordered. The API's default applies when `nil`.
        ///   - filter: Which values are listed. The API's only value is ``CustomFieldValue/ListFilter/all``, and it
        ///     does not say what is listed without it.
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such story.
        public func list<Model>(
            _ shape: CustomFieldValue.Shape<Model>,
            limit: Int? = nil,
            order: Order<CustomFieldValue.OrderField>? = nil,
            filter: CustomFieldValue.ListFilter? = nil
        ) async throws -> Page<Model> where Model.ID == CustomFieldValue.ID {
            try await client.perform(try firstPage(shape, limit: limit, order: order, filter: filter))
        }

        /// One page of the story's custom field values, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<CustomFieldValue.OrderField>? = nil,
            filter: CustomFieldValue.ListFilter? = nil
        ) async throws -> Page<Model> where Model.Field == CustomFieldValue.Field, Model.ID == CustomFieldValue.ID {
            try await list(FieldShape<Model, CustomFieldValue.Field>(model), limit: limit, order: order, filter: filter)
        }

        /// The page of ``CustomFieldValue/Full`` values that follows one.
        public func list(after cursor: String) async throws -> Page<CustomFieldValue.Full> {
            try await list(after: cursor, .full)
        }

        /// The page of custom field values that follows one.
        ///
        /// - Parameters:
        ///   - cursor: The ``Page/nextCursor`` of the previous page.
        ///   - shape: What to return for each custom field value. Use the shape the first page used.
        public func list<Model>(
            after cursor: String,
            _ shape: CustomFieldValue.Shape<Model>
        ) async throws -> Page<Model> where Model.ID == CustomFieldValue.ID {
            let first: PageRequest<Model> = try firstPage(shape, limit: nil, order: nil, filter: nil)

            return try await client.perform(first.next(cursor: cursor))
        }

        /// The page of custom field values that follows one, as a model that declares its own fields.
        public func list<Model: FieldsModel>(
            after cursor: String,
            _ model: Model.Type
        ) async throws -> Page<Model> where Model.Field == CustomFieldValue.Field, Model.ID == CustomFieldValue.ID {
            try await list(after: cursor, FieldShape<Model, CustomFieldValue.Field>(model))
        }

        // MARK: - All

        /// Every custom field value of the story, as ``CustomFieldValue/Full`` values. Options are as in
        /// ``all(_:limit:order:filter:)``.
        public func all(
            limit: Int? = nil,
            order: Order<CustomFieldValue.OrderField>? = nil,
            filter: CustomFieldValue.ListFilter? = nil
        ) -> PageSequence<CustomFieldValue.Full> {
            all(.full, limit: limit, order: order, filter: filter)
        }

        /// Every custom field value of the story, fetched a page at a time as the sequence is read.
        ///
        /// Iterate it with `for try await`. The options apply to the first request and the pages after it follow by
        /// cursor, so they are never sent again, apart from `fields`.
        public func all<Model>(
            _ shape: CustomFieldValue.Shape<Model>,
            limit: Int? = nil,
            order: Order<CustomFieldValue.OrderField>? = nil,
            filter: CustomFieldValue.ListFilter? = nil
        ) -> PageSequence<Model> where Model.ID == CustomFieldValue.ID {
            do {
                let request: PageRequest<Model> = try firstPage(
                    shape, limit: limit, order: order, filter: filter)

                return PageSequence(request: request, client: client)
            } catch {
                return PageSequence { _ in throw error }
            }
        }

        /// Every custom field value of the story, as a model that declares its own fields.
        public func all<Model: FieldsModel>(
            _ model: Model.Type,
            limit: Int? = nil,
            order: Order<CustomFieldValue.OrderField>? = nil,
            filter: CustomFieldValue.ListFilter? = nil
        ) -> PageSequence<Model> where Model.Field == CustomFieldValue.Field, Model.ID == CustomFieldValue.ID {
            all(FieldShape<Model, CustomFieldValue.Field>(model), limit: limit, order: order, filter: filter)
        }

        private func firstPage<Model>(
            _ shape: CustomFieldValue.Shape<Model>,
            limit: Int?,
            order: Order<CustomFieldValue.OrderField>?,
            filter: CustomFieldValue.ListFilter?
        ) throws -> PageRequest<Model> where Model.ID == CustomFieldValue.ID {
            var parameters: [URLQueryItem] = []

            if let limit {
                parameters.append(try Limit(limit).queryItem)
            }

            if let order {
                parameters += order.queryItems
            }

            if let filter {
                parameters.append(filter.queryItem)
            }

            return PageRequest(
                path: "/stories/\(story.rawValue)/custom-field-values",
                parameters: parameters,
                fields: shape.fields.queryItem
            )
        }
    }
}
