import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct RequestBodyOrderTests {
    private let date = ISO8601DateFormatter().date(from: "2026-12-01T00:00:00Z")!

    /// Spec: a JSON object has no key order, so the API accepts any.
    /// Observed: `JSONEncoder` builds a dictionary and writes its keys in that dictionary's order, which differs from
    /// one run to the next, so a test that compared the raw body failed about one run in three.
    /// Discrepancy: none. The SDK sorts the keys, so a body is the same bytes every time and is easy to assert on.
    @Test func aBodyWithManyKeysIsWrittenInSortedOrder() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{}}"#, status: 201))

        _ = try? await testClient(transport).labels.create(
            .init(name: "Growth", color: "#6515dd", description: "Launch work.", externalID: "ext-1"), CreatedLabel.self
        )

        let body = try #require(transport.requests.first?.httpBody)
        #expect(
            String(bytes: body, encoding: .utf8)
                == ##"{"color":"#6515dd","description":"Launch work.","external_id":"ext-1","name":"Growth"}"##)
    }

    @Test func aBodyBuiltWithItsOwnEncoderIsSortedToo() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"entity":{}}"#, status: 201))

        _ = try? await testClient(transport).epics.create(
            .init(
                name: "Launch", completedAtOverride: date, deadline: date, description: "Onboarding.",
                externalID: "ext-1"))

        let body = try #require(transport.requests.first?.httpBody)
        #expect(
            String(bytes: body, encoding: .utf8)
                == #"{"completed_at_override":"2026-12-01T00:00:00Z","deadline":"2026-12-01T00:00:00Z","#
                + #""description":"Onboarding.","external_id":"ext-1","name":"Launch"}"#)
    }
}

/// A model of the test's own, so the create decodes whatever the script answers.
@Entity(Label.Field.self)
private struct CreatedLabel {
    let id: Label.ID
}
