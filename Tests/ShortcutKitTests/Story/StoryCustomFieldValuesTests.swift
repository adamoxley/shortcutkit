import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct StoryCustomFieldValuesTests {
    private let fullFields = "id,color_key,enabled,field,position,value"

    /// Spec: `GET /api/v4/{workspace-slug}/stories/{story-public-id}/custom-field-values` takes `limit`, `cursor`,
    /// `order_by` (`field_name`), `order_dir`, `filter` (`all`) and `fields`, and answers a page of
    /// `CustomFieldValue`.
    /// Observed: Fixtures/stories/custom-field-values.first-page.json, recorded from the sandbox. `fields` is a closed
    /// list of `color_key`, `enabled`, `entity_type`, `field`, `id`, `position` and `value`, and `order_dir` is read
    /// only when `order_by` is sent too. A story with no values answers an empty page, and an unknown story is 404.
    /// Discrepancy: none. Unlike a value read inside its own custom field, each one here names its `field`.
    @Test func aStorysCustomFieldValuesAreFullValuesListedUnderIt() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/custom-field-values.first-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).customFieldValues.list()

        expectRequest(
            transport.requests.first,
            method: "GET",
            path: "/api/v4/acme/stories/701/custom-field-values",
            query: ["fields": fullFields]
        )
        #expect(page.items.map(\.value) == ["Lowest", "Onboarding"])
        #expect(page.items.map { $0.field?.name } == ["Priority", "Product Area"])
        #expect(page.items.map(\.colorKey) == [nil, .midnightBlue])
        #expect(page.items.map(\.position) == [4, 0])
        #expect(page.nextCursor == "values-two")
    }

    @Test func optionsAreSentOnTheFirstPage() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/custom-field-values.first-page", in: .module))

        _ = try await testClient(transport).stories(Story.ID(701)).customFieldValues.list(
            limit: 5, order: .descending(.fieldName), filter: .all)

        expectRequest(
            transport.requests.first,
            query: ["limit": "5", "order_by": "field_name", "order_dir": "desc", "filter": "all", "fields": fullFields]
        )
    }

    @Test func aLaterPageCarriesOnlyTheCursorAndFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/custom-field-values.last-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).customFieldValues.list(after: "values-two")

        expectRequest(transport.requests.first, query: ["cursor": "values-two", "fields": fullFields])
        #expect(page.items.map(\.value) == ["Severity 0"])
        #expect(page.nextCursor == nil)
    }

    @Test func allFollowsEveryPage() async throws {
        let transport = MockTransport()
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor") != true }),
            reply: try .fixture("stories/custom-field-values.first-page", in: .module))
        transport.script(
            .init(where: { $0.url?.query?.contains("cursor=values-two") == true }),
            reply: try .fixture("stories/custom-field-values.last-page", in: .module))

        var values: [String] = []
        for try await value in testClient(transport).stories(Story.ID(701)).customFieldValues.all(limit: 2) {
            values.append(value.value)
        }

        #expect(values == ["Lowest", "Onboarding", "Severity 0"])
        expectRequest(transport.requests[0], query: ["limit": "2", "fields": fullFields])
        expectRequest(transport.requests[1], query: ["cursor": "values-two", "fields": fullFields])
    }

    @Test func aModelOfYourOwnAsksForOnlyItsFields() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("stories/custom-field-values.last-page", in: .module))

        let page = try await testClient(transport).stories(Story.ID(701)).customFieldValues.list(ValueText.self)

        expectRequest(transport.requests.first, query: ["fields": "id,value"])
        #expect(page.items.map(\.value) == ["Severity 0"])
    }

    @Test func aLimitOutsideOneToAHundredIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "limit", reason: "must be between 1 and 100")], response: nil)
        ) {
            _ = try await testClient(transport).stories(Story.ID(701)).customFieldValues.list(limit: 0)
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingStoryMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(method: "GET", path: "/api/v4/acme/stories/999/custom-field-values", status: 404, message: nil))
        ) {
            _ = try await testClient(transport).stories(Story.ID(999)).customFieldValues.list()
        }
    }
}

/// A model of the tests' own: just a custom field value's text.
@Entity(CustomFieldValue.Field.self)
private struct ValueText {
    let id: CustomFieldValue.ID
    let value: String
}
