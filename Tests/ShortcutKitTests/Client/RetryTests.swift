import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct RetryTests {
    private let quick = RetryPolicy(maximumRetries: 2, initialDelay: .milliseconds(1), maximumDelay: .milliseconds(50))
    private let resource = #"{"id":"abc-123","name":"Test Resource"}"#

    private func client(
        _ transport: MockTransport,
        retry: RetryPolicy,
        observer: Observer? = nil
    ) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport, observer: observer, retry: retry)
        )
    }

    // MARK: - The default

    @Test func aClientDoesNotRetryUnlessGivenAPolicy() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 503))

        await #expect(throws: ShortcutError.self) {
            _ = try await client(transport, retry: .none).perform(GetResourceRequest())
        }

        #expect(transport.requests.count == 1)
        #expect(Configuration().retry == .none)
    }

    // MARK: - What is retried

    @Test(arguments: [429, 500, 502, 503, 599])
    func aGetIsRetriedOnARateLimitOrAServerFailureAndThenSucceeds(status: Int) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: status), times: 1)
        transport.script(.init(), reply: .json(resource))

        let result = try await client(transport, retry: quick).perform(GetResourceRequest())

        #expect(result.id == "abc-123")
        #expect(transport.requests.count == 2)
    }

    @Test(arguments: [400, 401, 403, 404, 422])
    func aClientErrorIsNeverRetried(status: Int) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: status))

        await #expect(throws: ShortcutError.self) {
            _ = try await client(transport, retry: quick).perform(GetResourceRequest())
        }

        #expect(transport.requests.count == 1)
    }

    @Test(arguments: [URLError.Code.timedOut, .networkConnectionLost, .cannotConnectToHost, .dnsLookupFailed])
    func aGetIsRetriedWhenTheConnectionFails(code: URLError.Code) async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .failure(URLError(code)), times: 1)
        transport.script(.init(), reply: .json(resource))

        _ = try await client(transport, retry: quick).perform(GetResourceRequest())

        #expect(transport.requests.count == 2)
    }

    @Test func aFailureThatRetryingCannotFixIsNotRetried() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .failure(URLError(.serverCertificateUntrusted)))

        await #expect(throws: ShortcutError.transport(summary: "a secure connection could not be made")) {
            _ = try await client(transport, retry: quick).perform(GetResourceRequest())
        }

        #expect(transport.requests.count == 1)
    }

    // MARK: - Writes

    @Test func aWriteIsNotRetriedAfterAServerFailureBecauseItMayHaveRun() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 503))

        await #expect(throws: ShortcutError.self) {
            _ = try await client(transport, retry: quick).epics.create(.init(name: "Launch"))
        }

        #expect(transport.requests.count == 1)
    }

    @Test func aWriteIsNotRetriedAfterADroppedConnection() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .failure(URLError(.networkConnectionLost)))

        await #expect(throws: ShortcutError.self) {
            _ = try await client(transport, retry: quick).epics.create(.init(name: "Launch"))
        }

        #expect(transport.requests.count == 1)
    }

    @Test func aWriteIsRetriedAfterARateLimitBecauseTheAPIDidNotRunIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 429), times: 1)
        transport.script(.init(), reply: try .fixture("epics/get.ok", in: .module, status: 201))

        let epic = try await client(transport, retry: quick).epics.create(.init(name: "Launch"))

        #expect(epic.id.rawValue == 101)
        #expect(transport.requests.count == 2)
        #expect(transport.requests[0].httpBody == transport.requests[1].httpBody)
    }

    // MARK: - Limits

    @Test func retryingStopsAfterTheMaximumAndTheCallerSeesTheFailure() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"down"}"#, status: 503))

        await #expect(
            throws: ShortcutError.server(
                .init(method: "GET", path: "/api/v4/acme/resource", status: 503, message: "down"))
        ) {
            _ = try await client(transport, retry: quick).perform(GetResourceRequest())
        }

        #expect(transport.requests.count == 3)
    }

    @Test func aNegativeMaximumCountsAsNone() {
        #expect(RetryPolicy(maximumRetries: -3).maximumRetries == 0)
    }

    // MARK: - Retry-After

    @Test func aRetryAfterWithinTheMaximumIsWaitedForExactly() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 429, headers: ["Retry-After": "0"]), times: 1)
        transport.script(.init(), reply: .json(resource))

        _ = try await client(transport, retry: quick, observer: events.observer).perform(GetResourceRequest())

        let delays = events.all.compactMap { event -> Duration? in
            if case .retry(_, _, let delay) = event { delay } else { nil }
        }
        #expect(delays == [.zero])
    }

    @Test func aRetryAfterBeyondTheMaximumStopsRetryingSoTheCallerSeesTheRateLimit() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 429, headers: ["Retry-After": "120"]))

        do {
            _ = try await client(transport, retry: quick).perform(GetResourceRequest())
            Issue.record("Expected a throw")
        } catch ShortcutError.rateLimited(let limit, _) {
            #expect(limit.retryAfter == .seconds(120))
        }

        #expect(transport.requests.count == 1)
    }

    // MARK: - Observer

    @Test func eachRetryIsReportedWithItsAttemptAndAJitteredDelay() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 503), times: 2)
        transport.script(.init(), reply: .json(resource))
        let policy = RetryPolicy(maximumRetries: 2, initialDelay: .milliseconds(10), maximumDelay: .milliseconds(100))

        _ = try await client(transport, retry: policy, observer: events.observer).perform(GetResourceRequest())

        let retries = events.all.compactMap { event -> (Int, Duration)? in
            if case .retry(_, let attempt, let delay) = event { (attempt, delay) } else { nil }
        }
        #expect(retries.map(\.0) == [1, 2])
        #expect(retries[0].1 >= .milliseconds(5) && retries[0].1 <= .milliseconds(10))
        #expect(retries[1].1 >= .milliseconds(10) && retries[1].1 <= .milliseconds(20))
    }

    // MARK: - Cancellation

    @Test func aCancelledTaskIsNotRetried() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .failure(CancellationError()))

        await #expect(throws: CancellationError.self) {
            _ = try await client(transport, retry: quick).perform(GetResourceRequest())
        }

        #expect(transport.requests.count == 1)
    }

    @Test func cancellingWhileWaitingToRetryStopsTheWait() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 503))
        let slow = RetryPolicy(maximumRetries: 2, initialDelay: .seconds(10), maximumDelay: .seconds(10))
        let client = client(transport, retry: slow)

        let task = Task { try await client.perform(GetResourceRequest()) }
        try await Task.sleep(for: .milliseconds(50))
        task.cancel()

        await #expect(throws: CancellationError.self) { _ = try await task.value }
        #expect(transport.requests.count == 1)
    }
}
