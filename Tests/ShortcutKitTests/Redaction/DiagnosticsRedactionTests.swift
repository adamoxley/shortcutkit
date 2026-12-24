import Foundation
import ShortcutKit
import Testing

/// The token must not appear in anything the SDK prints or emits. It is short and ordinary on purpose, so only an
/// exact match removes it, not a pattern for token-shaped text.
@Suite struct DiagnosticsRedactionTests {
    private static let token = "s3cr3t-token"

    // MARK: - Identity and client

    @Test func theIdentityDescriptionsNeverIncludeTheToken() {
        let identity = Identity(token: Self.token, workspace: "acme")

        for text in [
            identity.description,
            identity.debugDescription,
            String(describing: identity),
            String(reflecting: identity),
            "\(identity)",
        ] {
            #expect(!text.contains(Self.token), "\(text)")
        }
    }

    @Test func dumpOfAnIdentityNeverIncludesTheToken() {
        var output = ""
        dump(Identity(token: Self.token, workspace: "acme"), to: &output)

        #expect(!output.contains(Self.token), "\(output)")
        #expect(output.contains("acme"))
    }

    @Test func dumpAndDescriptionOfAClientNeverIncludeTheToken() {
        let client = ShortcutClient(identity: Identity(token: Self.token, workspace: "acme"))
        var output = ""
        dump(client, to: &output)

        for text in [output, client.description, String(describing: client), String(reflecting: client)] {
            #expect(!text.contains(Self.token), "\(text)")
        }
    }

    // MARK: - Errors

    @Test func everyKindOfErrorDescriptionExcludesTheToken() async throws {
        var kinds: Set<String> = []

        for scenario in try scenarios() {
            let error = try await failure(scenario)
            kinds.insert(type(of: error))

            var dumped = ""
            dump(error, to: &dumped)

            for text in [
                error.description,
                String(describing: error),
                String(reflecting: error),
                error.localizedDescription,
                dumped,
            ] {
                #expect(!text.contains(Self.token), "\(type(of: error)): \(text)")
            }
        }

        #expect(kinds == Self.allErrorKinds)
    }

