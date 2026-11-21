import Foundation
import ShortcutKit

/// Walks every collection with `for try await`, which fetches a page at a time as you read. Without a shape each one is
/// a `Collection.Slim`. Archived collections are left out unless you ask for them.
func printEveryCollection(with client: ShortcutClient) async throws {
    for try await collection in client.collections.all(.full, order: .ascending(.name), filter: .includeArchived) {
        print("\(collection.name)\(collection.favorited ? "  (favorite)" : "")")
    }
}

/// The `favorited` filter lists only the collections the current member has favorited.
func printMyFavorites(with client: ShortcutClient) async throws {
    for try await collection in client.collections.all(filter: .favorited) {
        print(collection.name)
    }
}

/// Creates a collection from one typed value. Only the name is needed, and a parent collection nests the new one.
func createACollection(under parent: Collection.ID?, with client: ShortcutClient) async throws -> Collection.Slim {
    try await client.collections.create(.init(name: "Engineering", parentCollectionID: parent))
}

/// Favorites a collection for the current member, which returns it, then removes it from the favorites again.
func favoriteAndUnfavorite(_ id: Collection.ID, with client: ShortcutClient) async throws {
    let favorite = try await client.collections(id).favorite(.full)

    print("\(favorite.name) is a favorite: \(favorite.favorited)")

    try await client.collections(id).unfavorite()
}
