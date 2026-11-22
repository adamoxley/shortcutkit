import Foundation

struct GetStoryLinkRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: StoryLink.ID

    var method: HTTPMethod { .get }
    var path: String { "/story-links/\(id.rawValue)" }

    /// The API takes no `fields` parameter on this route and answers 400 `disallowed-key` to one, so none is sent.
    var queryItems: [URLQueryItem] { [] }
}
