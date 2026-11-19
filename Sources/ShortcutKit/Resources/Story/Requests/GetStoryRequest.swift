import Foundation

struct GetStoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Story.ID
    let fields: Fields<Story.Field>

    var method: HTTPMethod { .get }
    var path: String { "/stories/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
