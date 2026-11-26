import Foundation

/// One part of a `multipart/form-data` body: a plain field, or a file when it has a filename.
package struct MultipartPart: Sendable, Equatable {
    /// Where a part's bytes come from.
    package enum Content: Sendable, Equatable {
        case data(Data)
        case file(URL)
    }

    package let name: String
    package let filename: String?
    package let contentType: String?
    package let content: Content

    /// A plain field, such as `story_id`.
    package static func field(_ name: String, _ value: String) -> MultipartPart {
        MultipartPart(name: name, filename: nil, contentType: nil, content: .data(Data(value.utf8)))
    }

    /// A file.
    package static func file(name: String, filename: String, contentType: String, content: Content) -> MultipartPart {
        MultipartPart(name: name, filename: filename, contentType: contentType, content: content)
    }
}

/// A `multipart/form-data` body of parts, separated by a boundary.
///
/// The body is read as a stream, never built in memory and never written to disk. A background thread copies each part
/// into one end of a pair of bound streams, a megabyte at a time, and the transport reads the other end as it sends. The
/// thread waits whenever the stream is full, so how far ahead of the network it gets is bounded and a large file is not
/// held at once. A quotation mark or a line break in a name is percent-encoded, as the HTML standard does, since it
/// cannot sit inside the quoted value of `Content-Disposition`.
package struct MultipartForm: Sendable {
    package let boundary: String
    package let parts: [MultipartPart]

    package init(parts: [MultipartPart], boundary: String = "ShortcutKit-\(UUID().uuidString)") {
        self.parts = parts
        self.boundary = boundary
    }

    /// The `Content-Type` that names the boundary.
    package var contentType: String { "multipart/form-data; boundary=\(boundary)" }

    private static let chunkSize = 1_048_576
    private static let bufferSize = 262_144

    /// How many bytes the body holds, which the request needs to say before the first one is sent.
    ///
    /// - Throws: An error when the size of a file can't be read.
    package func length() throws -> Int64 {
        var total: Int64 = 0

        for part in parts {
            total += Int64(header(for: part).count) + 2

            switch part.content {
            case .data(let data):
                total += Int64(data.count)
            case .file(let file):
                total += Int64(try file.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0)
            }
        }

        return total + Int64(footer.count)
    }

    /// A stream of the body, from its first byte, that is filled as it is read.
    ///
    /// Each call starts a new copy, so a transport that has to send the body again asks for another stream. If a file
    /// can't be read part-way the stream ends early, and the transport fails the request for sending fewer bytes than it
    /// said it would.
    package func makeStream() -> InputStream {
        var input: InputStream?
        var output: OutputStream?

        Stream.getBoundStreams(withBufferSize: Self.bufferSize, inputStream: &input, outputStream: &output)

        let pump = Pump(form: self, output: output!)
        let thread = Thread { pump.run() }

        thread.name = "ShortcutKit.multipart"
        thread.start()

        return input!
    }

    private var footer: Data { Data("--\(boundary)--\r\n".utf8) }

    private func header(for part: MultipartPart) -> Data {
        var header = "--\(boundary)\r\nContent-Disposition: form-data; name=\"\(Self.quoted(part.name))\""

        if let filename = part.filename {
            header += "; filename=\"\(Self.quoted(filename))\""
        }

        header += "\r\n"

        if let contentType = part.contentType {
            header += "Content-Type: \(contentType)\r\n"
        }

        return Data((header + "\r\n").utf8)
    }

    private static func quoted(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\"", with: "%22")
            .replacingOccurrences(of: "\r", with: "%0D")
            .replacingOccurrences(of: "\n", with: "%0A")
    }

    /// Copies the body into a stream on its own thread.
    final class Pump: @unchecked Sendable {
        private let form: MultipartForm
        private let output: OutputStream

        init(form: MultipartForm, output: OutputStream) {
            self.form = form
            self.output = output
        }

        func run() {
            // `open()` here is the stream method, not an access modifier.
            // swiftlint:disable:next http_layer_is_internal
            output.open()
            defer { output.close() }

            for part in form.parts {
                guard write(form.header(for: part)) else { return }

                switch part.content {
                case .data(let data):
                    guard write(data) else { return }
                case .file(let file):
                    guard copy(file) else { return }
                }

                guard write(Data("\r\n".utf8)) else { return }
            }

            _ = write(form.footer)
        }

        /// Copies a file across a megabyte at a time. Each chunk is read inside its own autorelease pool, because
        /// `FileHandle` returns autoreleased objects that would otherwise all stay alive until the thread ends.
        private func copy(_ file: URL) -> Bool {
            guard let input = try? FileHandle(forReadingFrom: file) else { return false }
            defer { try? input.close() }

            while true {
                var finished = false
                var succeeded = true

                autoreleasepool {
                    guard let chunk = try? input.read(upToCount: MultipartForm.chunkSize), !chunk.isEmpty else {
                        finished = true
                        return
                    }

                    succeeded = write(chunk)
                }

                if !succeeded { return false }
                if finished { return true }
            }
        }

        /// Writes all of `data`, waiting for the reader whenever the stream is full. It returns `false` when the reader
        /// has gone, which is how a cancelled or failed request stops the copy.
        private func write(_ data: Data) -> Bool {
            data.withUnsafeBytes { bytes in
                guard let base = bytes.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return true }

                var offset = 0

                while offset < bytes.count {
                    let count = output.write(base + offset, maxLength: bytes.count - offset)

                    if count <= 0 { return false }

                    offset += count
                }

                return true
            }
        }
    }
}
