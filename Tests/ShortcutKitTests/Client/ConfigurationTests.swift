import Foundation
import Testing
import Transport
import ShortcutKit

@Suite struct ConfigurationTests {
    @Test func theDefaultConfigurationNeedsNoArguments() {
        let configuration = Configuration()

        #expect(configuration.baseURL.absoluteString == "https://api.app.shortcut.com")
        #expect(configuration.userAgent == "ShortcutKit")
        #expect(configuration.observer == nil)
    }

    @Test func aClientUsesTheConfiguredBaseURLAndUserAgent() async throws {
        let session = CapturingHTTPSession()
        let configuration = Configuration(
            baseURL: URL(string: "https://example.test")!,
            transport: session,
            userAgent: "TestAgent"
        )
        let client = ShortcutClient(identity: Identity(token: "token", workspace: "acme"), configuration: configuration)

        _ = try? await client.perform(GetResourceRequest())

        let request = try #require(session.capturedRequest)
        #expect(request.url?.absoluteString == "https://example.test/api/v4/acme/resource")
        #expect(request.value(forHTTPHeaderField: "User-Agent") == "TestAgent")
    }

    @Test func theObserverSeesTheRequestAndTheResponse() async throws {
        let events = ObservedEvents()
        let client = makeClient(
            transport: MockHTTPSession(data: try fixture(named: "resource"), statusCode: 200),
            observer: events.observer
        )

        _ = try await client.perform(GetResourceRequest())

        let url = URL(string: "https://api.app.shortcut.com/api/v4/acme/resource")!
        let all = events.all
        #expect(all.count == 2)

        guard case .request(let method, let requested, _) = all[0],
              case .response(let responded, let status) = all[1] else {
            Issue.record("Expected a request event and a response event, saw \(all)")
            return
        }

        #expect(method == "GET")
        #expect(requested == url)
        #expect(responded == url)
        #expect(status == 200)
    }

    @Test func theObserverSeesAFailureAndTheClientStillThrows() async throws {
        let events = ObservedEvents()
        let client = makeClient(transport: ThrowingHTTPSession(), observer: events.observer)

        await #expect(throws: ShortcutError.transport(summary: "the request failed")) {
            _ = try await client.perform(GetResourceRequest())
        }

        let all = events.all
        #expect(all.count == 2)

        guard case .request = all[0], case .failure = all[1] else {
            Issue.record("Expected a request event and a failure event, saw \(all)")
            return
        }
    }

    @Test func aResponseWithAnErrorStatusIsStillAResponseEvent() async throws {
        let events = ObservedEvents()
        let client = makeClient(transport: MockHTTPSession(data: Data(), statusCode: 500), observer: events.observer)

        _ = try? await client.perform(GetResourceRequest())

        guard case .response(_, let status) = try #require(events.all.last) else {
            Issue.record("Expected a response event")
            return
        }

        #expect(status == 500)
    }

    @Test func noObserverIsNeededToMakeARequest() async throws {
        let client = makeClient(
            transport: MockHTTPSession(data: try fixture(named: "resource"), statusCode: 200),
            observer: nil
        )

        let resource = try await client.perform(GetResourceRequest())

        #expect(resource.id == "abc-123")
    }

    private func makeClient(transport: some HTTPTransport, observer: Observer?) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: "secret-token", workspace: "acme"),
            configuration: Configuration(transport: transport, observer: observer)
        )
    }

    private func fixture(named name: String) throws -> Data {
        let url = try #require(Bundle.module.url(forResource: name, withExtension: "json"))
        return try Data(contentsOf: url)
    }
}
