import Foundation
import UniformTypeIdentifiers

extension File {
    /// Files to upload, and the story to attach them to.
    ///
    /// A file is read from disk as it is sent, so a large one is not held in memory. See ``Files/upload(_:)`` to watch
    /// an upload's progress.
    ///
    /// ```swift
    /// let upload = File.Upload(files: [.init(contentsOf: videoURL)], storyID: story)
    /// ```
    public struct Upload: Sendable {
        /// The files to upload.
        public var files: [Item]

        /// The story to attach the files to. The files are not attached to any story when `nil`.
        public var storyID: Story.ID?

        public init(files: [Item], storyID: Story.ID? = nil) {
            self.files = files
            self.storyID = storyID
        }

        /// One file to upload: its name, what kind of file it is, and where its bytes are.
        public struct Item: Sendable, Equatable {
            /// The file's name, such as `notes.txt`.
            public var name: String

            /// The file's content type, such as `text/plain` or `image/png`. The API needs one, and answers HTTP 500 to
            /// a file that has none.
            public var contentType: String

            /// Where the file's bytes are.
            public var source: Source

            /// Where a file's bytes are.
            public enum Source: Sendable, Equatable {
                /// Bytes already in memory.
                case data(Data)

                /// A file on disk, which is copied across as it is sent and is never read whole into memory.
                case file(URL)
            }

            /// A file whose bytes are in memory.
            public init(name: String, contentType: String, data: Data) {
                self.name = name
                self.contentType = contentType
                self.source = .data(data)
            }

            /// A file on disk, named and typed as you say.
            public init(name: String, contentType: String, contentsOf url: URL) {
                self.name = name
                self.contentType = contentType
                self.source = .file(url)
            }

            /// The type the file's extension stands for, or `application/octet-stream` when it stands for none. Apple
            /// types `.bin` as `application/macbinary`, an obsolete format, so it is sent as
            /// `application/octet-stream`.
            private static func inferredContentType(of url: URL) -> String {
                guard
                    let type = UTType(filenameExtension: url.pathExtension)?.preferredMIMEType,
                    type != "application/macbinary"
                else {
                    return "application/octet-stream"
                }

                return type
            }

            /// A file on disk.
            ///
            /// - Parameters:
            ///   - url: The file.
            ///   - name: The name to give it in Shortcut. The name it has on disk when `nil`.
            ///   - contentType: Its content type. The one its extension stands for when `nil`, or
            ///     `application/octet-stream` when the extension stands for none.
            public init(contentsOf url: URL, name: String? = nil, contentType: String? = nil) {
                self.name = name ?? url.lastPathComponent
                self.contentType = contentType ?? Self.inferredContentType(of: url)
                self.source = .file(url)
            }
        }

        /// How much of an upload has been sent.
        ///
        /// The count is of the bytes of the whole request, which are the files' bytes and the few that frame each one,
        /// so it is a little more than the files' sizes added up.
        public struct Progress: Sendable, Equatable {
            /// The bytes sent so far.
            public let bytesSent: Int64

            /// The bytes the upload has in all.
            public let bytesExpected: Int64

            /// How much has been sent, from 0 to 1.
            public var fractionCompleted: Double {
                bytesExpected > 0 ? min(1, Double(bytesSent) / Double(bytesExpected)) : 1
            }

            public init(bytesSent: Int64, bytesExpected: Int64) {
                self.bytesSent = bytesSent
                self.bytesExpected = bytesExpected
            }
        }

        /// What happens during an upload.
        public enum Event: Sendable, Equatable {
            /// More of the upload has been sent. Every byte can be sent before the API has answered.
            case progress(Progress)

            /// The API has taken the files. It is the last event.
            case finished([File.Full])
        }

        /// The fields the API cannot take as given, so the upload is rejected before anything is sent.
        ///
        /// A name can't hold a quotation mark, a backslash or a line break, because the API stores the escape sequence
        /// instead of the character. A file with no content type is HTTP 500, and an upload with no files is a 201 that
        /// creates nothing.
        func violations() -> [ShortcutError.Field] {
            var fields: [ShortcutError.Field] = []

            if files.isEmpty {
                fields.append(.init(name: "files", reason: "must have at least one file"))
            }

            for (index, file) in files.enumerated() {
                if file.name.isEmpty || file.name.contains(where: { $0 == "\"" || $0 == "\\" || $0.isNewline }) {
                    fields.append(
                        .init(
                            name: "files[\(index)].name",
                            reason: "must not be empty or contain a quotation mark, a backslash or a line break"))
                }

                if file.contentType.isEmpty || file.contentType.contains(where: \.isNewline) {
                    fields.append(
                        .init(
                            name: "files[\(index)].content_type",
                            reason: "must not be empty or contain a line break"))
                }

                if case .file(let url) = file.source,
                    (try? url.resourceValues(forKeys: [.isReadableKey]).isReadable) != true
                {
                    fields.append(.init(name: "files[\(index)].source", reason: "must be a file that can be read"))
                }
            }

            return fields
        }
    }
}
