import Foundation
import ShortcutKit
import ShortcutKitTesting
import Synchronization
import Testing

@Suite struct MockTransportTests {
    @Test func aClientBuiltWithTheMockReturnsAScriptedResponseAndRecordsTheRequest() async throws {
        let transport = MockTransport()
        transport.script(
            .init(method: "GET", path: "/api/v4/acme/resource"),
            reply: .json(#"{"id":"abc-123","name":"Test Resource"}"#)
        )

        let resource = try await makeClient(transport).perform(GetResourceRequest())

        #expect(resource.id == "abc-123")
        #expect(transport.requests.count == 1)
        #expect(transport.requests.first?.url?.path == "/api/v4/acme/resource")
    }

    @Test func requestsAreRecordedInTheOrderTheyArrived() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"id":"1","name":"x"}"#))
        let client = makeClient(transport)

        _ = try await client.perform(GetResourceRequest(queryItems: [URLQueryItem(name: "n", value: "1")]))
        _ = try await client.perform(GetResourceRequest(queryItems: [URLQueryItem(name: "n", value: "2")]))
        _ = try await client.perform(GetRootResourceRequest())

        #expect(transport.requests.map { $0.url?.query ?? "" } == ["n=1", "n=2", ""])
        #expect(transport.requests.last?.url?.path == "/api/v4/root-resource")
    }

    @Test func anUnscriptedRequestIsReportedAndStillRecorded() async throws {
        let reported = Mutex<[String]>([])
        let transport = MockTransport(onUnscriptedRequest: { message in reported.withLock { $0.append(message) } })
        let client = makeClient(transport)

        _ = try? await client.perform(GetResourceRequest())

        #expect(reported.withLock { $0 } == ["MockTransport received an unscripted request: GET /api/v4/acme/resource"])
        #expect(transport.requests.count == 1)
    }

    @Test func anUnscriptedRequestIsThrownToo() async throws {
        let reported = Mutex<[String]>([])
        let transport = MockTransport(onUnscriptedRequest: { message in reported.withLock { $0.append(message) } })

        await #expect(throws: MockTransport.UnscriptedRequest.self) {
            _ = try await transport.data(for: URLRequest(url: URL(string: "https://example.test/path?a=1")!))
        }

        #expect(reported.withLock { $0.count } == 1)
    }

    @Test func aRequestIsMatchedByMethodAndPathAndAPredicate() async throws {
        let transport = MockTransport()
        transport.script(.init(method: "POST"), reply: .empty(status: 204))
        transport.script(
            .init(path: "/api/v4/acme/resource", where: { $0.url?.query == "page=2" }),
            reply: .json(#"{"id":"2","name":"two"}"#))
        transport.script(.init(path: "/api/v4/acme/resource"), reply: .json(#"{"id":"1","name":"one"}"#))
        let client = makeClient(transport)

        let second = try await client.perform(GetResourceRequest(queryItems: [URLQueryItem(name: "page", value: "2")]))
        let first = try await client.perform(GetResourceRequest())
        try await client.perform(PostResourceRequest(body: nil))

        #expect(second.id == "2")
        #expect(first.id == "1")
    }

    @Test func theFirstMatchingEntryWithUsesLeftAnswers() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"id":"first","name":"x"}"#), times: 1)
        transport.script(.init(), reply: .json(#"{"id":"then","name":"x"}"#))
        let client = makeClient(transport)

        let first = try await client.perform(GetResourceRequest())
        let second = try await client.perform(GetResourceRequest())
        let third = try await client.perform(GetResourceRequest())

        #expect([first.id, second.id, third.id] == ["first", "then", "then"])
    }

    @Test func aScriptedFailureIsThrownBeforeAnyResponse() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .failure(URLError(.timedOut)))

        await #expect(throws: ShortcutError.transport(summary: "the request timed out")) {
            _ = try await makeClient(transport).perform(GetResourceRequest())
        }
    }

    @Test func aScriptedErrorStatusReachesTheClientAsAnError() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Nope"}"#, status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/resource", status: 404, message: "Nope"))
        ) {
            _ = try await makeClient(transport).perform(GetResourceRequest())
        }
    }

    @Test func scriptedHeadersAreSentBack() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 429, headers: ["Retry-After": "7"]))

        let error = try await failure(of: makeClient(transport))

        #expect(
            error
                == .rateLimited(
                    RateLimit(retryAfter: .seconds(7)),
                    response: .init(method: "GET", path: "/api/v4/acme/resource", status: 429, message: nil)))
    }

    private func makeClient(_ transport: MockTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport)
        )
    }

    private func failure(of client: ShortcutClient) async throws -> ShortcutError {
        do {
            _ = try await client.perform(GetResourceRequest())
        } catch let error as ShortcutError {
            return error
        }

        throw SuccessWhereAFailureWasExpected()
    }

    private struct SuccessWhereAFailureWasExpected: Error {}
}
