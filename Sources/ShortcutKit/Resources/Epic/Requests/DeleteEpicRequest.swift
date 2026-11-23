import Foundation

struct DeleteEpicRequest: APIRequest {
    typealias Response = Void

    let id: Epic.ID
    let force: Bool

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/epics/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { force ? [URLQueryItem(name: "force", value: "true")] : [] }
}
