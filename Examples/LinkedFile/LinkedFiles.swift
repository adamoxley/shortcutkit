import Foundation
import ShortcutKit

/// Walks every linked file with `for try await`, which fetches a page at a time as you read. Without a shape each one
/// is a `LinkedFile.Slim`.
func printEveryLinkedFile(with client: ShortcutClient) async throws {
    for try await file in client.linkedFiles.all() {
        print("#\(file.id)  \(file.name)")
    }
}

/// The linked files of one story are listed on `linkedFiles` of that story, and the stories that use a linked file on
/// `stories` of the linked file.
func printTheLinkedFiles(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await file in client.stories(story).linkedFiles.all(.full) {
        print("\(file.name) (\(file.type)) \(file.url)")
    }
}

/// Creates a linked file from one typed value. A name, an integration type and an `http` or `https` address are
/// needed. Values outside the API's limits throw `.validation` before anything is sent.
func linkADocument(with client: ShortcutClient) async throws -> LinkedFile.Slim {
    try await client.linkedFiles.create(
        .init(name: "Design brief", type: "google", url: URL(string: "https://docs.example.test/brief")!)
    )
}

/// Changes some fields and leaves the rest. Only what you set is sent.
func renameALinkedFile(_ id: LinkedFile.ID, with client: ShortcutClient) async throws {
    _ = try await client.linkedFiles(id).update(with: .init(name: .set("Design brief v2")))
}

/// Deletes a linked file. A missing one throws `.notFound`.
func deleteALinkedFile(_ id: LinkedFile.ID, with client: ShortcutClient) async throws {
    try await client.linkedFiles(id).delete()
}
