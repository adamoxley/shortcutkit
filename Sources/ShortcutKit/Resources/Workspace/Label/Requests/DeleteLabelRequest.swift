import Foundation

struct DeleteLabelRequest: APIRequest {
    typealias Response = Void

    let id: Label.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/labels/\(id.rawValue)" }
}
