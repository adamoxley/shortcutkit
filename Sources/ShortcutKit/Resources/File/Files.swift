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
/// `client.files(id)`. The stories that use a file are listed on
/// `client.files(id).stories`, and a story's files on `client.stories(id).files`.
///
/// Every operation that returns a file takes a ``File/Shape`` that says what comes back. With none, it is
/// ``File/Full``. Pass `.full` for ``File/Full``, or the type of a model of your own.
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

    /// One page of the workspace's files, as ``File/Full`` values. See ``File/Listing``.
    public func list(
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) async throws -> Page<File.Full> {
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

    /// The page of ``File/Full`` values that follows one.
    public func list(after cursor: String) async throws -> Page<File.Full> {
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

    /// Every file in the workspace, as ``File/Full`` values. See ``File/Listing/all(_:limit:order:)``.
    public func all(
        limit: Int? = nil,
        order: Order<File.OrderField>? = nil
    ) -> PageSequence<File.Full> {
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

    // MARK: - Upload

    /// Uploads files, and attaches them to a story when the upload names one. The events say how far it has got, and
    /// the last one holds the files the API created.
    ///
    /// ```swift
    /// for try await event in client.files.upload(.init(files: [.init(contentsOf: videoURL)], storyID: story)) {
    ///     switch event {
    ///     case .progress(let progress): print("\(Int(progress.fractionCompleted * 100))%")
    ///     case .finished(let files): print("Uploaded \(files.map(\.name))")
    ///     }
    /// }
    /// ```
    ///
    /// A file on disk is read as it is sent, a megabyte at a time, so a large upload is never held in memory and
    /// nothing is written to disk. Stopping the loop, or cancelling the task that runs it, cancels the upload.
    ///
    /// The sequence throws when the upload fails, and nothing more follows. It throws:
    /// - ``ShortcutError/validation(fields:response:)`` before anything is sent, for an upload with no files, a file
    ///   with no name or content type, a name with a quotation mark, a backslash or a line break, or a file that can't
    ///   be read. The API would answer 201 and create nothing, answer HTTP 500, or store the name with its escape
    ///   sequence. The API also answers it, with HTTP 422, when the story does not exist.
    /// - ``ShortcutError/transport(summary:)`` when the connection fails part-way, or a file can't be read. A request
    ///   that fails part-way is not tried again, so the files may or may not have been created.
    ///
    /// The upload takes no `fields`, so it always returns every field, as ``File/Full``. Only the newest progress is
    /// kept for a slow reader.
    ///
    /// - Parameter upload: The files, and the story to attach them to.
    public func upload(_ upload: File.Upload) -> AsyncThrowingStream<File.Upload.Event, any Error> {
        AsyncThrowingStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let task = Task {
                do {
                    let files = try await send(upload) { continuation.yield(.progress($0)) }

                    continuation.yield(.finished(files))
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            continuation.onTermination = { _ in task.cancel() }
        }
    }

    /// Uploads files, and returns the files the API created. See ``upload(_:)``, which reports each failure and success
    /// as it happens.
    ///
    /// - Parameters:
    ///   - upload: The files, and the story to attach them to.
    ///   - onProgress: Told how much has been sent, from any thread, and often. It is not told again once the last byte
    ///     is sent, and the API may still be answering.
    public func upload(
        _ upload: File.Upload,
        onProgress: @escaping @Sendable (File.Upload.Progress) -> Void
    ) async throws -> [File.Full] {
        try await send(upload, onProgress)
    }

    private func send(
        _ upload: File.Upload,
        _ report: @escaping @Sendable (File.Upload.Progress) -> Void
    ) async throws -> [File.Full] {
        let violations = upload.violations()

        guard violations.isEmpty else {
            throw ShortcutError.validation(fields: violations, response: nil)
        }

        var parts: [MultipartPart] = []

        if let story = upload.storyID {
            parts.append(.field("story_id", String(story.rawValue)))
        }

        // The API creates nothing for parts that share a name, and answers 201 with an empty list, so each file has a
        // name of its own: `file1`, `file2` and so on.
        for (index, file) in upload.files.enumerated() {
            let content: MultipartPart.Content =
                switch file.source {
                case .data(let data): .data(data)
                case .file(let url): .file(url)
                }

            parts.append(
                .file(name: "file\(index + 1)", filename: file.name, contentType: file.contentType, content: content))
        }

        let form = MultipartForm(parts: parts)
        let size: Int64

        do {
            size = try form.length()
        } catch {
            throw ShortcutError.transport(summary: "the files could not be read for upload")
        }

        report(File.Upload.Progress(bytesSent: 0, bytesExpected: size))

        let body = UploadBody(length: size, makeStream: form.makeStream)
        let page = try await client.upload(UploadFilesRequest(), contentType: form.contentType, body: body) { sent in
            report(File.Upload.Progress(bytesSent: min(sent, size), bytesExpected: size))
        }

        return page.items
    }
}

extension Files {
    /// The operations on one file, from ``Files/callAsFunction(_:)``.
    public struct ByID: Sendable {
        let client: ShortcutClient
        let id: File.ID

        /// The file, as a ``File/Full``.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such file.
        public func get() async throws -> File.Full {
            try await get(.full)
        }

        /// The file.
        ///
        /// - Parameter shape: What to return.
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

        /// Changes the file's properties and returns it as a ``File/Full`` afterwards. See ``update(with:_:)``.
        public func update(with update: File.Update) async throws -> File.Full {
            try await self.update(with: update, .full)
        }

        /// Changes the file's properties and returns it as it is afterwards.
        ///
        /// Only the fields set in `update` are sent. A name, description or external id outside the limits the API
        /// states throws ``ShortcutError/validation(fields:response:)``, naming each field, before anything is sent.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such file.
        public func update<Model>(
            with update: File.Update,
            _ shape: File.Shape<Model>
        ) async throws -> Model where Model.ID == File.ID {
            let violations = update.violations()

            guard violations.isEmpty else {
                throw ShortcutError.validation(fields: violations, response: nil)
            }

            return try await client.perform(UpdateFileRequest<Model>(id: id, update: update, fields: shape.fields))
                .entity
        }

        /// Changes the file's properties and returns it as a model that declares its own fields.
        public func update<Model: FieldsModel>(
            with update: File.Update,
            _ model: Model.Type
        ) async throws -> Model where Model.Field == File.Field, Model.ID == File.ID {
            try await self.update(with: update, FieldShape<Model, File.Field>(model))
        }

        /// Deletes the file.
        ///
        /// - Throws: ``ShortcutError/notFound(_:)`` when there is no such file.
        public func delete() async throws {
            try await client.perform(DeleteFileRequest(id: id))
        }
    }
}
