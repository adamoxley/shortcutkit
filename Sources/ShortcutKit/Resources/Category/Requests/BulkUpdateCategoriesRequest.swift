import Foundation

struct BulkUpdateCategoriesRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// One category's update: its id and the changed fields, written through ``UpdateBody``.
    struct Entry: Encodable, Sendable {
        let update: Category.BulkUpdate

        func encode(to encoder: any Encoder) throws {
            var body = UpdateBody(encoder)
            try body.write(update.id.rawValue, as: "id")
            try update.fields.write(to: &body)
        }
    }

    /// The body: the updates, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let categories: [Entry]
    }

    let updates: [Category.BulkUpdate]
    let archived: Category.ArchivedFilter?
    let fields: Fields<Category.Field>

    var method: HTTPMethod {
        .patch(.json(Body(categories: updates.map(Entry.init))))
    }

    var path: String { "/categories/bulk" }

    /// The page is asked to hold every category updated. Archived ones are left off it unless `archived` says to include
    /// them, which is what the API does when no filter is sent.
    var queryItems: [URLQueryItem] {
        var items = [URLQueryItem(name: "limit", value: String(updates.count))]

        if let archived {
            items.append(archived.queryItem)
        }

        return items + fields.queryItems
    }
}
