import Foundation

struct BulkDeleteCategoriesRequest: APIRequest {
    typealias Response = Void

    /// The body: the ids to delete, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let categoryIDs: [Int]

        enum CodingKeys: String, CodingKey {
            case categoryIDs = "category_ids"
        }
    }

    let ids: [Category.ID]

    var method: HTTPMethod { .delete(.json(Body(categoryIDs: ids.map(\.rawValue)))) }
    var path: String { "/categories/bulk" }
}
