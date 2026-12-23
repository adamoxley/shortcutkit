import Foundation
import ShortcutKit

/// Walks every file with `for try await`, which fetches a page at a time as you read. Each one is a `File.Full`. The
/// API's upload route takes a multipart body, which ShortcutKit does not send yet.
func printEveryFile(with client: ShortcutClient) async throws {
    for try await file in client.files.all() {
        print("#\(file.id)  \(file.name)")
    }
}

/// Each is a `File.Full` with the content type, size, uploader and the address to download it from.
func printAFile(_ id: File.ID, with client: ShortcutClient) async throws {
    let file = try await client.files(id).get()

    print("\(file.name): \(file.contentType), \(file.size) bytes, uploaded by \(file.uploader.name)")
    print(file.url)
}

/// The files of one story are listed on `files` of that story, and the stories that use a file on `stories` of the
/// file.
func printTheFiles(of story: Story.ID, with client: ShortcutClient) async throws {
    for try await file in client.stories(story).files.all() {
        print(file.name)
    }
}

/// Deletes a file. A missing one throws `.notFound`.
func deleteAFile(_ id: File.ID, with client: ShortcutClient) async throws {
    try await client.files(id).delete()
}

/// Renames a file. Only the fields you set are sent, and the file's content is never changed.
func renameAFile(_ id: File.ID, to name: String, with client: ShortcutClient) async throws -> File.Full {
    try await client.files(id).update(with: .init(name: .set(name)))
}
