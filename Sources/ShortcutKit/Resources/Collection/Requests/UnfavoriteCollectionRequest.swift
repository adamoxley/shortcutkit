import Foundation

struct UnfavoriteCollectionRequest: APIRequest {
    typealias Response = Void

    let id: Collection.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/collections/\(id.rawValue.uuidString.lowercased())/favorite" }
}
