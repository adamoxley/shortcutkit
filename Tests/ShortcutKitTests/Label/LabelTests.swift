import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct LabelTests {
    private let fullFields =
        "id,name,description,color,archived,created_at,updated_at,app_url,uri,external_id,epics,stories"

    // MARK: - List

    /// Spec: `GET /api/v4/{workspace-slug}/labels` takes `limit`, `cursor`, `order_by` (`name`, `updated_at`,
    /// `created_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`, and answers a page of
    /// `Label`. `color` and `external_id` are nullable.
    /// Observed: Fixtures/labels/list.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func theListIsFullByDefault() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        let page = try await testClient(transport).labels.list()

        #expect(page.items.map(\.name) == ["design", "bug"])
        #expect(page.nextCursor == "label-cursor-two")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/labels", query: ["fields": fullFields])
    }

    @Test func fullHoldsEveryFieldAndANullColorIsNil() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        let page = try await testClient(transport).labels.list(.full)

        #expect(page.items[0].color == "#6515dd")
        #expect(page.items[0].externalID == "design-1")
        #expect(page.items[0].epics.items.map(\.name) == ["Launch the new onboarding"])
        #expect(page.items[1].color == nil)
        #expect(page.items[1].archived)
        expectRequest(transport.requests.first, query: ["fields": fullFields])
    }

    @Test func theListRequestSendsItsOptionsAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        _ = try await testClient(transport).labels.list(
            limit: 5, order: .ascending(.name), archived: .include)

        expectRequest(
            transport.requests.first,
            query: [
                "limit": "5", "order_by": "name", "order_dir": "asc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    /// Known behaviour: a request that carries a cursor may carry only `cursor` and `fields`, or the API answers 422.
    @Test func aNextPageSendsOnlyTheCursorAndTheFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        _ = try await testClient(transport).labels.list(after: "label-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/labels",
            query: ["cursor": "label-cursor-two", "fields": fullFields]
        )
    }

    @Test func allWalksEveryPageSendingOnlyTheCursorAfterTheFirst() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("labels/list", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=label-cursor-two") == true }),
            reply: .json(#"{"current_items":0,"current_page":2,"total_items":3,"total_pages":2,"entities":[]}"#))

        var names: [String] = []
        for try await label in testClient(transport).labels.all(limit: 2) {
            names.append(label.name)
        }

        #expect(names == ["design", "bug"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "label-cursor-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        let page = try await testClient(transport).labels.list(LabelColor.self)

        #expect(page.items.map(\.color) == ["#6515dd", nil])
        expectRequest(transport.requests.first, query: ["fields": "id,color"])
    }

    @Test(arguments: [0, 101])
    func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(limit: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).labels.list(limit: limit)
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - An epic's or a story's labels

    /// Spec: `GET /api/v4/{workspace-slug}/epics/{epic-public-id}/labels` and
    /// `GET /api/v4/{workspace-slug}/stories/{story-public-id}/labels` take the same parameters as `GET /labels` and
    /// answer a page of `Label`.
    /// Observed: Fixtures/labels/list.json is used as the response, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anEpicsLabelsAreListedUnderTheEpic() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        let page = try await testClient(transport).epics(Epic.ID(101)).labels.list(limit: 2)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/epics/101/labels",
            query: ["limit": "2", "fields": fullFields]
        )
    }

    /// Spec: `GET /api/v4/{workspace-slug}/iterations/{iteration-public-id}/labels` takes `limit`, `cursor`, `order_by`
    /// (`name`, `updated_at`, `created_at`), `order_dir`, `filter` (`exclude_archived`, `include_archived`) and `fields`,
    /// and answers a page of `Label`.
    /// Observed: on the sandbox these are the labels on the iteration itself. An iteration with two labels (set through
    /// the v3 API, since the V4 iteration update has no label field) answers both here, ordered by `name`, and one per
    /// page with `limit`. An iteration whose stories carry labels but which has none of its own answers an empty page. An
    /// unknown iteration is 404 and an option outside the values above is 400. Fixtures/labels/list.json is used as the
    /// response.
    /// Discrepancy: none known.
    @Test func anIterationsLabelsAreListedUnderTheIteration() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        let page = try await testClient(transport).iterations(Iteration.ID(51)).labels.list(
            limit: 2, order: .descending(.createdAt), archived: .include)

        #expect(page.items.count == 2)
        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/iterations/51/labels",
            query: [
                "limit": "2", "order_by": "created_at", "order_dir": "desc", "filter": "include_archived",
                "fields": fullFields,
            ]
        )
    }

    @Test func aStorysLabelsAreListedUnderTheStory() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/list", in: .module))

        _ = try await testClient(transport).stories(Story.ID(5001)).labels.list(after: "label-cursor-two")

        expectRequest(
            transport.requests.first,
            path: "/api/v4/acme/stories/5001/labels",
            query: ["cursor": "label-cursor-two", "fields": fullFields]
        )
    }

    // MARK: - Get

    /// Spec: `GET /api/v4/{workspace-slug}/labels/{label-public-id}` answers `{"entity": Label}`.
    /// Observed: Fixtures/labels/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func gettingOneLabelDecodesIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/entity", in: .module))

        let label = try await testClient(transport).labels(Label.ID(801)).get(.full)

        #expect(label.name == "design")
        expectRequest(
            transport.requests.first, method: "GET", path: "/api/v4/acme/labels/801", query: ["fields": fullFields])
    }

    @Test func aMissingLabelMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/labels/1", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).labels(Label.ID(1)).get()
        }
    }

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/labels` requires `name` (1 to 128 characters) and takes `color`
    /// (`#` and six hex digits), `description` (at most 1,024) and `external_id` (1 to 128). It answers 201 with
    /// `{"entity": Label}`.
    /// Observed: Fixtures/labels/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aCreateSendsOnlyTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/entity", in: .module, status: 201))

        let label = try await testClient(transport).labels.create(.init(name: "design"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/labels",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"design"}"#
        )
        #expect(label.id.rawValue == 801)
    }

    @Test func everyOptionalFieldIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/entity", in: .module, status: 201))

        _ = try await testClient(transport).labels.create(
            .init(name: "design", color: "#6515dd", description: "Design work.", externalID: "design-1"), .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: ##"{"color":"#6515dd","description":"Design work.","external_id":"design-1","name":"design"}"##
        )
    }

    @Test func valuesOutsideTheStatedLimitsAreRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [
                    .init(name: "name", reason: "must be 1 to 128 characters"),
                    .init(name: "color", reason: "must be a hex code such as #6515dd"),
                    .init(name: "description", reason: "must be at most 1,024 characters"),
                    .init(name: "external_id", reason: "must be 1 to 128 characters"),
                ], response: nil)
        ) {
            _ = try await testClient(transport).labels.create(
                .init(name: "", color: "purple", description: String(repeating: "a", count: 1_025), externalID: ""))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Update

    /// Spec: `PATCH /api/v4/{workspace-slug}/labels/{label-public-id}` takes `archived`, `color` (nullable),
    /// `description` and `name`, and answers `{"entity": Label}`.
    /// Observed: Fixtures/labels/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func aPartialUpdateSendsOnlyTheChangedFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/entity", in: .module))

        _ = try await testClient(transport).labels(Label.ID(801)).update(
            with: .init(archived: .set(true), name: .set("ux")))

        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/labels/801",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"archived":true,"name":"ux"}"#
        )
    }

    @Test func clearingTheColorSendsNull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/entity", in: .module))

        _ = try await testClient(transport).labels(Label.ID(801)).update(with: .init(color: .clear))

        expectRequest(transport.requests.first, json: #"{"color":null}"#)
    }

    @Test func anUpdateThatChangesNothingSendsAnEmptyObject() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("labels/entity", in: .module))

        _ = try await testClient(transport).labels(Label.ID(801)).update(with: .init())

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
            _ = try await testClient(transport).labels(Label.ID(801)).update(
                with: .init(color: .set("#fff"), name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Delete

    /// Spec: `DELETE /api/v4/{workspace-slug}/labels/{label-public-id}` answers `204` with no body.
    /// Observed: not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func deletingALabelSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).labels(Label.ID(801)).delete()

        expectRequest(transport.requests.first, method: "DELETE", path: "/api/v4/acme/labels/801", query: [:])
    }

    @Test func deletingAMissingLabelMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "DELETE", path: "/api/v4/acme/labels/1", status: 404, message: nil))
        ) {
            try await testClient(transport).labels(Label.ID(1)).delete()
        }
    }
}

/// A model of the tests' own: just a label's color.
@Entity(Label.Field.self)
private struct LabelColor {
    let id: Label.ID
    let color: String?
}
