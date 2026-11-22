import Foundation

struct CreateStoryLinkRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let storyLink: StoryLink.Create

    var method: HTTPMethod { .post(.json(storyLink)) }
    var path: String { "/story-links" }

    /// The API takes no `fields` parameter on this route and answers 400 `disallowed-key` to one, so none is sent.
    var queryItems: [URLQueryItem] { [] }
}
