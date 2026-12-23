import Foundation
import ShortcutKit

/// Walks every doc with `for try await`. Each one is a `Doc.Full`. A list returns no content, so read it with a get.
func printEveryDoc(with client: ShortcutClient) async throws {
    for try await doc in client.docs.all() {
        guard let title = doc.title else {
            print(doc.uri)
            continue
        }

        print("\(title)  \(doc.uri)")
    }
}

/// A get names the format to read the content in, `.markdown` or `.html`, because the API returns no content without
/// one. A `Doc.Full` has `contentMarkdown` and `contentHTML`, and only the one you asked for is filled.
func printADocsContent(_ id: Doc.ID, with client: ShortcutClient) async throws {
    let doc = try await client.docs(id).get(content: .markdown)

    guard let markdown = doc.contentMarkdown else {
        print("This doc has no content.")
        return
    }

    print(markdown)
}

/// Searches doc titles. The query matches fuzzily, and the flags narrow the result.
func findMyDocs(matching query: String, with client: ShortcutClient) async throws {
    for try await doc in client.docs.searchAll(query, createdByMe: true) {
        guard let title = doc.title else {
            continue
        }

        print(title)
    }
}

/// Creates a doc, adds it to a collection, and changes its title. The API has no delete for docs.
func publishADoc(in collection: Collection.ID, with client: ShortcutClient) async throws {
    let doc = try await client.docs.create(
        .init(title: "Runbook", content: "# Steps", collectionIDs: [collection], contentFormat: .markdown)
    )

    _ = try await client.docs(doc.id).update(with: .init(title: .set("Runbook v2")))
    try await client.docs(doc.id).remove(from: collection)
}
