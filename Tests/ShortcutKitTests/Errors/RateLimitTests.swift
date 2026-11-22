import Foundation
import ShortcutKit
import Testing

@Suite struct RateLimitTests {
    @Test func a429WithARetryAfterGivesTheWait() async throws {
        let client = makeClient(MockHTTPSession(data: Data(), statusCode: 429, headers: ["Retry-After": "30"]))

        let error = try await failure(of: client)

        #expect(
            error
                == .rateLimited(
                    RateLimit(retryAfter: .seconds(30)),
                    response: .init(method: "GET", path: "/api/v4/acme/resource", status: 429, message: nil)))
    }

    @Test func a429WithNoRetryAfterGivesNoWait() async throws {
        let client = makeClient(MockHTTPSession(data: Data(), statusCode: 429))

        let error = try await failure(of: client)

        #expect(
            error
                == .rateLimited(
                    RateLimit(retryAfter: nil),
                    response: .init(method: "GET", path: "/api/v4/acme/resource", status: 429, message: nil)))
    }

    @Test(arguments: ["soon", "-5", "", "Wed, 21 Oct 2026 07:28:00 GMT"])
    func aRetryAfterThatIsNotWholeSecondsGivesNoWait(value: String) async throws {
        let client = makeClient(MockHTTPSession(data: Data(), statusCode: 429, headers: ["Retry-After": value]))

        guard case .rateLimited(let limit, _) = try await failure(of: client) else {
            Issue.record("Expected rateLimited")
            return
        }

        #expect(limit.retryAfter == nil)
    }

    @Test func aRateLimitedResponseKeepsTheServerMessage() async throws {
        let body = Data(#"{"message":"Slow down"}"#.utf8)
        let client = makeClient(MockHTTPSession(data: body, statusCode: 429, headers: ["Retry-After": "2"]))

        guard case .rateLimited(_, let response) = try await failure(of: client) else {
            Issue.record("Expected rateLimited")
            return
        }

        #expect(response == .init(method: "GET", path: "/api/v4/acme/resource", status: 429, message: "Slow down"))
    }

    @Test func aRejectedWriteIsSentExactlyOnce() async throws {
        let transport = CountingHTTPTransport(statusCode: 429, headers: ["Retry-After": "1"])
        let client = makeClient(transport)

        do {
            try await client.perform(PostResourceRequest(body: .data(Data(#"{"name":"x"}"#.utf8))))
            Issue.record("Expected a throw")
        } catch {
            #expect(error is ShortcutError)
        }

        #expect(transport.requestCount == 1)
    }

    private func makeClient(_ transport: some HTTPTransport) -> ShortcutClient {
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
