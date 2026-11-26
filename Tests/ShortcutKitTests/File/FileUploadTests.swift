import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct FileUploadTests {
    private let notesData = Data("Hello from the SDK\n".utf8)
    private let pixelData = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x30])
    private var notes: File.Upload.Item { .init(name: "notes.txt", contentType: "text/plain", data: notesData) }
    private var pixel: File.Upload.Item { .init(name: "pixel.png", contentType: "image/png", data: pixelData) }

    /// Spec: `POST /api/v4/{workspace-slug}/files` takes `multipart/form-data` with a `story_id` and one or more
    /// `file` parts, and answers 201 with a page of `File`.
    /// Observed: Fixtures/files/upload.json, recorded from the sandbox with two files attached to a story. The API
    /// takes no `fields`. Parts that share a name create nothing and still answer 201 with an empty list, so each file
    /// is sent under a name of its own. A file with no content type is 500, an upload with no files is a 201 that
    /// creates nothing, and a story that does not exist is 422. A 6 MB file, a non-ASCII name and an empty file upload.
    /// Discrepancy: the spec says each file is sent under the key `file`, which the API does not honour twice.
    @Test func filesAreSentAsMultipartPartsWithTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/upload", in: .module, status: 201))

        let files = try await upload(.init(files: [notes, pixel], storyID: Story.ID(701)), through: transport)

        let request = try #require(transport.requests.first)
        expectRequest(request, method: "POST", path: "/api/v4/acme/files", query: [:])
        let parts = try MultipartBody(request)

        #expect(parts.parts.map(\.name) == ["story_id", "file1", "file2"])
        #expect(parts.parts[0].text == "701")
        #expect(parts.parts[0].filename == nil)
        #expect(parts.parts[0].contentType == nil)
        #expect(parts.parts[1].filename == "notes.txt")
        #expect(parts.parts[1].contentType == "text/plain")
        #expect(parts.parts[1].data == notesData)
        #expect(parts.parts[2].filename == "pixel.png")
        #expect(parts.parts[2].contentType == "image/png")
        #expect(parts.parts[2].data == pixelData)
        #expect(files.map(\.name) == ["notes.txt", "pixel.png"])
        #expect(files.map(\.id.rawValue) == [9001, 9002])
        #expect(files.map(\.size) == [19, 28])
        #expect(files.map { $0.stories.items.map(\.id.rawValue) } == [[701], [701]])
    }

    @Test func anUploadWithNoStoryLeavesTheFieldOut() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/upload", in: .module, status: 201))

        _ = try await upload(.init(files: [notes]), through: transport)

        let parts = try MultipartBody(try #require(transport.requests.first))

        #expect(parts.parts.map(\.name) == ["file1"])
    }

    @Test func aNameWithNonASCIICharactersIsSentAsItIs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/upload", in: .module, status: 201))

        _ = try await upload(
            .init(files: [.init(name: "ünï cödé.txt", contentType: "text/plain", data: Data())]), through: transport)

        let parts = try MultipartBody(try #require(transport.requests.first))

        #expect(parts.parts.first?.filename == "ünï cödé.txt")
        #expect(parts.parts.first?.data.isEmpty == true)
    }

    @Test func anUploadThatTheAPIWouldNotTakeAsGivenIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(
                        name: "files[0].name",
                        reason: "must not be empty or contain a quotation mark, a backslash or a line break"),
                    .init(name: "files[0].content_type", reason: "must not be empty or contain a line break"),
                    .init(
                        name: "files[1].name",
                        reason: "must not be empty or contain a quotation mark, a backslash or a line break"),
                ], response: nil)
        ) {
            _ = try await upload(
                .init(files: [
                    .init(name: "", contentType: "", data: Data()),
                    .init(name: "say \"hi\".txt", contentType: "text/plain", data: Data()),
                ]), through: transport)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUploadWithNoFilesIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "files", reason: "must have at least one file")], response: nil)
        ) {
            _ = try await upload(.init(files: []), through: transport)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: ["a\\b.txt", "line\nbreak.txt", "line\rbreak.txt"])
    func aBackslashOrALineBreakInANameIsRejected(name: String) async throws {
        let transport = MockTransport()

        await #expect(throws: ShortcutError.self) {
            _ = try await upload(
                .init(files: [.init(name: name, contentType: "text/plain", data: Data())]), through: transport)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aStoryThatDoesNotExistMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: "/api/v4/acme/files", status: 422, message: nil))
        ) {
            _ = try await upload(.init(files: [notes], storyID: Story.ID(999)), through: transport)
        }
    }

    private func upload(_ upload: File.Upload, through transport: MockTransport) async throws -> [File.Full] {
        try await testClient(transport).files.upload(upload, onProgress: { _ in })
    }
}
