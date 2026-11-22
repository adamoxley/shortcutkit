import Foundation

struct DeleteCategoryRequest: APIRequest {
    typealias Response = Void

    let id: Category.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/categories/\(id.rawValue)" }
}
