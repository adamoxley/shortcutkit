import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CustomFieldWriteTests {
    private let fullFields =
        "id,name,description,canonical_name,enabled,field_type,fixed_position,"
        + "icon_set_identifier,position,story_types,values,created_at,updated_at,uri"
    private static let id = CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!)

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/custom-fields/{custom-field-public-id}` takes `after_id`, `before_id`,
    /// `description` (at most 1,024 characters), `enabled`, `icon_set_identifier` (1 to 63), `name` (1 to 63), `values`
    /// (the ordered list of enum values, where existing values left out are deleted), `values_add` and
    /// `values_remove`. It answers `{"entity": CustomField}`.
    /// Observed: Fixtures/custom-fields/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: the API answers 422 to a change of the name or description of a Shortcut-defined custom field,
    /// although the spec allows both.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/entity", in: .module))

        let field = try await testClient(transport).customFields(Self.id).update(
            with: .init(enabled: .set(false), name: .set("Urgency")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000c01",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"enabled":false,"name":"Urgency"}"#
        )
        #expect(field.name == "Priority")
    }

    @Test func valuesCanBeAddedUpdatedAndRemoved() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/entity", in: .module))
        let existing = CustomFieldValue.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000d01")!)
        let removed = CustomFieldValue.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000d02")!)

        _ = try await testClient(transport).customFields(Self.id).update(
            with: .init(
                valuesAdd: .set([.init(value: "Urgent", colorKey: .red)]),
                valuesRemove: .set([removed])))
        _ = try await testClient(transport).customFields(Self.id).update(
            with: .init(values: .set([.init(id: existing, value: "High", enabled: true)])))

        expectRequest(
            transport.requests[0],
            json: ##"{"values_add":[{"color_key":"red","value":"Urgent"}],"##
                + ##""values_remove":["00000000-0000-4000-8000-000000000d02"]}"##
        )
        expectRequest(
            transport.requests[1],
            json: ##"{"values":[{"enabled":true,"id":"00000000-0000-4000-8000-000000000d01","value":"High"}]}"##
        )
    }

    @Test func aCustomFieldCanBeMovedBesideAnother() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/entity", in: .module))
        let other = CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c02")!)

        _ = try await testClient(transport).customFields(Self.id).update(with: .init(afterID: .set(other)))

        expectRequest(transport.requests.first, json: #"{"after_id":"00000000-0000-4000-8000-000000000c02"}"#)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/entity", in: .module))

        _ = try await testClient(transport).customFields(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 63 characters"),
                    .init(name: "description", reason: "must be at most 1,024 characters"),
                    .init(name: "icon_set_identifier", reason: "must be 1 to 63 characters"),
                    .init(name: "values_add", reason: "each value must be 1 to 63 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).customFields(Self.id).update(
                with: .init(
                    description: .set(String(repeating: "a", count: 1_025)), iconSetIdentifier: .set(""),
                    name: .set(""), valuesAdd: .set([.init(value: "")])))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/custom-fields/{custom-field-public-id}` removes the custom field from the
    /// workspace and answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingACustomFieldSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).customFields(Self.id).delete()

        expectRequest(
            transport.requests.first, method: "DELETE",
            path: "/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000c01", query: [:])
    }

    @Test func deletingAMissingCustomFieldMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "DELETE", path: "/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000c01",
                    status: 404, message: nil))
        ) {
            try await testClient(transport).customFields(Self.id).delete()
        }
    }
}
