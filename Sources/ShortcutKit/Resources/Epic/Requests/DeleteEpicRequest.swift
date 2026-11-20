import Foundation

struct DeleteEpicRequest: APIRequest {
    typealias Response = Void

    let id: Epic.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/epics/\(id.rawValue)" }
}
