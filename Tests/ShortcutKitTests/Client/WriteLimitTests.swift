import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct WriteLimitTests {
    private let policy = "\"workspace-writes\";q=200;w=60"
    private let status = "\"workspace-writes\";a=150;w=42"

    /// Spec: `RateLimit-Policy` is `"workspace-writes";q=200;w=60` and `RateLimit` is `"workspace-writes";a=150;w=42`.
    @Test func bothHeadersGiveTheWholeLimit() {
        let limit = WriteLimit(policy: policy, status: status)

        #expect(limit == WriteLimit(allowance: 200, window: .seconds(60), remaining: 150, recoversIn: .seconds(42)))
        #expect(limit?.isExhausted == false)
    }

    @Test func oneHeaderGivesWhatItHolds() {
        #expect(WriteLimit(policy: nil, status: status) == WriteLimit(remaining: 150, recoversIn: .seconds(42)))
        #expect(WriteLimit(policy: policy, status: nil) == WriteLimit(allowance: 200, window: .seconds(60)))
    }

    @Test func nothingUsableGivesNoLimit() {
        #expect(WriteLimit(policy: nil, status: nil) == nil)
        #expect(WriteLimit(policy: "garbage", status: "\"other\";a=1;w=2") == nil)
        #expect(WriteLimit(policy: "\"workspace-writes\";q=lots", status: "\"workspace-writes\";a=-1") == nil)
    }

    @Test func noWritesLeftIsExhausted() {
        #expect(WriteLimit(policy: nil, status: "\"workspace-writes\";a=0;w=30")?.isExhausted == true)
    }

    @Test func theWorkspaceWritesEntryIsFoundAmongOthers() {
        let list = "\"burst\";q=5;w=1, \"workspace-writes\";q=200;w=60"

        #expect(WriteLimit(policy: list, status: nil)?.allowance == 200)
    }

    @Test func a429KeepsTheWriteLimitWithItsWait() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"message":"workspace write limit"}"#, status: 429,
                headers: ["Retry-After": "42", "RateLimit-Policy": policy, "RateLimit": "\"workspace-writes\";a=0;w=42"]))

        do {
            _ = try await testClient(transport).stories.search(.text("x"))
            Issue.record("Expected a throw")
        } catch ShortcutError.rateLimited(let limit, _) {
            #expect(limit.retryAfter == .seconds(42))
            #expect(limit.writeLimit?.isExhausted == true)
            #expect(limit.writeLimit?.allowance == 200)
        }
    }

    @Test func theObserverIsToldWhatIsLeftAfterEachResponseThatSaysSo() async throws {
        let events = ObservedEvents()
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entities":[]}"#, headers: ["RateLimit": status]), times: 1)
        transport.script(.init(), reply: .json(#"{"entities":[]}"#))

        let client = ShortcutClient(
            identity: Identity(token: "token", workspace: "acme"),
            configuration: Configuration(transport: transport, observer: events.observer))

        _ = try await client.stories.search(.text("x"))
        _ = try await client.stories.search(.text("x"))

        let limits = events.all.compactMap { event -> WriteLimit? in
            if case .writeLimit(_, let limit) = event { limit } else { nil }
        }

        #expect(limits == [WriteLimit(remaining: 150, recoversIn: .seconds(42))])
    }
}
