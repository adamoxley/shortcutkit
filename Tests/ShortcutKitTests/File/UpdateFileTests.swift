import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct UpdateFileTests {
    private let fullFields =
        "id,name,description,content_type,size,external_id,thumbnail_url,"
        + "uploader,created_at,updated_at,uri,url,mentioned_members,mentioned_teams,stories"

    /// Spec: `PATCH /api/v4/{workspace-slug}/files/{file-public-id}` takes `name`, `description`, `external_id` and
    /// `uploader_id`, all optional, and answers 200 with `{"entity": {...}}`.
    /// Observed: Fixtures/files/entity.json is used as the response, not recorded.
    @Test func updatingSendsOnlyWhatIsSetAndReturnsTheFileFull() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/entity", in: .module))

        let file = try await testClient(transport).files(File.ID(501)).update(with: .init(name: .set("mockup-v2.png")))

        #expect(file.name == "mockup.png")
        expectRequest(
            transport.requests.first,
            method: "PATCH",
            path: "/api/v4/acme/files/501",
            query: ["fields": fullFields],
            headers: ["Content-Type": "application/json"],
            json: #"{"name":"mockup-v2.png"}"#
        )
    }

    @Test func theUploaderIsSentAsALowerCaseID() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: try .fixture("files/entity", in: .module))
        let member = Member.ID(UUID(uuidString: "00000000-0000-4000-8000-00000000AA01")!)

        _ = try await testClient(transport).files(File.ID(501)).update(with: .init(uploaderID: .set(member)))

        expectRequest(transport.requests.first, json: #"{"uploader_id":"00000000-0000-4000-8000-00000000aa01"}"#)
    }

    @Test func aValueOutsideTheLimitsIsRejectedBeforeAnythingIsSent() async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "name", reason: "must be 1 to 1,024 characters")], response: nil)
        ) {
            _ = try await testClient(transport).files(File.ID(501)).update(with: .init(name: .set("")))
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func aMissingFileMapsToNotFound() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json("{}", status: 404))

        await #expect(throws: ShortcutError.self) {
            _ = try await testClient(transport).files(File.ID(1)).update(with: .init(name: .set("x")))
        }
    }
}
