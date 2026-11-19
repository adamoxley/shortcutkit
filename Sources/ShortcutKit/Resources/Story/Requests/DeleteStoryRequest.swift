import Foundation

struct DeleteStoryRequest: APIRequest {
    typealias Response = Void

    let id: Story.ID
    let force: Bool

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/stories/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { force ? [URLQueryItem(name: "force", value: "true")] : [] }
}
