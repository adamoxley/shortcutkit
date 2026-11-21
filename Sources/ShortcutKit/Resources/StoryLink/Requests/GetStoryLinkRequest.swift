import Foundation

struct GetStoryLinkRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: StoryLink.ID
    let fields: Fields<StoryLink.Field>

    var method: HTTPMethod { .get }
    var path: String { "/story-links/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
