import Foundation

struct GetLinkedFileRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: LinkedFile.ID
    let fields: Fields<LinkedFile.Field>

    var method: HTTPMethod { .get }
    var path: String { "/linked-files/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
