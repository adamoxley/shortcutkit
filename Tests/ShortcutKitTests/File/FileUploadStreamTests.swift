import Foundation
import ShortcutKit
import ShortcutKitTesting
import Synchronization
import Testing

@Suite struct FileUploadStreamTests {
    private let story = Story.ID(701)

    private func smallUpload() -> File.Upload {
        .init(files: [.init(name: "notes.txt", contentType: "text/plain", data: Data("Hello\n".utf8))], storyID: story)
    }

    /// Known behaviour: `URLSession` tells its task delegate how many bytes it has sent while it sends them, and the
    /// SDK passes that on. A transport that does not stream is told the whole file was sent when it answers.
    @Test func progressGrowsToTheWholeBodyBeforeTheFilesAreReturned() async throws {
        let transport = SteppedUploadTransport(steps: 4, outcome: .created)
        let progress = Mutex<[File.Upload.Progress]>([])

        let files = try await client(transport).files.upload(smallUpload()) { update in
            progress.withLock { $0.append(update) }
        }

        let seen = progress.withLock { $0 }
        let size = try #require(seen.first?.bytesExpected)

        #expect(seen.map(\.bytesSent) == [0, size / 4, size / 2, size * 3 / 4, size])
        #expect(seen.allSatisfy { $0.bytesExpected == size })
        #expect(seen.last?.fractionCompleted == 1)
        #expect(files.map(\.name) == ["notes.txt", "pixel.png"])
    }

    @Test func theStreamReportsProgressThenFinishesWithTheFiles() async throws {
        let transport = SteppedUploadTransport(steps: 5, outcome: .created)
        var fractions: [Double] = []
        var finished: [File.Full]?

        for try await event in client(transport).files.upload(smallUpload()) {
            switch event {
            case .progress(let progress): fractions.append(progress.fractionCompleted)
            case .finished(let files): finished = files
            }
        }

        #expect(fractions == fractions.sorted())
        #expect(fractions.allSatisfy { (0...1).contains($0) })
        #expect(finished?.map(\.name) == ["notes.txt", "pixel.png"])
    }

    @Test func theFinishedEventIsTheLastOne() async throws {
        let transport = SteppedUploadTransport(steps: 3, outcome: .created)
        var kinds: [String] = []

        for try await event in client(transport).files.upload(smallUpload()) {
            if case .finished = event { kinds.append("finished") } else { kinds.append("progress") }
        }

        #expect(kinds.last == "finished")
        #expect(kinds.filter { $0 == "finished" }.count == 1)
    }

    @Test func aConnectionThatDropsPartWayEndsTheStreamWithATransportError() async throws {
        let transport = SteppedUploadTransport(steps: 4, outcome: .dropsAfter(2))
        let progress = Mutex<[Int64]>([])

        await #expect(throws: ShortcutError.transport(summary: "there is no network connection")) {
            _ = try await client(transport).files.upload(smallUpload()) { update in
                progress.withLock { $0.append(update.bytesSent) }
            }
        }

        let sent = progress.withLock { $0 }

