import Foundation

struct GetFileRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let id: File.ID
    let fields: Fields<File.Field>

    var method: HTTPMethod { .get }
    var path: String { "/files/\(id.rawValue)" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
