import Foundation
import ShortcutKit
import ShortcutKitTesting
import Testing

@Suite struct BulkEpicCommentsTests {
    private let epic = Epic.ID(101)
    private let path = "/api/v4/acme/epics/101/comments/bulk"

    /// Spec: `DELETE /api/v4/{workspace-slug}/epics/{epic-public-id}/comments/bulk` takes `{"comment_ids": [...]}` with
    /// 1 to 100 ids, and answers 204.
    /// Observed: the comments are deleted with a 204, and one that is already deleted is accepted again. An id that is
    /// not a comment, or that belongs to another epic, answers 422 and deletes none of them, and an empty list
    /// answers 400.
    /// Discrepancy: none. Validated against the live API. The bulk create and update of epic comments answer 500 when
    /// the response includes its `uri` field, which the default response does, so they are not built.
    @Test func theIdsAreSentUnderCommentIDs() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .empty())

        try await testClient(transport).epics(epic).comments.delete([Comment.ID(701), Comment.ID(702)])

        expectRequest(
            transport.requests.first,
            method: "DELETE",
            path: path,
            query: [:],
            headers: ["Content-Type": "application/json"],
            json: #"{"comment_ids":[701,702]}"#
        )
    }

    @Test(arguments: [0, 101])
    func aCountOutsideOneToAHundredIsRejectedBeforeAnythingIsSent(count: Int) async throws {
        let transport = MockTransport()

        await #expect(
            throws: ShortcutError.validation(
                fields: [.init(name: "comment_ids", reason: "must be 1 to 100 comments")], response: nil)
        ) {
            try await testClient(transport).epics(epic).comments.delete((0..<count).map { Comment.ID($0 + 1) })
        }

        #expect(transport.requests.isEmpty)
    }

    @Test func anIdThatIsNotACommentOfTheEpicMapsToValidation() async throws {
        let transport = MockTransport()
        transport.script(.init(), reply: .json(#"{"message":"Invalid param: comment_ids=|679|"}"#, status: 422))

        await #expect(
            throws: ShortcutError.validation(
                fields: nil,
                response: .init(
                    method: "DELETE", path: path, status: 422, message: "Invalid param: comment_ids=|679|"))
        ) {
            try await testClient(transport).epics(epic).comments.delete([Comment.ID(679)])
        }
    }
}
