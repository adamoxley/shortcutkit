import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct EntityTemplateTests {
    private let fullFields = "id,name,author,story_contents,created_at,updated_at,last_used_at,uri"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/entity-templates` takes `limit` (1 to 100), `cursor`, `order_by`
    /// (`updated_at`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of `EntityTemplate`.
    /// Observed: Fixtures/entity-templates/list.first-page.json, recorded from the sandbox. A template that sets
    /// nothing has only `story_contents.description: null`, and the API leaves every empty list out.
    /// Discrepancy: `order_dir` is read only when `order_by` is sent too, and `order_by` alone sorts oldest first,
    /// while no ordering at all sorts newest first. The spec marks no field required, but every field but the lists in
    /// the story contents was always present.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/list.first-page", in: .module))

        let page = try await testClient(transport).entityTemplates.list()

        #expect(page.items.map(\.name) == ["SDK Sandbox sdkw rich", "SDK Sandbox sdkw min"])
        #expect(page.nextCursor == "template-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/entity-templates",
            query: ["fields": fullFields])
    }

    @Test func aTemplateHoldsTheContentsOfTheStoryItMakes() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        let template = try await testClient(transport).entityTemplates(Self.id).get()
        let contents = template.storyContents

        #expect(template.id.rawValue == UUID(uuidString: "00000000-0000-4000-8000-000000000e01"))
        #expect(template.author?.name == "SDK Second")
        #expect(template.lastUsedAt == template.createdAt)
        #expect(contents.name == "Templated story")
        #expect(contents.description == "A **template** description")
        #expect(contents.storyType == .bug)
        #expect(contents.estimate == 3)
        #expect(contents.deadline != nil)
        #expect(contents.epic?.id.rawValue == 43)
        #expect(contents.iteration?.id.rawValue == 76)
        #expect(contents.team?.name == "A O's Team")
        #expect(contents.project == nil)
        #expect(contents.workflowState?.workflowName == "Standard")
        #expect(contents.owners.map(\.name) == ["SDK Second"])
        #expect(contents.followers.map(\.name) == ["SDK Tester"])
        #expect(contents.labels.map(\.name) == ["sandbox/area-sdk"])
        #expect(contents.externalLinks == [URL(string: "https://example.test/a")!])
        #expect(contents.customFields.count == 1)
        #expect(contents.files.isEmpty)
        #expect(contents.linkedFiles.isEmpty)
    }

    @Test func checklistItemsAndSubTasksKeepTheirOrderAndOwners() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        let contents = try await testClient(transport).entityTemplates(Self.id).get().storyContents

        #expect(contents.tasks.map(\.description) == ["First task", "Done task"])
        #expect(contents.tasks.map(\.complete) == [false, true])
        #expect(contents.tasks.map(\.position) == [0, 1])
        #expect(contents.tasks[0].owners.map(\.name) == ["SDK Second"])
        #expect(contents.tasks[1].owners.isEmpty)
        #expect(contents.subTasks.map(\.name) == ["A subtask"])
        #expect(contents.subTasks[0].owners.map(\.name) == ["SDK Tester"])
        #expect(contents.subTasks[0].workflowState?.name == "In Progress")
    }

    /// Observed: Fixtures/entity-templates/entity.minimal.json, a template made with an empty `story_contents`.
    @Test func aTemplateWithNothingSetHasNoContents() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity.minimal", in: .module))

        let contents = try await testClient(transport).entityTemplates(Self.id).get().storyContents

        #expect(contents.description == nil)
        #expect(contents.name == nil)
        #expect(contents.storyType == nil)
        #expect(contents.epic == nil)
        #expect(contents.owners.isEmpty)
        #expect(contents.tasks.isEmpty)
        #expect(contents.subTasks.isEmpty)
        #expect(contents.customFields.isEmpty)
        #expect(contents.externalLinks.isEmpty)
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/list.first-page", in: .module))

        _ = try await testClient(transport).entityTemplates.list(limit: 5, order: .descending(.updatedAt))

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_by": "updated_at", "order_dir": "desc", "fields": fullFields]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/list.last-page", in: .module))

        let page = try await testClient(transport).entityTemplates.list(after: "template-cursor-two")

        #expect(page.nextCursor == nil)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/entity-templates",
            query: ["cursor": "template-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("entity-templates/list.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=template-cursor-two") == true }),
            reply: try .fixture("entity-templates/list.last-page", in: .module))

        var names: [String] = []
        for try await template in testClient(transport).entityTemplates.all(limit: 2) {
            names.append(template.name)
        }

        #expect(names == ["SDK Sandbox sdkw rich", "SDK Sandbox sdkw min", "SDK Sandbox sdkw author"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "template-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/list.first-page", in: .module))

        let page = try await testClient(transport).entityTemplates.list(TemplateName.self)

        #expect(page.items.map(\.name) == ["SDK Sandbox sdkw rich", "SDK Sandbox sdkw min"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).entityTemplates.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/entity-templates/{entity-template-public-id}` takes `fields` and answers
    /// `{"entity": EntityTemplate}`.
    /// Observed: Fixtures/entity-templates/entity.json, recorded from the sandbox. `fields` takes the top-level fields
    /// only: `story_contents.name` is 400.
    /// Discrepancy: none.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("entity-templates/entity", in: .module))

        let template = try await testClient(transport).entityTemplates(Self.id).get(.full)

        #expect(template.name == "SDK Sandbox sdkw rich")
        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/entity-templates/00000000-0000-4000-8000-000000000E01",
            query: ["fields": fullFields]
        )
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        let missing = EntityTemplate.ID(UUID(uuidString: "00000000-0000-0000-0000-000000000000")!)

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/entity-templates/00000000-0000-0000-0000-000000000000",
                    status: 404, message: nil))
        ) {
            _ = try await testClient(transport).entityTemplates(missing).get()
        }
    }

    static let id = EntityTemplate.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e01")!)
}

/// A model of the tests' own: just a template's name.
@Entity(ShortcutKit.EntityTemplate.Field.self)
private struct TemplateName {
    let id: ShortcutKit.EntityTemplate.ID
    let name: String
}
