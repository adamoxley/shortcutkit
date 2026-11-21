import Foundation

struct GetPullRequestRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: PullRequest.ID
    let fields: Fields<PullRequest.Field>

    var method: HTTPMethod { .get }
    var path: String { "/pull-requests/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
