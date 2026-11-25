import Foundation
import ShortcutKit
import Testing

private struct StoryRef: Decodable, Sendable, Equatable {
    let id: Int
    let name: String
}

private struct OwnerRef: Decodable, Sendable, Equatable {
    let id: UUID
    let name: String
}

/// An epic used only to check the embedded lists, as the first real projection will use them.
private struct SampleEpic: Decodable {
    let id: Int
    let stories: EmbeddedList<StoryRef>?
    let owners: EmbeddedList<OwnerRef>?
}

@Suite struct EmbeddedListTests {
    /// Spec: `NestedStorySlimList` and `NestedMemberSlimList` require `total_items`, `current_items`, `entities` and
    /// `list_url`, and have no cursor.
    /// Observed: Fixtures/examples/epic-with-embedded-lists.json, written from the spec shape, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func anEpicsEmbeddedListsDecodeWithTheirItemsAndTotals() throws {
        let data = try Fixture.data(named: "examples/epic-with-embedded-lists", in: .module)

        let epic = try JSONDecoder().decode(SampleEpic.self, from: data)

        #expect(epic.stories?.items == [StoryRef(id: 11, name: "First story"), StoryRef(id: 12, name: "Second story")])
        #expect(epic.owners?.items.map(\.name) == ["Ada Example"])
        #expect(epic.owners?.items.first?.id.uuidString == "00000000-0000-4000-8000-000000000001")
    }

    @Test func theTotalComesFromTotalItemsAndNotFromHowManyItemsArePresent() throws {
        let data = try Fixture.data(named: "examples/epic-with-embedded-lists", in: .module)

        let epic = try JSONDecoder().decode(SampleEpic.self, from: data)

        #expect(epic.stories?.items.count == 2)
        #expect(epic.stories?.total == 42)
        #expect(epic.owners?.total == 1)
    }

    @Test func theLinkToTheFullListIsExposedAndMissingWhenTheResponseHasNone() throws {
        let linked = try decode(
            #"{"total_items":3,"current_items":1,"list_url":"https://example.test/x","entities":[]}"#)
        let unlinked = try decode(#"{"total_items":3,"entities":[]}"#)

        #expect(linked.listURL == URL(string: "https://example.test/x"))
        #expect(unlinked.listURL == nil)
    }

    @Test func anEmptyListHasNoItemsAndATotalOfZero() throws {
        let list = try decode(#"{"total_items":0,"current_items":0,"list_url":"https://example.test/x","entities":[]}"#)

        #expect(list.items.isEmpty)
        #expect(list.total == 0)
    }

    @Test func aMissingTotalFallsBackToTheNumberOfItems() throws {
        let list = try decode(#"{"entities":[{"id":1,"name":"A"},{"id":2,"name":"B"}]}"#)

        #expect(list.total == 2)
    }

    @Test func missingEntitiesGiveNoItemsAndKeepTheTotal() throws {
        let list = try decode(#"{"total_items":7}"#)

        #expect(list.items.isEmpty)
        #expect(list.total == 7)
    }

    @Test func aTotalOfTheWrongTypeFallsBackLikeAMissingOne() throws {
        let capture = DropCapture()
        let list = try capture.run { try decode(#"{"total_items":"many","entities":[{"id":1,"name":"A"}]}"#) }

        #expect(list.total == 1)
        #expect(capture.drops == [DroppedField(type: "Int", keyPath: "total_items")])
    }

    @Test func anItemThatCannotBeDecodedFailsTheList() {
        #expect(throws: DecodingError.self) {
            _ = try decode(#"{"total_items":1,"entities":[{"id":"not a number","name":"A"}]}"#)
        }
    }

    private func decode(_ json: String) throws -> EmbeddedList<StoryRef> {
        try JSONDecoder().decode(EmbeddedList<StoryRef>.self, from: Data(json.utf8))
    }
}
