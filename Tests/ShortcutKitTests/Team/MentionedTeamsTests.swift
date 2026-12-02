import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct MentionedTeamsTests {
    private static let comment = Comment.ID(7)
    private let fullFields =
        "id,name,description,archived,mention_name,color,color_key,card_aging_mode,"
        + "card_aging_threshold_days,default_workflow,created_at,updated_at,app_url,uri,members,workflows"

    // MARK: - The eight routes

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/mentioned-teams` takes `limit`, `cursor`, `order_by` (`name`,
    /// `updated_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of
    /// `Team`.
    /// Observed: Fixtures/teams/mentioned.epic.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func anEpicsMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.epic", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epics/101/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/{comment-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/mentioned.epic-comment.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func anEpicCommentsMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.epic-comment", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).comments(Self.comment).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/epics/101/comments/7/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/files/{file-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/list.json, written from the spec shape and not recorded. The live API answers 404 for an
    /// unknown file, and no file can be made to mention a team.
    /// Discrepancy: not yet checked against a live response with items.
    @Test func aFilesMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/list", in: .module))

        let page = try await testClient(transport).files(File.ID(31)).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/files/31/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform", "Design"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/mentioned.iteration.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func anIterationsMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.iteration", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(41)).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/iterations/41/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/linked-files/{linked-file-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/mentioned.linked-file.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func aLinkedFilesMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.linked-file", in: .module))

        let page = try await testClient(transport).linkedFiles(LinkedFile.ID(51)).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/linked-files/51/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/mentioned.story.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func aStorysMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.story", in: .module))

        let page = try await testClient(transport).stories(Story.ID(61)).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/stories/61/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/comments/{comment-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/mentioned.story-comment.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func aStoryCommentsMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.story-comment", in: .module))

        let page = try await testClient(transport).stories(Story.ID(61)).comments(Self.comment).mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/stories/61/comments/7/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/checklist-items/{checklist-item-public-id}/mentioned-teams` takes the same parameters and
    /// answers a page of `Team`.
    /// Observed: Fixtures/teams/mentioned.checklist-item.json, recorded from a live response, then redacted.
    /// Discrepancy: none. Validated against the live API.
    @Test func aChecklistItemsMentionedTeamsAreListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.checklist-item", in: .module))

        let page = try await testClient(transport).stories(Story.ID(61)).checklistItems(ChecklistItem.ID(71))
            .mentionedTeams.list()

        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/stories/61/checklist-items/71/mentioned-teams",
            query: ["fields": fullFields])
        #expect(page.items.map(\.name) == ["Platform"])
    }

    // MARK: - Options, paging and errors

    /// Observed against the live API: `limit` of 0 or 101 is 400, an unknown `filter` or `fields` value is 400, a cursor
    /// that was not issued is 422 "Invalid cursor", a cursor sent with any other parameter is 422, and an unknown
    /// parent is 404.
    /// Discrepancy: none. Validated against the live API.
    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.story", in: .module))

        _ = try await testClient(transport).stories(Story.ID(61)).mentionedTeams.list(
            limit: 5, order: .ascending(.name), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.story", in: .module))

        _ = try await testClient(transport).stories(Story.ID(61)).mentionedTeams.list(after: "mentioned-two")

        expectRequest(transport.requests.first, query: ["cursor": "mentioned-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("teams/mentioned.story", in: .module))

        _ = try await testClient(transport).stories(Story.ID(61)).mentionedTeams.list(MentionedTeamName.self)

        expectRequest(transport.requests.first, query: ["fields": "id,name"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(Story.ID(61)).mentionedTeams.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingParentMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "GET", path: "/api/v4/acme/stories/999/mentioned-teams", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).mentionedTeams.list()
        }
    }
}

/// A model of the tests' own: just a team's name.
@Entity(Team.Field.self)
private struct MentionedTeamName {
    let id: Team.ID
    let name: String
}
