import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CreateCustomFieldTests {
    private let fullFields =
        "id,name,description,canonical_name,enabled,field_type,fixed_position,"
        + "icon_set_identifier,position,story_types,values,created_at,updated_at,uri"

    /// Spec: `POST /api/v4/{workspace-slug}/custom-fields` adds an enum custom field. It takes `name` and `values`
    /// (1 to 100, each with `value` and optional `color_key` and `enabled`), and optional `description`, `enabled` and
    /// `icon_set_identifier`. It answers 201 with `{"entity": CustomField}`.
    /// Observed: Fixtures/custom-fields/entity.json is used as the response, not recorded.
    @Test func creatingSendsTheBodyAndReturnsTheFieldFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/entity", in: .module, status: 201))

        _ = try await testClient(transport).customFields.create(
            .init(
                name: "Priority",
                values: [.init(value: "Urgent", colorKey: .red), .init(value: "Normal", enabled: false)],
                enabled: true))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/custom-fields",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json:
                #"{"enabled":true,"name":"Priority","values":[{"color_key":"red","value":"Urgent"},"#
                + #"{"enabled":false,"value":"Normal"}]}"#
        )
    }

    @Test func aFieldWithNoValuesOrAnOverlongNameIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 63 characters"),
                    .init(name: "values", reason: "must be 1 to 100 values"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).customFields.create(
                .init(name: String(repeating: "a", count: 64), values: []))
        }

        #expect(transport.requests.isEmpty)
    }
}
