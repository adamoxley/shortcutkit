import Foundation
import Testing
import Transport
import ShortcutKit

@Suite struct CancellationClientTests {
    @Test func cancellingATaskWithARequestInFlightThrowsCancellationError() async throws {
        let client = makeClient(BlockingHTTPSession())

        let task = Task { _ = try await client.perform(GetResourceRequest()) }
        task.cancel()

        do {
            try await task.value
            Issue.record("Expected a throw")
        } catch {
            #expect(error is CancellationError)
            #expect(!(error is ShortcutError))
        }
    }

    @Test func aCancelledURLErrorFromTheTransportIsCancellationError() async throws {
        let client = makeClient(ThrowingHTTPSession(error: URLError(.cancelled)))

        await #expect(throws: CancellationError.self) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func aCancellationErrorFromTheTransportIsCancellationError() async throws {
        let client = makeClient(ThrowingHTTPSession(error: CancellationError()))

        await #expect(throws: CancellationError.self) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func otherTransportFailuresStillMapToTransport() async throws {
        let client = makeClient(ThrowingHTTPSession(error: URLError(.timedOut)))

        await #expect(throws: ShortcutError.transport(summary: "the request timed out")) {
            _ = try await client.perform(GetResourceRequest())
        }
    }

    @Test func theObserverSeesACancelledRequestAsAFailure() async throws {
        let events = ObservedEvents()
        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: ThrowingHTTPSession(error: URLError(.cancelled)), observer: events.observer)
        )

        _ = try? await client.perform(GetResourceRequest())

        guard case .failure = try #require(events.all.last) else {
            Issue.record("Expected a failure event")
            return
        }
    }

    private func makeClient(_ transport: some HTTPTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )
    }
}
