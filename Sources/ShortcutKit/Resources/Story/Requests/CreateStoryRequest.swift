import Foundation

struct CreateStoryRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let story: Story.Create
    let fields: Fields<Story.Field>

    var method: HTTPMethod {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return .post(.json(story, encoder: encoder))
    }

    var path: String { "/stories" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
