import Foundation

extension Docs {
    /// Creates several docs in one call and returns the API's page as ``Doc/Full`` values. Options are as in the
    /// overload that takes a shape.
    public func create(_ docs: [Doc.Create]) async throws -> Page<Doc.Full> {
        try await create(docs, .full)
    }

    /// Creates 1 to 100 docs in one call and returns the page the API answers with.
    ///
    /// The spec says the answer is a page of the created docs. The live API answers with a page of the workspace's
    /// docs instead: 10 of them, with ``Page/total`` and ``Page/nextCursor`` for every doc in the workspace, so the
    /// page is not a list of what was created. The SDK returns it as the API sends it.
    ///
    /// A count outside 1 to 100, or a doc with a value outside the limits a single create states, throws
    /// ``ShortcutError/validation(fields:response:)`` before anything is sent. A rejected doc is named by its place in
    /// `docs`, such as `documents[2].title`. The API accepts no collections here, so a doc with
    /// ``Doc/Create/collectionIDs`` set is rejected too. When the API rejects one doc, it creates none.
    ///
    /// - Parameters:
    ///   - docs: The docs to create, from 1 to 100.
    ///   - shape: What to return for each doc.
    public func create<Model>(
        _ docs: [Doc.Create],
        _ shape: Doc.Shape<Model>
    ) async throws -> Page<Model> where Model.ID == Doc.ID {
        let violations = Self.violations(of: docs)

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        return try await client.perform(BulkCreateDocsRequest<Model>(docs: docs, fields: shape.fields))
    }

    /// Creates several docs in one call and returns the API's page as models that declare their own fields.
    public func create<Model: FieldsModel>(
        _ docs: [Doc.Create],
        _ model: Model.Type
    ) async throws -> Page<Model> where Model.Field == Doc.Field, Model.ID == Doc.ID {
        try await create(docs, FieldShape<Model, Doc.Field>(model))
    }

    private static func violations(of docs: [Doc.Create]) -> [ShortcutError.Field] {
        guard (1...100).contains(docs.count) else {
            return [.init(name: "documents", reason: "must be 1 to 100 docs")]
        }

        return docs.enumerated().flatMap { index, doc in
            var fields = doc.violations()

            if doc.collectionIDs != nil {
                fields.append(
                    .init(name: "collection_ids", reason: "can't be set when creating several docs"))
            }

            return fields.map { ShortcutError.Field(name: "documents[\(index)].\($0.name)", reason: $0.reason) }
        }
    }
}
