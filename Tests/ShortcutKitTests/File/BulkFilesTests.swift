import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkFilesTests {
    /// Spec: `DELETE /api/v4/{workspace-slug}/files/bulk` takes `{"file_ids": [...]}` with 1 to 100 ids, and answers
    /// 204.
    /// Observed: the files are deleted with a 204. An id that is not a file answers 422 and deletes none of them, and
    /// an empty list answers 400.
    /// Discrepancy: none. Validated against the live API.
    @Test func theIdsAreSentUnderFileIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).files.delete([File.ID(301), File.ID(302)])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: "/api/v4/acme/files/bulk",
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"file_ids":[301,302]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "file_ids", reason: "must be 1 to 100 files")], response: nil)
        ) {
            try await testClient(transport).files.delete((0..<count).map { File.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotAFileMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: file_ids=|999999999|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: "/api/v4/acme/files/bulk", status: 422,
                    message: "Invalid param: file_ids=|999999999|"))
        ) {
            try await testClient(transport).files.delete([File.ID(999_999_999)])
        }
    }
}