        #expect(sent.count == 3)
        #expect(sent.last ?? 0 > 0)
    }

    @Test func aFailureArrivesThroughTheStreamAndNothingFollowsIt() async throws {
        let transport = SteppedUploadTransport(steps: 2, outcome: .dropsAfter(1))
        var events = 0

        await #expect(throws: ShortcutError.self) {
            for try await _ in client(transport).files.upload(smallUpload()) { events += 1 }
        }

        #expect(events >= 1)
    }

    @Test func theAPIRefusingTheUploadThrowsItsError() async throws {
        let transport = SteppedUploadTransport(steps: 2, outcome: .status(422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil, response: .init(method: "POST", path: "/api/v4/acme/files", status: 422, message: nil))
        ) {
            _ = try await client(transport).files.upload(smallUpload()) { _ in }
        }
    }

    @Test func stoppingTheLoopCancelsTheUpload() async throws {
        let transport = SteppedUploadTransport(steps: 3, outcome: .waits)

        let task = Task {
            for try await _ in client(transport).files.upload(smallUpload()) {}
        }

        try await waitUntil { transport.recorder.started }

        task.cancel()

        _ = try? await task.value

        try await waitUntil { transport.recorder.cancelled }

        #expect(transport.recorder.cancelled)
    }

    @Test func aFileOnDiskIsStreamedIntoTheBody() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("upload-\(UUID().uuidString).bin")
        let bytes = Data((0..<(3 * 1_048_576 + 17)).map { UInt8(truncatingIfNeeded: $0 &* 31) })
        try bytes.write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }

        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/upload", in: .module, status: 201))

        _ = try await testClient(transport).files.upload(
            .init(files: [.init(name: "big.bin", contentType: "application/octet-stream", contentsOf: file)]),
            onProgress: { _ in })

        let parts = try MultipartBody(try #require(transport.requests.first))

        #expect(parts.parts.map(\.name) == ["file1"])
        #expect(parts.parts[0].filename == "big.bin")
        #expect(parts.parts[0].data == bytes)
    }

    @Test(arguments: [
        ("photo.png", "image/png"), ("notes.txt", "text/plain"), ("clip.mov", "video/quicktime"),
        ("data.nosuchextension", "application/octet-stream"), ("firmware.bin", "application/octet-stream"),
    ])
    func aFilesTypeIsTakenFromItsExtensionWhenNoneIsGiven(name: String, expected: String) {
        let item = File.Upload.Item(contentsOf: URL(fileURLWithPath: "/tmp/\(name)"))

        #expect(item.name == name)
        #expect(item.contentType == expected)
    }

    @Test func aGivenNameAndTypeWinOverTheFilesOwn() {
        let item = File.Upload.Item(
            contentsOf: URL(fileURLWithPath: "/tmp/photo.png"), name: "cover.png", contentType: "image/x-custom")

        #expect(item.name == "cover.png")
        #expect(item.contentType == "image/x-custom")
    }

    @Test func aFileThatCannotBeReadIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "files[0].source", reason: "must be a file that can be read")], response: nil)
        ) {
            _ = try await testClient(transport).files.upload(
                .init(files: [.init(contentsOf: URL(fileURLWithPath: "/no/such/file.txt"))]), onProgress: { _ in })
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Support

    private func client(_ transport: SteppedUploadTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "test-token", workspace: "acme"),
            configuration: Configuration(transport: transport))
    }

    private func waitUntil(_ condition: @Sendable () -> Bool) async throws {
        for _ in 0..<200 where !condition() { try await Task.sleep(for: .milliseconds(10)) }
    }
}

/// Records what a transport saw of an upload.
private final class UploadRecorder: Sendable {
    private let state = Mutex(State())

    private struct State {
        var started = false
        var cancelled = false
    }

    var started: Bool { state.withLock { $0.started } }
    var cancelled: Bool { state.withLock { $0.cancelled } }

    func began() { state.withLock { $0.started = true } }
    func wasCancelled() { state.withLock { $0.cancelled = true } }
}

/// A transport that sends an upload in steps, as `URLSession` does, and then answers with one of its outcomes.
private struct SteppedUploadTransport: HTTPTransport {
    enum Outcome {
        case created
        case status(Int)
        case dropsAfter(Int)
        case waits
    }

    let steps: Int
    let outcome: Outcome
    let recorder = UploadRecorder()

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        throw URLError(.unsupportedURL)
    }

    func upload(
        for request: URLRequest,
        body uploadBody: UploadBody,
        progress: @escaping @Sendable (Int64) -> Void
    ) async throws -> (Data, URLResponse) {
        recorder.began()

        let size = uploadBody.length

        for step in 1...steps {
            if case .dropsAfter(let count) = outcome, step > count {
                throw URLError(.networkConnectionLost)
            }

            if case .waits = outcome {
                do { try await Task.sleep(for: .seconds(30)) } catch {
                    recorder.wasCancelled()
                    throw error
                }
            }

            progress(size * Int64(step) / Int64(steps))
        }

        let status: Int
        let body: Data

        switch outcome {
        case .status(let code):
            status = code
            body = Data("{}".utf8)
        default:
            status = 201
            body = try Fixture.data(named: "files/upload", in: .module)
        }

        let response = HTTPURLResponse(
            url: request.url ?? URL(string: "https://example.test")!, statusCode: status, httpVersion: nil,
            headerFields: ["Content-Type": "application/json"])!

        return (body, response)
    }
}
