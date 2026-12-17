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
    /// Observed: Fixtures/custom-fields/created.json is the live response to this request in the shortcutapp workspace.
    @Test func creatingSendsTheBodyAndReturnsTheFieldFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/created", in: .module, status: 201))

        let field = try await testClient(transport).customFields.create(
            .init(
                name: "Priority",
                values: [.init(value: "Urgent", colorKey: .red), .init(value: "Normal", enabled: false)],
                enabled: true))

        #expect(field.name == "SDK live check")
        #expect(field.canonicalName == nil)
        #expect(field.values?.count == 2)
        #expect(field.values?[1].colorKey == nil)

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

    /// Observed: the sandbox workspace is at its plan's custom field limit, so a live create answers 403 with this body.
    @Test func aWorkspaceAtItsPlanLimitMapsToForbidden() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"reason_tag":"entitlement-violation","entitlement_tag":"true-custom-fields-create","#
                    + #""message":"You've reached your limit for Custom Fields. Upgrade to a higher tier to get access to more."}"#,
                status: 403))

        do {
            _ = try await testClient(transport).customFields.create(.init(name: "Priority", values: [.init(value: "A")]))
            Issue.record("Expected a throw")
        } catch ShortcutError.forbidden(let response) {
            #expect(response.status == 403)
        }
    }

    /// Observed: a live create with two equal values answers 422 and names them.
    @Test func equalValuesMapToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"message":"The enum values for a Custom Field must be distinct.","duplicates":["A"]}"#, status: 422))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).customFields.create(
                .init(name: "Dup", values: [.init(value: "A"), .init(value: "A")]))
        }
    }
}