    @Test func aMessageContainingTheTokenIsRedactedInTheError() async throws {
        let client = makeClient(
            MockHTTPSession(data: Data(#"{"message":"bad s3cr3t-token here"}"#.utf8), statusCode: 404))

        guard case .notFound(let response) = try await failure(of: client) else {
            Issue.record("Expected notFound")
            return
        }

        #expect(response.message == "bad [redacted] here")
    }

    @Test func aMessageNamingAnIdKeepsTheId() async throws {
        let client = makeClient(
            MockHTTPSession(
                data: Data(
                    #"{"message":"Invalid param: custom_field_ids=|00000000-0000-4000-8000-000000000001|"}"#.utf8),
                statusCode: 404))

        guard case .notFound(let response) = try await failure(of: client) else {
            Issue.record("Expected notFound")
            return
        }

        #expect(response.message == "Invalid param: custom_field_ids=|00000000-0000-4000-8000-000000000001|")
    }

    // MARK: - Observer events

    @Test func observerEventsNeverIncludeTheTokenAndShowRedactedHeaders() async throws {
        let events = ObservedEvents()
        let client = ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
            configuration: Configuration(
                transport: MockHTTPSession(
                    data: Data(), statusCode: 500, headers: ["Set-Cookie": "session=\(Self.token)"]),
                observer: events.observer
            )
        )

        _ = try? await client.perform(GetResourceRequest())

        var kinds: Set<String> = []

        for event in events.all {
            kinds.insert(type(of: event))

            var dumped = ""
            dump(event, to: &dumped)

            for text in ["\(event)", String(reflecting: event), dumped] {
                #expect(!text.contains(Self.token), "\(text)")
            }
        }

        #expect(kinds == ["request", "response"])

        guard case .request(_, _, let headers) = try #require(events.all.first) else {
            Issue.record("Expected a request event first")
            return
        }

        #expect(headers["Authorization"] == "[redacted]")
        #expect(headers["User-Agent"] == "ShortcutKit")
    }

    @Test func aFailureEventNeverIncludesTheToken() async throws {
        let events = ObservedEvents()
        let client = ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
            configuration: Configuration(transport: ThrowingHTTPSession(), observer: events.observer)
        )

        _ = try? await client.perform(GetResourceRequest())

        let failure = try #require(events.all.last)

        #expect(type(of: failure) == "failure")
        #expect(!"\(failure)".contains(Self.token))
    }

    // MARK: - The one place that decides

    @Test func credentialHeadersAreRedactedWhateverTheirCase() {
        let headers = Redaction.redactedHeaders([
            "authorization": "Bearer \(Self.token)",
            "Cookie": "id=\(Self.token)",
            "X-Api-Key": Self.token,
            "X-Custom": "keep",
        ])

        #expect(headers["authorization"] == "[redacted]")
        #expect(headers["Cookie"] == "[redacted]")
        #expect(headers["X-Api-Key"] == "[redacted]")
        #expect(headers["X-Custom"] == "keep")
    }

    @Test func theTokenAndCredentialShapedTextAreRedacted() {
        let redacted = Redaction.redact("a \(Self.token) b Bearer abc.def c", token: Self.token)

        #expect(redacted == "a [redacted] b [redacted] c")
    }

    /// A token as the API issues it: a prefix naming the kind and the workspace, then a long encoded run.
    private static let issuedToken =
        "sct_rwa_acme_OTFmY2FkODEtZGJmYy00NTRmLTg1MzgtMDZkNThiOWFlMzdkOmQ4YzExODJiLTE4"
        + "NTItNGFmYi05MTcyLTFkMDU0NzVkZmEzZTpjMGE2NWFmNmY5ZjY0OGJkYmIwN2JjYjRlYjgwNDliMA"

    @Test func aTokenAsTheAPIIssuesItIsRedactedWhenTheClientHoldsIt() {
        let redacted = Redaction.redact("rejected \(Self.issuedToken) for acme", token: Self.issuedToken)

        #expect(redacted == "rejected [redacted] for acme")
    }

    @Test func aTokenAsTheAPIIssuesItIsRedactedByItsShapeAlone() {
        let redacted = Redaction.redact("rejected \(Self.issuedToken) for acme", token: "")

        #expect(redacted == "rejected [redacted] for acme")
    }

    @Test func aTokenAsTheAPIIssuesItIsRedactedAfterBearer() {
        let redacted = Redaction.redact("Bearer \(Self.issuedToken)", token: Self.issuedToken)

        #expect(!redacted.contains(Self.issuedToken))
        #expect(redacted.contains("[redacted]"))
    }

    @Test func aUUIDOnItsOwnIsAnIdAndIsKept() {
        let text = "Invalid param: id=|00000000-0000-4000-8000-000000000001|"

        #expect(Redaction.redact(text, token: Self.token) == text)
    }

    @Test func aTokenThatIsAUUIDIsStillRemovedByExactMatch() {
        let uuidToken = "6b030083-576f-4f9a-9506-55c78fcaa3ef"

        #expect(Redaction.redact("bad \(uuidToken) here", token: uuidToken) == "bad [redacted] here")
    }

    @Test(arguments: [
        "00000000-0000-4000-8000-000000000001-abcdef",
        "abcdefghijklmnopqrstuvwxyz0123456789",
        "sct_rwa_acme_bm90LWEtcmVhbC10b2tlbi1qdXN0LWEtbG9uZy1ydW4",
    ])
    func aLongTokenShapedRunIsStillRedacted(run: String) {
        #expect(Redaction.redact("bad \(run) here", token: Self.token) == "bad [redacted] here")
    }

    // MARK: - Exhaustive on purpose
    //
    // These switches have no default. Adding an error case or an observer event without deciding how it is redacted
    // stops this file compiling, so the new diagnostic cannot be forgotten.

    private static let allErrorKinds: Set<String> = [
        "unauthorized", "forbidden", "notFound", "conflict", "validation", "rateLimited",
        "server", "unexpected", "transport", "decoding",
    ]

    private func type(of error: ShortcutError) -> String {
        switch error {
        case .unauthorized: "unauthorized"
        case .forbidden: "forbidden"
        case .notFound: "notFound"
        case .conflict: "conflict"
        case .validation: "validation"
        case .rateLimited: "rateLimited"
        case .server: "server"
        case .unexpected: "unexpected"
        case .transport: "transport"
        case .decoding: "decoding"
        }
    }

    private func type(of event: Observer.Event) -> String {
        switch event {
        case .request: "request"
        case .response: "response"
        case .writeLimit: "writeLimit"
        case .failure: "failure"
        case .retry: "retry"
        case .fieldDropped: "fieldDropped"
        }
    }

    // MARK: - Helpers

    private struct Scenario {
        let transport: any HTTPTransport
    }

    private func scenarios() throws -> [Scenario] {
        let message = Data(#"{"message":"rejected s3cr3t-token for acme"}"#.utf8)
        let statuses = [401, 403, 404, 409, 400, 429, 500, 418]

        return statuses.map { Scenario(transport: MockHTTPSession(data: message, statusCode: $0)) } + [
            Scenario(transport: ThrowingHTTPSession(error: URLError(.notConnectedToInternet))),
            Scenario(transport: MockHTTPSession(data: Data(#"{"id":5,"name":"s3cr3t-token"}"#.utf8), statusCode: 200)),
        ]
    }

    private func failure(_ scenario: Scenario) async throws -> ShortcutError {
        try await failure(of: makeClient(scenario.transport))
    }

    private func makeClient(_ transport: some HTTPTransport) -> ShortcutClient {
        ShortcutClient(
            identity: Identity(token: Self.token, workspace: "acme"),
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
