import Foundation

struct CreateStoryLinkRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let storyLink: StoryLink.Create
    let fields: Fields<StoryLink.Field>

    var method: HTTPMethod { .post(.json(storyLink)) }
    var path: String { "/story-links" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
