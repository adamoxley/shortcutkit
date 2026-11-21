import Foundation

struct GetBranchRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: Branch.ID
    let fields: Fields<Branch.Field>

    var method: HTTPMethod { .get }
    var path: String { "/branches/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
