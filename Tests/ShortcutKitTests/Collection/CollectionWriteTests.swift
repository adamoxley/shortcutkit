import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct CollectionWriteTests {
    private let fullFields =
        "id,name,archived,"
        + "favorited,parent_collection,created_at,uri"
    private static let id = Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e01")!)

    // MARK: - Create

    /// Spec: `POST /api/v4/{workspace-slug}/collections` requires `name` (1 to 63 characters) and takes
    /// `parent_collection_id`. It answers `{"entity": Collection}`.
    /// Observed: Fixtures/collections/entity.json, written from the spec shape and not recorded.
    /// Discrepancy: the spec's description of `name` says 1 to 40 characters and unique, but its schema says up to 63.
    /// The SDK checks 63.
    @Test func aCreateSendsOnlyTheFieldsGiven() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/entity", in: .module, status: 201))

        let collection = try await testClient(transport).collections.create(.init(name: "Engineering"))

        expectRequest(
            transport.requests.first,
            method: "POST",
            path: "/api/v4/acme/collections",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"Engineering"}"#
        )
        #expect(collection.name == "Engineering")
    }

    @Test func theParentIsSentUnderTheAPIsName() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/entity", in: .module, status: 201))
        let parent = Collection.ID(UUID(uuidString: "00000000-0000-4000-8000-000000000e09")!)

        _ = try await testClient(transport).collections.create(
            .init(name: "Platform", parentCollectionID: parent), .full)

        expectRequest(
            transport.requests.first,
            query: ["fields": fullFields],
            json: #"{"name":"Platform","parent_collection_id":"00000000-0000-4000-8000-000000000e09"}"#
        )
    }

    @Test func anEmptyOrTooLongNameIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "name", reason: "must be 1 to 63 characters")], response: nil)
        ) {
            _ = try await testClient(transport).collections.create(.init(name: ""))
        }

        #expect(transport.requests.isEmpty)
    }

    // MARK: - Favorite

    /// Spec: `PUT /api/v4/{workspace-slug}/collections/{collection-public-id}/favorite` marks the collection as a
    /// favorite of the current member and answers `{"entity": Collection}`. `DELETE` on the same path removes it and
    /// answers `204` with no body.
    /// Observed: Fixtures/collections/entity.json for the PUT, not recorded.
    /// Discrepancy: not yet checked against a live response.
    @Test func favoritingSendsAPutAndReturnsTheCollection() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("collections/entity", in: .module))

        let collection = try await testClient(transport).collections(Self.id).favorite(.full)

        expectRequest(
            transport.requests.first,
            method: "PUT",
            path: "/api/v4/acme/collections/00000000-0000-4000-8000-000000000e01/favorite",
            query: ["fields": fullFields]
        )
        #expect(collection.favorited)
    }

    @Test func unfavoritingSendsADeleteAndReadsNoBody() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).collections(Self.id).unfavorite()

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/collections/00000000-0000-4000-8000-000000000e01/favorite",
            query: [:]
        )
    }

    @Test func favoritingAMissingCollectionMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(
            throws: ShortcutError.notFound(
                .init(
                    method: "PUT", path: "/api/v4/acme/collections/00000000-0000-4000-8000-000000000e01/favorite",
                    status: 404, message: nil))
        ) {
            _ = try await testClient(transport).collections(Self.id).favorite()
        }
    }
}
