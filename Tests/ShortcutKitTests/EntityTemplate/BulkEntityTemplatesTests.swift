import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkEntityTemplatesTests {
    private let fullFields = "id,name,author,story_contents,created_at,updated_at,last_used_at,uri"
    private static let bug = EntityTemplate.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000e0001")!)
    private static let plain = EntityTemplate.ID(UUID(uuidString: "00000000-0000-4000-8000-0000000e0002")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/entity-templates/bulk` takes `{"entity_templates": [...]}` with 1 to 100
    /// items, each the same as a single create's body (`name`, `story_contents` and `author_id`). It takes `limit`,
    /// `order_by` (`updated_at`), `order_dir`, `filter` (`all`) and `fields`, and answers 201 with a page.
    /// Observed: Fixtures/entity-templates/bulk-created.json, redacted from a live response. The page holds only the
    /// templates created, and `limit` as large as their number puts them all on it. An invalid item answers 400 and
    /// creates none.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachTemplateIsSentUnderEntityTemplatesAndTheNewOnesComeBackOnOnePage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).entityTemplates.create([
            .init(name: "Bug report", storyContents: .init(description: "Steps.", storyType: .bug)),
            .init(name: "Plain story", storyContents: .init()),
        ])

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/entity-templates/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"entity_templates":[{"name":"Bug report","story_contents":{"description":"Steps.","story_type":"bug"}},\
                {"name":"Plain story","story_contents":{}}]}
                """
        )
        #expect(page.items.map(\.id) == [Self.bug, Self.plain])
        #expect(page.items.map(\.name) == ["Bug report", "Plain story"])
        #expect(page.items[0].author?.name == "Ada Example")
        #expect(page.nextCursor == nil)
        #expect(page.total == 2)
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/bulk-created", in: .module, status: 201))

        let page = try await testClient(transport).entityTemplates.create(
            [.init(name: "Bug report", storyContents: .init())], BulkTemplateName.self)

        expectRequest(transport.requests.first, query: ["limit": "1", "fields": "id,name"])
        #expect(page.items.map(\.name) == ["Bug report", "Plain story"])
    }

    @Test(arguments: [0, 101])
    func aCreateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let templates = (0..<count).map { EntityTemplate.Create(name: "Template \($0)", storyContents: .init()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "entity_templates", reason: "must be 1 to 100 entity templates")], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates.create(templates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aTemplateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "entity_templates[1].name", reason: "must be 1 to 128 characters")], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates.create([
                .init(name: "Fine", storyContents: .init()), .init(name: "", storyContents: .init()),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aRejectedBulkCreateMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 400))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(method: "POST", path: "/api/v4/acme/entity-templates/bulk", status: 400, message: nil))
        ) {
            _ = try await testClient(transport).entityTemplates.create([.init(name: "Bug", storyContents: .init())])
        }
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/entity-templates/bulk` takes `{"entity_templates": [...]}` with 1 to 100
    /// items, each an `id` and the fields of a single update (`name` and `story_contents`). It takes the list parameters
    /// and answers 200 with a page of the updated templates.
    /// Observed: Fixtures/entity-templates/bulk-updated.json, redacted from a live response. An id that is not a
    /// template answers 422 and applies none of the updates.
    /// Discrepancy: none. Validated against the live API.
    @Test func eachUpdateIsSentWithItsIdAndOnlyTheFieldsSet() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/bulk-updated", in: .module))

        let page = try await testClient(transport).entityTemplates.update([
            .init(id: Self.bug, fields: .init(name: .set("Bug"))),
            .init(
                id: Self.plain,
                fields: .init(storyContents: .set(.init(description: .set("Changed."), storyType: .set(.feature))))),
        ])

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/entity-templates/bulk",
            query: ["limit": "2", "fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: """
                {"entity_templates":[{"id":"00000000-0000-4000-8000-0000000e0001","name":"Bug"},\
                {"id":"00000000-0000-4000-8000-0000000e0002",\
                "story_contents":{"description":"Changed.","story_type":"feature"}}]}
                """
        )
        #expect(page.items.map(\.name) == ["Bug", "Plain story"])
        #expect(page.nextCursor == nil)
    }

    @Test func anUpdateWithNoFieldsSendsOnlyTheId() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/bulk-updated", in: .module))

        _ = try await testClient(transport).entityTemplates.update([.init(id: Self.bug, fields: .init())])

        expectRequest(
            transport.requests.first,
            json: #"{"entity_templates":[{"id":"00000000-0000-4000-8000-0000000e0001"}]}"#)
    }

    @Test(arguments: [0, 101])
    func anUpdateCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()
        let updates = (0..<count).map { _ in EntityTemplate.BulkUpdate(id: Self.bug, fields: EntityTemplate.Update()) }

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "entity_templates", reason: "must be 1 to 100 entity templates")], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates.update(updates)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anUpdateOutsideTheLimitsIsNamedByItsPlaceInTheList() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "entity_templates[1].name", reason: "must be 1 to 128 characters")], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates.update([
                .init(id: Self.bug, fields: .init()), .init(id: Self.plain, fields: .init(name: .set(""))),
            ])
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotATemplateMapsToValidationOnUpdate() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(#"{"message":"Invalid param: id=|00000000-0000-4000-8000-000000000001|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "PATCH", path: "/api/v4/acme/entity-templates/bulk", status: 422,
                    message: "Invalid param: id=|00000000-0000-4000-8000-000000000001|"))
        ) {
            _ = try await testClient(transport).entityTemplates.update([.init(id: Self.bug, fields: .init())])
        }
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/entity-templates/bulk` takes `{"entity_template_ids": [...]}` with 1 to
    /// 100 ids, and answers 204.
    /// Observed: the templates are deleted with a 204. An id that is not a template answers 422 and deletes none of
    /// them, and an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderEntityTemplateIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).entityTemplates.delete([Self.bug, Self.plain])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/entity-templates/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: """
                {"entity_template_ids":["00000000-0000-4000-8000-0000000e0001",\
                "00000000-0000-4000-8000-0000000e0002"]}
                """
        )
    }

    @Test(arguments: [0, 101])
    func aDeleteCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "entity_template_ids", reason: "must be 1 to 100 entity templates")],
                response: nil)
        ) {
            try await testClient(transport).entityTemplates.delete((0..<count).map { _ in Self.bug })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotATemplateMapsToValidationOnDelete() async throws {
        let transport = MockTransport()
        transport.script(
            .init(),
            reply: .json(
                #"{"message":"Invalid param: entity_template_ids=|00000000-0000-4000-8000-000000000001|"}"#,
                status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/entity-templates/bulk", status: 422,
                    message: "Invalid param: entity_template_ids=|00000000-0000-4000-8000-000000000001|"))
        ) {
            try await testClient(transport).entityTemplates.delete([Self.bug])
        }
    }
}

/// A model of the tests' own: just a template's name.
@Entity(EntityTemplate.Field.self)
private struct BulkTemplateName {
    let id: EntityTemplate.ID
    let name: String
}
