import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkCustomFieldsTests {
    private let fullFields =
        "id,name,description,canonical_name,enabled,field_type,fixed_position,"
        + "icon_set_identifier,position,story_types,values,created_at,updated_at,uri"
    private static let priority = CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!)
    private static let area = CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c02")!)

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/custom-fields/bulk` takes `{"custom_fields": [...]}` with 1 to 100 items,
    /// each an `id` and the fields of a single update. It takes `limit`, `order_by`, `order_dir`, `filter` (`all`) and
    /// `fields`, and answers 200 with a page of the updated custom fields.
    /// Observed: Fixtures/custom-fields/bulk-updated.json, redacted from a live response. A page holds disabled fields
    /// too, so no `filter` is needed. An id that is not a custom field answers 422 and applies none of the updates.
    /// Discrepancy: the API answers 422 to a change of the name or description of a Shortcut-defined custom field,
    /// although the spec allows both. The answer names the item, as `{"custom_fields": [null, {"message": …}]}`.
    /// Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/bulk-updated", in: .module))

        let page = try await testClient(transport).customFields.update([
            .init(id: Self.priority, fields: .init(enabled: .set(false))),
            .init(id: Self.area, fields: .init(valuesAdd: .set([.init(value: "Urgent")]))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/custom-fields/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"custom_fields":[{"enabled":false,"id":"00000000-0000-4000-8000-000000000c01"},\
                {"id":"00000000-0000-4000-8000-000000000c02","values_add":[{"value":"Urgent"}]}]}
                """
        )
        #expect(page.items.map(\.name) == ["Priority", "Product Area"])
        #expect(page.items.map(\.enabled) == [true, true])
        #expect(page.items.map { $0.values?.count } == [5, 6])
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/bulk-updated", in: .module))

        _ = try await testClient(transport).customFields.update([.init(id: Self.priority, fields: .init())])

        expectRequest(
            transport.requests.first, json: #"{"custom_fields":[{"id":"00000000-0000-4000-8000-000000000c01"}]}"#)
    }

    /// Observed: Fixtures/custom-fields/bulk-updated-own.json, redacted from a live response for a custom field the
    /// workspace made itself. Its name and description can be changed, and its values come back with a `color_key`.
    @Test func aCustomFieldOfYourOwnCanBeRenamedAndDescribed() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/bulk-updated-own", in: .module))

        let page = try await testClient(transport).customFields.update([
            .init(id: Self.priority, fields: .init(description: .set("How big the team is."), name: .set("Team Size")))
        ])

        expectRequest(
            transport.requests.first,
            json: """
                {"custom_fields":[{"description":"How big the team is.",\
                "id":"00000000-0000-4000-8000-000000000c01","name":"Team Size"}]}
                """
        )
        #expect(page.items[0].name == "Team Size")
        #expect(page.items[0].description == "How big the team is.")
        #expect(page.items[0].values?.map(\.value) == ["Test1", "Test2", "Test3", "Test4", "Test5"])
        #expect(page.items[0].values?.first?.colorKey == .midnightBlue)
    }

    @Test func updatedCustomFieldsCanBeReadAsAModelOfYourOwn() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/bulk-updated", in: .module))

        let page = try await testClient(transport).customFields.update(
            [.init(id: Self.priority, fields: .init(enabled: .set(true)))], BulkCustomFieldName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Priority", "Product Area"])
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { _ in CustomField.BulkUpdate(id: Self.priority, fields: CustomField.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "custom_fields", reason: "must be 1 to 100 custom fields")], response: nil)
        ) {
            _ = try await testClient(transport).customFields.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "custom_fields[1].name", reason: "must be 1 to 63 characters")], response: nil)
        ) {
            _ = try await testClient(transport).customFields.update([
                .init(id: Self.priority, fields: .init()),
                .init(id: Self.area, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aCustomFieldTheAPIRefusesToChangeMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"custom_fields":[null,{"message":"The name and description of a Shortcut-defined Custom Field can not be updated."}]}"#,
                status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/custom-fields/bulk", status: 422, message: nil))
        ) {
            _ = try await testClient(transport).customFields.update([
                .init(id: Self.priority, fields: .init(enabled: .set(false))),
                .init(id: Self.area, fields: .init(description: .set("Changed"))),
            ])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/custom-fields/bulk` takes `{"custom_field_ids": [...]}` with 1 to 100
    /// ids, and answers 204.
    /// Observed: a custom field the workspace made itself is deleted with a 204. An id that is not a custom field
    /// answers 422 and deletes none of them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderCustomFieldIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).customFields.delete([Self.priority, Self.area])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/custom-fields/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: """
                {"custom_field_ids":["00000000-0000-4000-8000-000000000c01",\
                "00000000-0000-4000-8000-000000000c02"]}
                """
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "custom_field_ids", reason: "must be 1 to 100 custom fields")], response: nil)
        ) {
            try await testClient(transport).customFields.delete((0..<count).map { _ in Self.priority })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACustomFieldMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"message":"Invalid param: custom_field_ids=|00000000-0000-4000-8000-000000000001|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/custom-fields/bulk", status: 422,
                    message: "Invalid param: custom_field_ids=|00000000-0000-4000-8000-000000000001|"))
        ) {
            try await testClient(transport).customFields.delete([Self.priority])
        }
    }
}

/// A model of the tests' own: just a custom field's name.
@Entity(CustomField.Field.self)
private struct BulkCustomFieldName {
    let id: CustomField.ID
    let name: String
}
