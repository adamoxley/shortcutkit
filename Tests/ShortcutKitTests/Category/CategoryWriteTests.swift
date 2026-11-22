import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CategoryWriteTests {
    private let fullFields =
        "id,name,archived,color,"
        + "external_id,created_at,updated_at,uri"
    private static let id = Category.ID(201)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/categories` requires `name` (1 to 128 characters) and takes `color`
    /// (`#` and six hex digits) and `external_id` (1 to 128). It answers `{"entity": Category}`.
    /// Observed: Fixtures/categories/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsOnlyTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/entity", in: .module, status: 201))

        let category = try await testClient(transport).categories.create(.init(name: "Growth"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/categories",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Growth"}"#
        )
        #expect(category.id.rawValue == 201)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/entity", in: .module, status: 201))

        _ = try await testClient(transport).categories.create(
            .init(name: "Growth", color: "#6515dd", externalID: "growth-1"), .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: ##"{"color":"#6515dd","external_id":"growth-1","name":"Growth"}"##
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 128 characters"),
                    .init(name: "color", reason: "must be a hex code such as #6515dd"),
                    .init(name: "external_id", reason: "must be 1 to 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).categories.create(
                .init(name: "", color: "purple", externalID: ""))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/categories/{category-public-id}` takes `archived`, `color` (nullable) and
    /// `name`, and answers `{"entity": Category}`.
    /// Observed: Fixtures/categories/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/entity", in: .module))

        _ = try await testClient(transport).categories(Self.id).update(
            with: .init(archived: .set(true), name: .set("Acquisition")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/categories/201",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"archived":true,"name":"Acquisition"}"#
        )
    }

    @Test func clearingTheColorSendsNull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/entity", in: .module))

        _ = try await testClient(transport).categories(Self.id).update(with: .init(color: .clear))

        expectRequest(transport.requests.first, json: #"{"color":null}"#)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("categories/entity", in: .module))

        _ = try await testClient(transport).categories(Self.id).update(with: .init())

        expectRequest(transport.requests.first, json: "{}")
    }

    @Test func aBadColorOrNameIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 128 characters"),
                    .init(name: "color", reason: "must be a hex code such as #6515dd"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).categories(Self.id).update(
                with: .init(color: .set("#fff"), name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/categories/{category-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingACategorySendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).categories(Self.id).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/categories/201", query: [:])
    }

    @Test func deletingAMissingCategoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/categories/1", status: 404, message: nil))
        ) {
            try await testClient(transport).categories(Category.ID(1)).delete()
        }
    }
}
