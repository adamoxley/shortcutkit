import Foundation

struct CreateLinkedFileRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let linkedFile: LinkedFile.Create
    let fields: Fields<LinkedFile.Field>

    var method: HTTPMethod { .post(.json(linkedFile)) }
    var path: String { "/linked-files" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
