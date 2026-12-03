import Foundation

struct BulkCreateDocsRequest<Item: Decodable & Sendable>: APIRequest {
    typealias Response = Page<Item>

    /// The body: the docs to create, under the key the API names them with.
    struct Body: Encodable, Sendable {
        let documents: [Doc.Create]
    }

    let docs: [Doc.Create]
    let fields: Fields<Doc.Field>

    var method: HTTPMethod { .post(.json(Body(documents: docs))) }
    var path: String { "/documents/bulk" }

    var queryItems: [URLQueryItem] { fields.queryItems }
}
