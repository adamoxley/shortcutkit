import Foundation

struct CreateDocRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = EntityResponse<Item>

    let doc: Doc.Create
    let fields: Fields<Doc.Field>

    var method: HTTPMethod { .post(.json(doc)) }
    var path: String { "/documents" }
    var queryItems: [URLQueryItem] { fields.queryItems }
}
