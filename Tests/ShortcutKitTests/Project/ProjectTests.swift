import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct ProjectTests {
    private let fullFields =
        "id,name,description,abbreviation,archived,color,external_id,iteration_length,show_thermometer,"
        + "days_to_thermometer,start_time,workflow,created_at,updated_at,app_url,uri,followers,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/projects` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`,
    /// `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of `Project`. `abbreviation`, `color`, `days_to_thermometer`, `description`, `external_id` and `start_time` are nullable.
    /// Observed: Fixtures/projects/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/list", in: .module))

        let page = try await testClient(transport).projects.list()

        #expect(page.items.map(\.name) == ["Billing", "Growth"])
        #expect(page.nextCursor == "project-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/projects", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndNullsAreNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/list", in: .module))

        let page = try await testClient(transport).projects.list(.full)

        #expect(page.items[0].abbreviation == "BIL")
        #expect(page.items[0].color == "#6515dd")
        #expect(page.items[0].iterationLength == 2)
        #expect(page.items[0].daysToThermometer == 3)
        #expect(page.items[0].followers.items.count == 1)
        #expect(page.items[1].abbreviation == nil)
        #expect(page.items[1].startTime == nil)
        #expect(page.items[1].archived)

        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/list", in: .module))

        _ = try await testClient(transport).projects.list(limit: 5, order: .descending(.updatedAt), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "updated_at", "order_dir": "desc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/list", in: .module))

        _ = try await testClient(transport).projects.list(after: "project-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/projects",
            query: ["cursor": "project-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("projects/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=project-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await project in testClient(transport).projects.all(limit: 2) {
            names.append(project.name)
        }

        #expect(names == ["Billing", "Growth"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "project-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/list", in: .module))

        let page = try await testClient(transport).projects.list(ProjectName.self)

        #expect(page.items.map(\.name) == ["Billing", "Growth"])
        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).projects.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    /// Spec: `GET .../workflows/{workflow-public-id}/projects` takes `limit`, `cursor`, `order_by` (`updated_at`), `order_dir`, `filter` and `fields`, and answers a page of `Project`.
    /// Observed: Fixtures/projects/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aWorkflowsProjectsAreListedUnderTheWorkflow() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/list", in: .module))

        let page = try await testClient(transport).workflows(Workflow.ID(500_000_327)).projects.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/workflows/500000327/projects",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/projects/{project-public-id}` answers `{"entity": Project}`.
    /// Observed: Fixtures/projects/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("projects/entity", in: .module))

        let project = try await testClient(transport).projects(Project.ID(301)).get(.full)

        #expect(project.name == "Billing")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/projects/301", query: ["fields": fullFields])
    }

    @Test func aMissingOneMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/projects/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).projects(Project.ID(1)).get()
        }
    }

    // MARK: - Followers and stories of a project

    /// Spec: `GET /api/v4/{workspace-slug}/projects/{project-public-id}/followers` takes `order_by` (`name`) and
    /// `filter` (`exclude_disabled`, `include_disabled`) and answers a page of `Member`. `.../stories` answers a page
    /// of `Story`, ordered by `updated_at`, `position` or `created_at`. `GET .../workflows/{id}/projects` answers a
    /// page of `Project`.
    /// Observed: scripted empty pages, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aProjectsFollowersAreListedUnderTheProject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).projects(Project.ID(301)).followers.list(
            limit: 5, order: .ascending(.name), disabled: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/projects/301/followers",
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_disabled",
                "fields": everyMemberField,
            ]
        )
    }

    @Test func aProjectsStoriesAreListedUnderTheProject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(Self.emptyPage))

        _ = try await testClient(transport).projects(Project.ID(301)).stories.list(limit: 5, archived: .include)

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/projects/301/stories",
            query: ["limit": "5", "filter": "include_archived", "fields": everyStoryField]
        )
    }

    private static let emptyPage =
        #"{"current_items":0,"current_page":1,"total_items":0,"total_pages":1,"entities":[]}"#
}

/// A model of the tests' own: just a project's name.
@Entity(Project.Field.self)
private struct ProjectName {
    let id: Project.ID
    let name: String
}
