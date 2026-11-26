import Foundation
import ShortcutKit
import Testing

@Suite struct MultipartFormTests {
    private func temporaryFile() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("multipart-test-\(UUID().uuidString)")
    }

    /// Reads a stream to its end, as a transport does.
    private func drain(_ stream: InputStream) -> Data {
        var bytes = Data()
        var buffer = [UInt8](repeating: 0, count: 65_536)

        stream.open()
        defer { stream.close() }

        while true {
            let count = stream.read(&buffer, maxLength: buffer.count)

            if count <= 0 { return bytes }

            bytes.append(contentsOf: buffer[0..<count])
        }
    }

    /// Known behaviour: a `multipart/form-data` body is fields and files separated by a boundary, each with a
    /// `Content-Disposition`, and a file with a `Content-Type`.
    @Test func partsAreStreamedWithTheirNamesFilenamesAndTypes() throws {
        let form = MultipartForm(
            parts: [
                .field("story_id", "701"),
                .file(name: "file1", filename: "a.txt", contentType: "text/plain", content: .data(Data("alpha".utf8))),
                .file(
                    name: "file2", filename: "b.bin", contentType: "application/octet-stream", content: .data(Data())),
            ], boundary: "XYZ")

        let bytes = drain(form.makeStream())
        let body = try MultipartBody(contentType: form.contentType, body: bytes)

        #expect(form.contentType == "multipart/form-data; boundary=XYZ")
        #expect(try form.length() == Int64(bytes.count))
        #expect(body.parts.map(\.name) == ["story_id", "file1", "file2"])
        #expect(body.parts.map(\.filename) == [nil, "a.txt", "b.bin"])
        #expect(body.parts.map(\.contentType) == [nil, "text/plain", "application/octet-stream"])
        #expect(body.parts.map(\.text) == ["701", "alpha", ""])
        #expect((String(bytes: bytes, encoding: .utf8) ?? "").hasSuffix("\r\n--XYZ--\r\n"))
    }

    /// A file is copied a megabyte at a time, so a file that is not a whole number of chunks, and one that holds bytes
    /// that look like a line break and a boundary, still arrives intact, and the length says so beforehand.
    @Test func aFileLargerThanOneChunkIsStreamedByteForByte() throws {
        let source = temporaryFile()
        defer { try? FileManager.default.removeItem(at: source) }
        var bytes = Data((0..<(2 * 1_048_576 + 5)).map { UInt8(truncatingIfNeeded: $0 &* 131) })
        bytes.append(Data("\r\n--XYZ--\r\n".utf8))
        try bytes.write(to: source)

        let form = MultipartForm(
            parts: [
                .file(
                    name: "file1", filename: "big.bin", contentType: "application/octet-stream", content: .file(source))
            ],
            boundary: "XYZ")
        let body = drain(form.makeStream())
        let start = try #require(body.range(of: Data("\r\n\r\n".utf8)))
        let end = try #require(body.range(of: Data("\r\n--XYZ--\r\n".utf8), options: .backwards))

        #expect(body[start.upperBound..<end.lowerBound] == bytes)
        #expect(try form.length() == Int64(body.count))
    }

    @Test func eachStreamStartsFromTheFirstByte() {
        let form = MultipartForm(parts: [.field("a", "1")], boundary: "XYZ")

        #expect(drain(form.makeStream()) == drain(form.makeStream()))
    }

    @Test func aFileThatCannotBeReadEndsTheStreamEarly() throws {
        let missing = temporaryFile()
        let form = MultipartForm(
            parts: [.file(name: "file1", filename: "gone.txt", contentType: "text/plain", content: .file(missing))],
            boundary: "XYZ")

        let streamed = drain(form.makeStream())

        #expect((String(bytes: streamed, encoding: .utf8) ?? "").contains("filename=\"gone.txt\""))
        #expect(!(String(bytes: streamed, encoding: .utf8) ?? "").hasSuffix("--XYZ--\r\n"))
        #expect(throws: (any Error).self) { try form.length() }
    }

    @Test func aQuotationMarkOrLineBreakInANameIsPercentEncoded() {
        let form = MultipartForm(
            parts: [.file(name: "file1", filename: "a\"b\nc.txt", contentType: "text/plain", content: .data(Data()))],
            boundary: "XYZ")

        #expect((String(bytes: drain(form.makeStream()), encoding: .utf8) ?? "").contains("filename=\"a%22b%0Ac.txt\""))
    }

    @Test func eachFormGetsABoundaryOfItsOwn() {
        #expect(MultipartForm(parts: []).boundary != MultipartForm(parts: []).boundary)
    }
}
