import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CustomFieldTests {
    private let fullFields =
        "id,name,description,canonical_name,enabled,field_type,fixed_position,"
        + "icon_set_identifier,position,story_types,values,created_at,updated_at,uri"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/custom-fields` takes `limit`, `cursor`, `order_by` (`name`, `updated_at`), `order_dir`,
    /// `filter` (`all`, which is the default) and `fields`, and answers a page of `CustomField`. `canonical_name`, `description`, `icon_set_identifier`, `position`, `story_types` and `values` are nullable.
    /// Observed: Fixtures/custom-fields/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/list", in: .module))

        let page = try await testClient(transport).customFields.list()

        #expect(page.items.map(\.name) == ["Priority", "Severity"])
        #expect(page.nextCursor == "field-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/custom-fields", query: ["fields": fullFields])
    }

    /// Observed against a live workspace: a value inside a custom field's own `values` has `enabled`, `entity_type`,
    /// `id`, `position` and `value`, with no `field` and no `color_key`.
    @Test func aValueInsideItsOwnFieldNeedsNoFieldOrColor() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                """
                {"current_items":1,"current_page":1,"total_items":1,"total_pages":1,"entities":[
                {"id":"00000000-0000-4000-8000-000000000a01","name":"Priority","description":"","canonical_name":"priority",
                "enabled":true,"field_type":"enum","fixed_position":false,"icon_set_identifier":null,"position":0,
                "story_types":null,"created_at":"2026-11-22T14:47:31Z","updated_at":"2026-11-22T14:47:31Z",
                "uri":"https://api.app.shortcut.com/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000a01",
                "values":[{"enabled":true,"entity_type":"custom-field-value","id":"00000000-0000-4000-8000-000000000a02",
                "position":0,"value":"Highest"}]}]}
                """))

        let page = try await testClient(transport).customFields.list()

        let value = try #require(page.items.first?.values?.first)
        #expect(value.value == "Highest")
        #expect(value.field == nil)
        #expect(value.colorKey == nil)
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/list", in: .module))

        let page = try await testClient(transport).customFields.list(.full)

        #expect(page.items[0].fieldType == "enum")
        #expect(page.items[0].canonicalName == "priority")
        #expect(page.items[0].storyTypes == [.feature, .bug])
        #expect(page.items[0].values?.first?.value == "High")
        #expect(page.items[0].values?.first?.colorKey == .red)
        #expect(page.items[0].values?.first?.field?.name == "Name 1")
        #expect(page.items[1].values == nil)
        #expect(page.items[1].storyTypes == nil)
        #expect(page.items[1].enabled == false)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/list", in: .module))

        _ = try await testClient(transport).customFields.list(limit: 5, order: .ascending(.name))

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/list", in: .module))

        _ = try await testClient(transport).customFields.list(after: "field-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/custom-fields",
            query: ["cursor": "field-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("custom-fields/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=field-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await field in testClient(transport).customFields.all(limit: 2) {
            names.append(field.name)
        }

        #expect(names == ["Priority", "Severity"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "field-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/list", in: .module))

        let page = try await testClient(transport).customFields.list(CustomFieldName.self)

        #expect(page.items.map(\.name) == ["Priority", "Severity"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).customFields.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/custom-fields/{custom-field-public-id}` answers `{"entity": CustomField}`.
    /// Observed: Fixtures/custom-fields/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("custom-fields/entity", in: .module))

        let field = try await testClient(transport).customFields(Self.id).get(.full)

        #expect(field.name == "Priority")
        expectRequest(
            transport.requests.first, method: "GET",
            path: "/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000c01", query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000c09", status: 404,
                    message: nil))
        ) {
            _ = try await testClient(transport).customFields(
                CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c09")!)
            ).get()
        }
    }

    // MARK: - Stories that use a custom field

    /// Spec: `GET /api/v4/{workspace-slug}/custom-fields/{custom-field-public-id}/stories` answers a page of `Story`,
    /// ordered by `updated_at`, `position` or `created_at`, with `filter` (`exclude_archived`, `include_archived`).
    /// Observed: a scripted empty page, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCustomFieldsStoriesAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).customFields(Self.id).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/custom-fields/00000000-0000-4000-8000-000000000c01/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let id = CustomField.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000c01")!)

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a custom field's name.
@Entity(CustomField.Field.self)
private struct CustomFieldName {
    let id: CustomField.ID
    let name: String
}
