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
    let fields: Fields<Category.Field>

    var method: HTTPMethod {
        .patch(.json(Body(categories: updates.map(Entry.init))))
    }

    var path: String { "/categories/bulk" }

    /// The page is asked to hold every category updated, and to include the archived ones. The API leaves archived
    /// categories out of a page by default, so a category that this update archives would be missing from the answer.
    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "limit", value: String(updates.count)),
            URLQueryItem(name: "filter", value: "include_archived"),
        ] + fields.queryItems
    }
}
