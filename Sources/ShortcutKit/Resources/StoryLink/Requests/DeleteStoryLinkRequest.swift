import Foundation

struct DeleteStoryLinkRequest: APIRequest {
    typealias Response = Void

    let id: StoryLink.ID

    var method: HTTPMethod { .delete(nil) }
    var path: String { "/story-links/\(id.rawValue)" }
}
